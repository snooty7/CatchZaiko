local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local EconomyServer = require(script.Parent:WaitForChild("EconomyServer"))
local GameManager = require(script.Parent:WaitForChild("GameManager"))
local PracticeBots = require(script.Parent:WaitForChild("PracticeBots"))
local ArenaRuntime = require(script.Parent:WaitForChild("FarmArena"):WaitForChild("ArenaRuntime"))

local BananaServer = {}
local started = false

local function getPlacementPosition(player)
    local character = player.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return nil
    end

    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
    raycastParams.FilterDescendantsInstances = {character}

    local forward = rootPart.CFrame.LookVector * Config.BananaPlacementDistance
    local castOrigin = rootPart.Position + forward + Vector3.new(0, 6, 0)
    local result = workspace:Raycast(castOrigin, Vector3.new(0, -18, 0), raycastParams)
    if result then
        return result.Position + Vector3.new(0, 0.15, 0)
    end

    return rootPart.Position + forward
end

function BananaServer.Start()
    if started then
        return
    end

    started = true

    RemoteEvents.PlaceBanana.OnServerEvent:Connect(function(player)
        if not GameManager.IsRoundActive() or not GameManager.IsHunter(player) then
            return
        end

        if not EconomyServer.ConsumeTool(player, "BananaTool") then
            return
        end

        local placementPosition = getPlacementPosition(player)
        if not placementPosition then
            return
        end

        local banana = Instance.new("Part")
        banana.Name = "BananaTrap"
        banana.Size = Vector3.new(1.8, 0.2, 1.8)
        banana.Anchored = true
        banana.CanCollide = false
        banana.CanTouch = true
        banana.Color = BrickColor.new("Bright yellow").Color
        banana.Material = Enum.Material.SmoothPlastic
        banana.Position = placementPosition
        banana.Parent = workspace

        local touchConnection
        touchConnection = banana.Touched:Connect(function(hit)
            local targetCharacter = hit and hit:FindFirstAncestorOfClass("Model")
            local targetPlayer = targetCharacter and game.Players:GetPlayerFromCharacter(targetCharacter)
            local triggered = false

            if targetPlayer and targetPlayer ~= player then
                ArenaRuntime.SendPlayerToHunterPen(targetPlayer)
                triggered = true
            elseif targetCharacter and PracticeBots.HandleBananaHit(targetCharacter) then
                triggered = true
            end

            if not triggered then
                return
            end

            if touchConnection then
                touchConnection:Disconnect()
            end
            banana:Destroy()
        end)

        task.delay(Config.BananaLifetime, function()
            if touchConnection and touchConnection.Connected then
                touchConnection:Disconnect()
            end
            if banana.Parent then
                banana:Destroy()
            end
        end)
    end)
end

return BananaServer
