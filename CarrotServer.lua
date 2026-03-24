local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local PlayerStats = require(script.Parent:WaitForChild("PlayerStats"))
local StatusEffects = require(script.Parent:WaitForChild("StatusEffects"))
local EconomyServer = require(script.Parent:WaitForChild("EconomyServer"))
local GameManager = require(script.Parent:WaitForChild("GameManager"))
local PracticeBots = require(script.Parent:WaitForChild("PracticeBots"))
local ArenaRuntime = require(script.Parent:WaitForChild("FarmArena"):WaitForChild("ArenaRuntime"))

local CarrotServer = {}
local started = false

local function destroyProjectile(projectile, connection)
    if connection then
        connection:Disconnect()
    end
    if projectile.Parent then
        projectile:Destroy()
    end
end

function CarrotServer.Start()
    if started then
        return
    end

    started = true

    RemoteEvents.ThrowCarrot.OnServerEvent:Connect(function(player, direction)
        if not GameManager.IsRoundActive() or not GameManager.IsRabbit(player) then
            return
        end

        if not EconomyServer.HasTool(player, "CarrotLauncher") then
            return
        end

        if typeof(direction) ~= "Vector3" or direction.Magnitude <= 0.001 then
            return
        end

        local character = player.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        if not rootPart then
            return
        end

        direction = direction.Unit

        local spawnPosition = rootPart.Position + Vector3.new(0, 2, 0) + direction * 3
        local carrot = Instance.new("Part")
        carrot.Name = "CarrotProjectile"
        carrot.Size = Vector3.new(0.5, 0.5, 2)
        carrot.CFrame = CFrame.lookAt(spawnPosition, spawnPosition + direction)
        carrot.Color = BrickColor.new("Bright orange").Color
        carrot.Material = Enum.Material.Neon
        carrot.CanCollide = false
        carrot.CanTouch = true
        carrot.Massless = true
        carrot.Parent = workspace
        carrot:SetNetworkOwner(nil)
        carrot.AssemblyLinearVelocity = direction * Config.CarrotSpeed

        local hitConnection
        hitConnection = carrot.Touched:Connect(function(hit)
            if not carrot.Parent or not hit or hit:IsDescendantOf(character) then
                return
            end

            local targetCharacter = hit:FindFirstAncestorOfClass("Model")
            local targetPlayer = targetCharacter and game.Players:GetPlayerFromCharacter(targetCharacter)
            if targetPlayer and GameManager.IsHunter(targetPlayer) then
                if not StatusEffects.ConsumeShield(targetPlayer) then
                    StatusEffects.ApplySlow(targetPlayer, Config.SlowDuration)
                    local hits = PlayerStats.Increment(targetPlayer, "hits", 1)
                    if hits >= Config.CarrotHitThreshold then
                        PlayerStats.Set(targetPlayer, "hits", 0)
                        StatusEffects.ClearAll(targetPlayer)
                        ArenaRuntime.SendPlayerToHunterPen(targetPlayer)
                    end
                end

                destroyProjectile(carrot, hitConnection)
            elseif targetCharacter and PracticeBots.ApplyCarrotHit(targetCharacter) then
                destroyProjectile(carrot, hitConnection)
            elseif hit.CanCollide and hit ~= workspace.Terrain then
                destroyProjectile(carrot, hitConnection)
            end
        end)

        task.delay(Config.CarrotLifetime, function()
            if hitConnection and hitConnection.Connected then
                hitConnection:Disconnect()
            end
            if carrot.Parent then
                carrot:Destroy()
            end
        end)
    end)
end

return CarrotServer
