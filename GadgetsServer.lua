local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local EconomyServer = require(script.Parent:WaitForChild("EconomyServer"))
local GameManager = require(script.Parent:WaitForChild("GameManager"))
local PracticeBots = require(script.Parent:WaitForChild("PracticeBots"))
local StatusEffects = require(script.Parent:WaitForChild("StatusEffects"))

local GadgetsServer = {}
local started = false

local function createNetProjectile(player, direction)
    local character = player.Character
    local rootPart = character and character:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return
    end

    local startPosition = rootPart.Position + Vector3.new(0, 2, 0) + direction * 3
    local net = Instance.new("Part")
    net.Name = "NetProjectile"
    net.Size = Vector3.new(2.5, 2.5, 0.35)
    net.CFrame = CFrame.lookAt(startPosition, startPosition + direction)
    net.Color = BrickColor.new("Dark stone grey").Color
    net.Material = Enum.Material.Metal
    net.CanCollide = false
    net.CanTouch = true
    net.Massless = true
    net.Parent = workspace
    net:SetNetworkOwner(nil)
    net.AssemblyLinearVelocity = direction * Config.NetSpeed

    local touchConnection
    touchConnection = net.Touched:Connect(function(hit)
        if not net.Parent or not hit or hit:IsDescendantOf(character) then
            return
        end

        local targetCharacter = hit:FindFirstAncestorOfClass("Model")
        local targetPlayer = targetCharacter and game.Players:GetPlayerFromCharacter(targetCharacter)
        if targetPlayer and targetPlayer ~= player then
            StatusEffects.ApplyNet(targetPlayer, Config.NetDuration)
            if touchConnection then
                touchConnection:Disconnect()
            end
            net:Destroy()
        elseif targetCharacter and PracticeBots.ApplyNet(targetCharacter, Config.NetDuration) then
            if touchConnection then
                touchConnection:Disconnect()
            end
            net:Destroy()
        elseif hit.CanCollide and hit ~= workspace.Terrain then
            if touchConnection then
                touchConnection:Disconnect()
            end
            net:Destroy()
        end
    end)

    task.delay(Config.NetLifetime, function()
        if touchConnection and touchConnection.Connected then
            touchConnection:Disconnect()
        end
        if net.Parent then
            net:Destroy()
        end
    end)
end

function GadgetsServer.Start()
    if started then
        return
    end

    started = true

    RemoteEvents.UseShield.OnServerEvent:Connect(function(player)
        if not GameManager.IsRoundActive() or not GameManager.IsHunter(player) then
            return
        end

        if not EconomyServer.ConsumeTool(player, "ShieldTool") then
            return
        end

        StatusEffects.ApplyShield(player, Config.ShieldDuration)
    end)

    RemoteEvents.UseEnergyDrink.OnServerEvent:Connect(function(player)
        if not GameManager.IsRoundActive() or not GameManager.IsHunter(player) then
            return
        end

        if not EconomyServer.ConsumeTool(player, "EnergyDrinkTool") then
            return
        end

        StatusEffects.ApplyDrink(player, Config.DrinkDuration)
    end)

    RemoteEvents.ThrowNet.OnServerEvent:Connect(function(player, direction)
        if not GameManager.IsRoundActive() or not GameManager.IsHunter(player) then
            return
        end

        if not EconomyServer.ConsumeTool(player, "NetTool") then
            return
        end

        if typeof(direction) ~= "Vector3" or direction.Magnitude <= 0.001 then
            return
        end

        createNetProjectile(player, direction.Unit)
    end)
end

return GadgetsServer
