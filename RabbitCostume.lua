local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RabbitCostume = {}

local activeCostumes = {}

local function createWeldedPart(name, size, color, parentPart, offset, shape, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = typeof(color) == "Color3" and color or BrickColor.new(color).Color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored = false
    part.CanCollide = false
    part.Massless = true
    part.Shape = shape or Enum.PartType.Block
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.CFrame = parentPart.CFrame * offset

    local weldConstraint = Instance.new("WeldConstraint")
    weldConstraint.Part0 = parentPart
    weldConstraint.Part1 = part
    weldConstraint.Parent = part

    part.Parent = parentPart.Parent
    return part
end

local function getShellConfig(templateName)
    return Config.AvatarShells and Config.AvatarShells[templateName]
end

local function fitShellToDesiredHeight(shell, desiredHeight)
    if not shell or not desiredHeight or desiredHeight <= 0 or not shell.ScaleTo then
        return
    end

    local extents = shell:GetExtentsSize()
    local currentHeight = extents.Y
    if currentHeight <= 0.001 then
        return
    end

    shell:ScaleTo(desiredHeight / currentHeight)
end

local function attachModelShell(character, templateModel, templateName, shellName, rootPart)
    if not templateModel or not templateModel:IsA("Model") then
        return nil
    end

    local shellConfig = getShellConfig(templateName)
    if shellConfig and shellConfig.Enabled == false then
        return nil
    end

    local shell = templateModel:Clone()
    shell.Name = shellName
    shell.Parent = character

    local primaryPart = shell.PrimaryPart or shell:FindFirstChildWhichIsA("BasePart", true)
    if not primaryPart then
        shell:Destroy()
        return nil
    end

    shell.PrimaryPart = primaryPart
    if shellConfig then
        fitShellToDesiredHeight(shell, shellConfig.DesiredHeight)
    end
    shell:PivotTo(rootPart.CFrame * CFrame.new((shellConfig and shellConfig.Offset) or Vector3.new(0, -3, 0)))

    for _, descendant in ipairs(shell:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant.Anchored = false
            descendant.CanCollide = false
            descendant.CanTouch = false
            descendant.Massless = true

            if descendant ~= primaryPart then
                local weld = Instance.new("WeldConstraint")
                weld.Part0 = primaryPart
                weld.Part1 = descendant
                weld.Parent = descendant
            end
        end
    end

    local rootWeld = Instance.new("WeldConstraint")
    rootWeld.Part0 = rootPart
    rootWeld.Part1 = primaryPart
    rootWeld.Parent = primaryPart

    return shell
end

local function hideCharacterBody(character)
    local bodyState = {}

    for _, descendant in ipairs(character:GetDescendants()) do
        if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
            bodyState[descendant] = descendant.Transparency
            descendant.Transparency = 1
        elseif descendant:IsA("Decal") then
            bodyState[descendant] = descendant.Transparency
            descendant.Transparency = 1
        end
    end

    return bodyState
end

local function applyFallbackCostume(character, head, rootPart)
    local costume = {}

    local white = Color3.fromRGB(247, 244, 237)
    local warmWhite = Color3.fromRGB(255, 249, 241)
    local pink = Color3.fromRGB(255, 173, 214)
    local softPink = Color3.fromRGB(255, 196, 224)
    local darkBrown = Color3.fromRGB(71, 49, 37)

    table.insert(costume, createWeldedPart(
        "RabbitEarLeft",
        Vector3.new(0.55, 3.1, 0.55),
        white,
        head,
        CFrame.new(-0.52, 1.7, -0.1) * CFrame.Angles(math.rad(-8), 0, math.rad(-12)),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitEarRight",
        Vector3.new(0.55, 3.1, 0.55),
        white,
        head,
        CFrame.new(0.52, 1.7, -0.1) * CFrame.Angles(math.rad(-8), 0, math.rad(12)),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitEarInnerLeft",
        Vector3.new(0.22, 2.1, 0.2),
        pink,
        head,
        CFrame.new(-0.52, 1.72, -0.36) * CFrame.Angles(math.rad(-8), 0, math.rad(-12)),
        Enum.PartType.Block,
        Enum.Material.Neon
    ))
    table.insert(costume, createWeldedPart(
        "RabbitEarInnerRight",
        Vector3.new(0.22, 2.1, 0.2),
        pink,
        head,
        CFrame.new(0.52, 1.72, -0.36) * CFrame.Angles(math.rad(-8), 0, math.rad(12)),
        Enum.PartType.Block,
        Enum.Material.Neon
    ))
    table.insert(costume, createWeldedPart(
        "RabbitCheekLeft",
        Vector3.new(0.45, 0.45, 0.18),
        softPink,
        head,
        CFrame.new(-0.42, -0.05, -0.56),
        Enum.PartType.Ball
    ))
    table.insert(costume, createWeldedPart(
        "RabbitCheekRight",
        Vector3.new(0.45, 0.45, 0.18),
        softPink,
        head,
        CFrame.new(0.42, -0.05, -0.56),
        Enum.PartType.Ball
    ))
    table.insert(costume, createWeldedPart(
        "RabbitNose",
        Vector3.new(0.28, 0.22, 0.2),
        pink,
        head,
        CFrame.new(0, -0.08, -0.59),
        Enum.PartType.Ball,
        Enum.Material.Neon
    ))
    table.insert(costume, createWeldedPart(
        "RabbitToothLeft",
        Vector3.new(0.15, 0.34, 0.12),
        warmWhite,
        head,
        CFrame.new(-0.08, -0.42, -0.58),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitToothRight",
        Vector3.new(0.15, 0.34, 0.12),
        warmWhite,
        head,
        CFrame.new(0.08, -0.42, -0.58),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitWhiskerLeftTop",
        Vector3.new(0.55, 0.03, 0.03),
        darkBrown,
        head,
        CFrame.new(-0.5, -0.14, -0.56) * CFrame.Angles(0, 0, math.rad(12)),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitWhiskerLeftBottom",
        Vector3.new(0.55, 0.03, 0.03),
        darkBrown,
        head,
        CFrame.new(-0.5, -0.24, -0.56) * CFrame.Angles(0, 0, math.rad(-12)),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitWhiskerRightTop",
        Vector3.new(0.55, 0.03, 0.03),
        darkBrown,
        head,
        CFrame.new(0.5, -0.14, -0.56) * CFrame.Angles(0, 0, math.rad(-12)),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitWhiskerRightBottom",
        Vector3.new(0.55, 0.03, 0.03),
        darkBrown,
        head,
        CFrame.new(0.5, -0.24, -0.56) * CFrame.Angles(0, 0, math.rad(12)),
        Enum.PartType.Block
    ))
    table.insert(costume, createWeldedPart(
        "RabbitBelly",
        Vector3.new(1.6, 1.9, 0.45),
        warmWhite,
        rootPart,
        CFrame.new(0, -0.15, -0.6),
        Enum.PartType.Ball
    ))
    table.insert(costume, createWeldedPart(
        "RabbitTail",
        Vector3.new(1.3, 1.3, 1.3),
        white,
        rootPart,
        CFrame.new(0, -0.65, 0.95),
        Enum.PartType.Ball
    ))

    return costume
end

function RabbitCostume.ApplyCostume(player)
    if not player.Character then
        return
    end

    local character = player.Character
    local head = character:FindFirstChild("Head")
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not head or not rootPart then
        return
    end

    RabbitCostume.RemoveCostume(player)

    local bodyState = hideCharacterBody(character)
    local rabbitAvatar = ReplicatedStorage:FindFirstChild("RabbitAvatar")
    local shell = attachModelShell(character, rabbitAvatar, "RabbitAvatar", "RabbitAvatarShell", rootPart)

    if shell then
        activeCostumes[player] = {
            shell = shell,
            bodyState = bodyState,
            fallbackParts = nil,
        }
        return
    end

    activeCostumes[player] = {
        shell = nil,
        bodyState = bodyState,
        fallbackParts = applyFallbackCostume(character, head, rootPart),
    }
end

function RabbitCostume.RemoveCostume(player)
    local active = activeCostumes[player]
    if not active then
        return
    end

    if active.fallbackParts then
        for _, part in ipairs(active.fallbackParts) do
            if part.Parent then
                part:Destroy()
            end
        end
    end

    if active.shell and active.shell.Parent then
        active.shell:Destroy()
    end

    for instance, originalTransparency in pairs(active.bodyState or {}) do
        if instance and instance.Parent then
            instance.Transparency = originalTransparency
        end
    end

    activeCostumes[player] = nil
end

game.Players.PlayerRemoving:Connect(function(player)
    RabbitCostume.RemoveCostume(player)
end)

return RabbitCostume
