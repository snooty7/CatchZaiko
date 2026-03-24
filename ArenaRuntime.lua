local ArenaRuntime = {}

local FarmArenaBuilder = require(script.Parent.FarmArenaBuilder)

local function ensureArena()
    local arena = workspace:FindFirstChild("FarmArena")
    if arena then
        return arena
    end

    FarmArenaBuilder.Build()
    return workspace:WaitForChild("FarmArena", 5)
end

local function ensureCharacter(player)
    if not player then
        return nil
    end

    local character = player.Character
    if not character then
        player:LoadCharacter()
        character = player.Character or player.CharacterAdded:Wait()
    end

    local rootPart = character:FindFirstChild("HumanoidRootPart") or character:WaitForChild("HumanoidRootPart", 5)
    if not rootPart then
        return nil
    end

    return character
end

local function pivotCharacterTo(player, targetPart, randomizeXZ)
    local character = ensureCharacter(player)
    if not character or not targetPart then
        return false
    end

    local offset = Vector3.zero
    if randomizeXZ then
        offset = Vector3.new(
            math.random(-targetPart.Size.X * 0.35, targetPart.Size.X * 0.35),
            0,
            math.random(-targetPart.Size.Z * 0.35, targetPart.Size.Z * 0.35)
        )
    end

    character:PivotTo(targetPart.CFrame + offset + Vector3.new(0, 4, 0))
    return true
end

function ArenaRuntime.EnsureArena()
    return ensureArena()
end

function ArenaRuntime.GetHunterPen()
    local arena = ensureArena()
    local markers = arena and arena:FindFirstChild("Markers")
    return markers and markers:FindFirstChild("HunterPen")
end

function ArenaRuntime.GetRabbitSpawn()
    local arena = ensureArena()
    local markers = arena and arena:FindFirstChild("Markers")
    return markers and markers:FindFirstChild("RabbitSpawn")
end

function ArenaRuntime.GetWaitingSpawn()
    local arena = ensureArena()
    local waitingSpawns = arena and arena:FindFirstChild("WaitingSpawns")
    local options = {}

    if waitingSpawns then
        for _, child in ipairs(waitingSpawns:GetChildren()) do
            if child:IsA("BasePart") then
                table.insert(options, child)
            end
        end
    end

    if #options == 0 then
        local markers = arena and arena:FindFirstChild("Markers")
        local fallback = markers and markers:FindFirstChild("WaitingSpawn")
        return fallback
    end

    return options[math.random(1, #options)]
end

function ArenaRuntime.GetTeleportPoints()
    local arena = ensureArena()
    local folder = arena and arena:FindFirstChild("TeleportPoints")
    local points = {}

    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("BasePart") then
                table.insert(points, child)
            end
        end
    end

    table.sort(points, function(left, right)
        return left.Name < right.Name
    end)

    return points
end

function ArenaRuntime.GetPortalAnchors()
    local arena = ensureArena()
    local folder = arena and arena:FindFirstChild("PortalAnchors")
    local anchors = {}

    if folder then
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("BasePart") then
                table.insert(anchors, child)
            end
        end
    end

    table.sort(anchors, function(left, right)
        return left.Name < right.Name
    end)

    return anchors
end

function ArenaRuntime.SpawnPlayers(rabbit, hunters)
    local hunterPen = ArenaRuntime.GetHunterPen()
    local rabbitSpawn = ArenaRuntime.GetRabbitSpawn()

    if rabbitSpawn then
        pivotCharacterTo(rabbit, rabbitSpawn, false)
    end

    if hunterPen and hunters then
        for _, hunter in ipairs(hunters) do
            pivotCharacterTo(hunter, hunterPen, true)
        end
    end
end

function ArenaRuntime.SendPlayerToHunterPen(player)
    local hunterPen = ArenaRuntime.GetHunterPen()
    if hunterPen then
        pivotCharacterTo(player, hunterPen, true)
    end
end

function ArenaRuntime.SendPlayerToWaitingSpawn(player)
    local waitingSpawn = ArenaRuntime.GetWaitingSpawn()
    if waitingSpawn then
        pivotCharacterTo(player, waitingSpawn, false)
    end
end

function ArenaRuntime.TeleportPlayerToPoint(player, point)
    if point then
        pivotCharacterTo(player, point, false)
    end
end

return ArenaRuntime
