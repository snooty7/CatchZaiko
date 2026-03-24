local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local ArenaRuntime = require(script.Parent:WaitForChild("FarmArena"):WaitForChild("ArenaRuntime"))

local Portals = {}
local started = false
local lastTeleportByUserId = {}

local function buildPortal(folder, anchor, index)
    local model = Instance.new("Model")
    model.Name = string.format("Portal%d", index)
    model.Parent = folder

    local centerPosition = anchor.Position + Vector3.new(0, 4, 0)

    local trigger = Instance.new("Part")
    trigger.Name = "Trigger"
    trigger.Size = Vector3.new(5, 8, 1)
    trigger.CFrame = CFrame.new(centerPosition)
    trigger.Anchored = true
    trigger.CanCollide = false
    trigger.CanTouch = true
    trigger.Transparency = 1
    trigger.Parent = model

    local ring = Instance.new("Part")
    ring.Name = "Ring"
    ring.Shape = Enum.PartType.Cylinder
    ring.Size = Vector3.new(0.7, 7.5, 7.5)
    ring.CFrame = trigger.CFrame * CFrame.Angles(0, 0, math.rad(90))
    ring.Anchored = true
    ring.CanCollide = false
    ring.Material = Enum.Material.Neon
    ring.Color = Color3.fromRGB(80, 210, 255)
    ring.Parent = model

    local core = Instance.new("Part")
    core.Name = "Core"
    core.Size = Vector3.new(4.6, 7, 0.2)
    core.CFrame = trigger.CFrame
    core.Anchored = true
    core.CanCollide = false
    core.Material = Enum.Material.ForceField
    core.Color = Color3.fromRGB(40, 135, 170)
    core.Transparency = 0.25
    core.Parent = model

    local attachment = Instance.new("Attachment")
    attachment.Parent = core

    local particles = Instance.new("ParticleEmitter")
    particles.Name = "SpiralParticles"
    particles.Parent = attachment
    particles.Rate = 25
    particles.Lifetime = NumberRange.new(0.8, 1.2)
    particles.Speed = NumberRange.new(0, 0)
    particles.Rotation = NumberRange.new(0, 360)
    particles.RotSpeed = NumberRange.new(90, 180)
    particles.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.4),
        NumberSequenceKeypoint.new(0.5, 0.2),
        NumberSequenceKeypoint.new(1, 0),
    })
    particles.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(1, 1),
    })
    particles.SpreadAngle = Vector2.new(360, 360)
    particles.Acceleration = Vector3.new(0, 0, 0)

    trigger.Touched:Connect(function(hit)
        if workspace:GetAttribute("RoundPhase") ~= "round" then
            return
        end

        local character = hit and hit:FindFirstAncestorOfClass("Model")
        local player = character and game.Players:GetPlayerFromCharacter(character)
        if not player then
            return
        end

        local now = os.clock()
        if (lastTeleportByUserId[player.UserId] or 0) > now then
            return
        end

        local teleportPoints = ArenaRuntime.GetTeleportPoints()
        if #teleportPoints == 0 then
            return
        end

        lastTeleportByUserId[player.UserId] = now + Config.PortalCooldown
        local destination = teleportPoints[math.random(1, #teleportPoints)]
        ArenaRuntime.TeleportPlayerToPoint(player, destination)
    end)
end

function Portals.Start()
    if started then
        return
    end

    started = true

    local arena = ArenaRuntime.EnsureArena()
    local portalFolder = arena:FindFirstChild("Portals")
    if portalFolder then
        portalFolder:Destroy()
    end

    portalFolder = Instance.new("Folder")
    portalFolder.Name = "Portals"
    portalFolder.Parent = arena

    for index, anchor in ipairs(ArenaRuntime.GetPortalAnchors()) do
        buildPortal(portalFolder, anchor, index)
    end
end

return Portals
