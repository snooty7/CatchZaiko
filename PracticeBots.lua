local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local StatusEffects = require(script.Parent:WaitForChild("StatusEffects"))
local ArenaRuntime = require(script.Parent:WaitForChild("FarmArena"):WaitForChild("ArenaRuntime"))

local PracticeBots = {}

local RequestRole = {
    Rabbit = "Rabbit",
    Hunter = "Hunter",
}

local BotRole = {
    Rabbit = "Rabbit",
    Hunter = "Hunter",
}

local started = false
local requestedCountByUserId = {}
local requestedRoleByUserId = {}
local activeBots = {}
local botByModel = {}
local currentMode = "off"
local currentPlayer = nil
local currentCatchCallback = nil
local updateConnection = nil

local function getBotFolder()
    local folder = workspace:FindFirstChild("PracticeBots")
    if folder then
        return folder
    end

    folder = Instance.new("Folder")
    folder.Name = "PracticeBots"
    folder.Parent = workspace
    return folder
end

local function isAllowedCount(value)
    for _, allowedValue in ipairs(Config.PracticeBotOptions) do
        if allowedValue == value then
            return true
        end
    end

    return false
end

local function sanitizeCount(value)
    local numericValue = math.floor(tonumber(value) or 0)
    if isAllowedCount(numericValue) then
        return numericValue
    end
    return 0
end

local function sanitizeRole(value)
    if value == RequestRole.Hunter then
        return RequestRole.Hunter
    end
    return RequestRole.Rabbit
end

local function getCurrentPlayerRootPart()
    local character = currentPlayer and currentPlayer.Character
    if not character then
        return nil
    end

    return character:FindFirstChild("HumanoidRootPart")
end

local function moveModelToCFrame(model, cframe)
    if model and model.Parent then
        model:PivotTo(cframe)
    end
end

local function moveBotToHunterPen(botState)
    local hunterPen = ArenaRuntime.GetHunterPen()
    if not hunterPen then
        return
    end

    local offset = Vector3.new(math.random(-10, 10), 4, math.random(-10, 10))
    moveModelToCFrame(botState.model, hunterPen.CFrame + offset)
end

local function moveBotToRabbitSpawn(botState)
    local rabbitSpawn = ArenaRuntime.GetRabbitSpawn()
    if not rabbitSpawn then
        return
    end

    local offset = Vector3.new(math.random(-8, 8), 4, math.random(-8, 8))
    moveModelToCFrame(botState.model, rabbitSpawn.CFrame + offset)
end

local function moveBotToPracticeHunterStart(botState, slotIndex)
    local startCenter = Vector3.new(26, 4, 0)
    local column = math.floor((slotIndex - 1) / 2)
    local lateral = ((slotIndex % 2) == 0 and 1 or -1) * (6 + column * 4)
    local offset = Vector3.new(-column * 8, 0, lateral)
    moveModelToCFrame(botState.model, CFrame.new(startCenter + offset))
end

local function createMotorJoint(parent, name, part0, part1, c0, c1)
    local motor = Instance.new("Motor6D")
    motor.Name = name
    motor.Part0 = part0
    motor.Part1 = part1
    motor.C0 = c0
    motor.C1 = c1
    motor.Parent = parent
    return motor
end

local function createBaseRig(model, role)
    local rootPart = Instance.new("Part")
    rootPart.Name = "HumanoidRootPart"
    rootPart.Size = Vector3.new(2, 2, 1)
    rootPart.Transparency = 1
    rootPart.CanCollide = true
    rootPart.TopSurface = Enum.SurfaceType.Smooth
    rootPart.BottomSurface = Enum.SurfaceType.Smooth
    rootPart.Parent = model

    local torso = Instance.new("Part")
    torso.Name = "Torso"
    torso.Size = Vector3.new(2, 2, 1)
    torso.Transparency = 1
    torso.CanCollide = false
    torso.Parent = model

    local head = Instance.new("Part")
    head.Name = "Head"
    head.Size = Vector3.new(2, 1, 1)
    head.Transparency = 1
    head.CanCollide = false
    head.Parent = model

    local leftArm = Instance.new("Part")
    leftArm.Name = "Left Arm"
    leftArm.Size = Vector3.new(1, 2, 1)
    leftArm.Transparency = 1
    leftArm.CanCollide = false
    leftArm.Parent = model

    local rightArm = leftArm:Clone()
    rightArm.Name = "Right Arm"
    rightArm.Parent = model

    local leftLeg = leftArm:Clone()
    leftLeg.Name = "Left Leg"
    leftLeg.Parent = model

    local rightLeg = leftArm:Clone()
    rightLeg.Name = "Right Leg"
    rightLeg.Parent = model

    local humanoid = Instance.new("Humanoid")
    humanoid.Name = "Humanoid"
    humanoid.DisplayName = role == BotRole.Rabbit and "Rabbit Bot" or "Hunter Bot"
    humanoid.WalkSpeed = role == BotRole.Rabbit and Config.PracticeRabbitBotWalkSpeed or Config.PracticeBotWalkSpeed
    humanoid.JumpPower = Config.JumpPower
    humanoid.Parent = model

    model.PrimaryPart = rootPart
    local joints = {
        root = createMotorJoint(rootPart, "RootJoint", rootPart, torso, CFrame.new(0, 0, 0), CFrame.new(0, 0, 0)),
        neck = createMotorJoint(torso, "Neck", torso, head, CFrame.new(0, 1, 0), CFrame.new(0, -0.5, 0)),
        leftShoulder = createMotorJoint(torso, "Left Shoulder", torso, leftArm, CFrame.new(-1, 0.5, 0), CFrame.new(0, 0.5, 0)),
        rightShoulder = createMotorJoint(torso, "Right Shoulder", torso, rightArm, CFrame.new(1, 0.5, 0), CFrame.new(0, 0.5, 0)),
        leftHip = createMotorJoint(torso, "Left Hip", torso, leftLeg, CFrame.new(-0.5, -1, 0), CFrame.new(0, 1, 0)),
        rightHip = createMotorJoint(torso, "Right Hip", torso, rightLeg, CFrame.new(0.5, -1, 0), CFrame.new(0, 1, 0)),
    }

    local parts = {
        torso = torso,
        head = head,
        leftArm = leftArm,
        rightArm = rightArm,
        leftLeg = leftLeg,
        rightLeg = rightLeg,
    }

    torso.CFrame = rootPart.CFrame
    head.CFrame = torso.CFrame * CFrame.new(0, 1.5, 0)
    leftArm.CFrame = torso.CFrame * CFrame.new(-1.5, 0, 0)
    rightArm.CFrame = torso.CFrame * CFrame.new(1.5, 0, 0)
    leftLeg.CFrame = torso.CFrame * CFrame.new(-0.5, -2, 0)
    rightLeg.CFrame = torso.CFrame * CFrame.new(0.5, -2, 0)

    return humanoid, rootPart, parts, joints
end

local function findTemplate(name)
    local template = ReplicatedStorage:FindFirstChild(name)
    if template and template:IsA("Model") then
        return template
    end
    return nil
end

local function getShellConfig(templateName)
    return Config.AvatarShells and Config.AvatarShells[templateName]
end

local function createRigVisualPart(parent, attachPart, name, size, offset, color, shape, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Shape = shape or Enum.PartType.Block
    part.CanCollide = false
    part.CanTouch = false
    part.Massless = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.CFrame = attachPart.CFrame * offset
    part.Parent = parent

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = attachPart
    weld.Part1 = part
    weld.Parent = part

    return part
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

local function attachShellTemplate(model, rootPart, templateName, shellName, fallbackColor)
    local template = findTemplate(templateName)
    local shellConfig = getShellConfig(templateName)
    if shellConfig and shellConfig.Enabled == false then
        return nil
    end

    if not template then
        local fallback = Instance.new("Part")
        fallback.Name = shellName
        fallback.Size = Vector3.new(2.6, 5.5, 2.1)
        fallback.Color = fallbackColor
        fallback.Material = Enum.Material.SmoothPlastic
        fallback.CanCollide = false
        fallback.Massless = true
        fallback.Parent = model
        fallback.CFrame = rootPart.CFrame * CFrame.new(0, -1.2, 0)

        local weld = Instance.new("WeldConstraint")
        weld.Part0 = rootPart
        weld.Part1 = fallback
        weld.Parent = fallback

        return fallback
    end

    local shell = template:Clone()
    shell.Name = shellName
    shell.Parent = model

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

local function attachFallbackRabbitVisual(model, parts)
    local visuals = {}
    local white = Color3.fromRGB(247, 244, 237)
    local pink = Color3.fromRGB(255, 173, 214)
    local dark = Color3.fromRGB(56, 48, 44)
    local anchor = parts.torso

    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitBody", Vector3.new(2.2, 2.8, 1.9), CFrame.new(0, 0.15, 0), white, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitHead", Vector3.new(1.55, 1.45, 1.45), CFrame.new(0, 1.75, -0.1), white, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitEarLeft", Vector3.new(0.34, 1.8, 0.34), CFrame.new(-0.32, 3.0, -0.04) * CFrame.Angles(math.rad(-6), 0, math.rad(-12)), white))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitEarRight", Vector3.new(0.34, 1.8, 0.34), CFrame.new(0.32, 3.0, -0.04) * CFrame.Angles(math.rad(-6), 0, math.rad(12)), white))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitEarInnerLeft", Vector3.new(0.13, 1.1, 0.1), CFrame.new(-0.32, 2.95, -0.18) * CFrame.Angles(math.rad(-6), 0, math.rad(-12)), pink, Enum.PartType.Block, Enum.Material.Neon))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitEarInnerRight", Vector3.new(0.13, 1.1, 0.1), CFrame.new(0.32, 2.95, -0.18) * CFrame.Angles(math.rad(-6), 0, math.rad(12)), pink, Enum.PartType.Block, Enum.Material.Neon))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitEyeLeft", Vector3.new(0.13, 0.13, 0.13), CFrame.new(-0.22, 1.82, -0.78), dark, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitEyeRight", Vector3.new(0.13, 0.13, 0.13), CFrame.new(0.22, 1.82, -0.78), dark, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitNose", Vector3.new(0.15, 0.13, 0.13), CFrame.new(0, 1.55, -0.86), pink, Enum.PartType.Ball, Enum.Material.Neon))
    table.insert(visuals, createRigVisualPart(model, anchor, "RabbitTail", Vector3.new(0.62, 0.62, 0.62), CFrame.new(0, -0.45, 1.02), white, Enum.PartType.Ball))

    return visuals
end

local function attachAstronautVisual(model, parts, accentColor)
    local visuals = {}
    local suitWhite = Color3.fromRGB(230, 230, 235)
    local dark = Color3.fromRGB(34, 34, 38)
    local glass = Color3.fromRGB(170, 210, 255)
    local metal = Color3.fromRGB(122, 128, 138)

    table.insert(visuals, createRigVisualPart(model, parts.torso, "SuitTorso", Vector3.new(2.3, 2.6, 1.7), CFrame.new(0, 0, 0), suitWhite, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.torso, "SuitCollar", Vector3.new(2.5, 0.35, 2.1), CFrame.new(0, 0.95, 0), dark, Enum.PartType.Cylinder))
    table.insert(visuals, createRigVisualPart(model, parts.head, "HelmetShell", Vector3.new(1.9, 1.9, 1.9), CFrame.new(0, 0.1, 0), suitWhite, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.head, "HelmetGlass", Vector3.new(1.2, 1.1, 0.2), CFrame.new(0, 0.05, -0.78), glass, Enum.PartType.Block, Enum.Material.Glass))
    table.insert(visuals, createRigVisualPart(model, parts.head, "FlamingoNeck", Vector3.new(0.22, 1.1, 0.22), CFrame.new(0.12, 0.9, -0.05) * CFrame.Angles(math.rad(-20), 0, math.rad(20)), accentColor, Enum.PartType.Cylinder))
    table.insert(visuals, createRigVisualPart(model, parts.head, "FlamingoHead", Vector3.new(0.6, 0.45, 0.55), CFrame.new(0.25, 1.38, 0.02), accentColor, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.head, "FlamingoBeak", Vector3.new(0.15, 0.35, 0.15), CFrame.new(0.45, 1.28, 0.02) * CFrame.Angles(math.rad(0), 0, math.rad(90)), Color3.fromRGB(63, 63, 66), Enum.PartType.Cylinder))
    table.insert(visuals, createRigVisualPart(model, parts.leftArm, "LeftSuitArm", Vector3.new(0.95, 2.1, 0.95), CFrame.new(0, 0, 0), suitWhite, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.rightArm, "RightSuitArm", Vector3.new(0.95, 2.1, 0.95), CFrame.new(0, 0, 0), suitWhite, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.leftArm, "LeftGlove", Vector3.new(0.8, 0.8, 0.8), CFrame.new(0, -1.1, 0), dark, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.rightArm, "RightGlove", Vector3.new(0.8, 0.8, 0.8), CFrame.new(0, -1.1, 0), dark, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.leftLeg, "LeftSuitLeg", Vector3.new(1, 2.1, 1), CFrame.new(0, 0, 0), suitWhite, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.rightLeg, "RightSuitLeg", Vector3.new(1, 2.1, 1), CFrame.new(0, 0, 0), suitWhite, Enum.PartType.Ball))
    table.insert(visuals, createRigVisualPart(model, parts.leftLeg, "LeftBoot", Vector3.new(0.95, 0.7, 1.1), CFrame.new(0, -1.15, 0.12), dark, Enum.PartType.Block))
    table.insert(visuals, createRigVisualPart(model, parts.rightLeg, "RightBoot", Vector3.new(0.95, 0.7, 1.1), CFrame.new(0, -1.15, 0.12), dark, Enum.PartType.Block))
    table.insert(visuals, createRigVisualPart(model, parts.rightArm, "PistolBody", Vector3.new(0.35, 0.8, 0.35), CFrame.new(0, -1.1, -0.25), metal, Enum.PartType.Block))
    table.insert(visuals, createRigVisualPart(model, parts.rightArm, "PistolBarrel", Vector3.new(0.25, 0.65, 0.25), CFrame.new(0, -1.55, -0.45), metal, Enum.PartType.Cylinder))

    return visuals
end

local function createBillboard(head, text, textColor)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "BotLabel"
    billboard.Size = UDim2.new(0, 124, 0, 30)
    billboard.StudsOffset = Vector3.new(0, 2.8, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundColor3 = Color3.fromRGB(38, 22, 18)
    label.BackgroundTransparency = 0.15
    label.BorderSizePixel = 0
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = textColor
    label.TextSize = 14
    label.Parent = billboard

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = label
end

local function emitWebShotVisual(position)
    local orb = Instance.new("Part")
    orb.Name = "BotWebShot"
    orb.Shape = Enum.PartType.Ball
    orb.Size = Vector3.new(1.2, 1.2, 1.2)
    orb.Color = Color3.fromRGB(248, 248, 255)
    orb.Material = Enum.Material.Neon
    orb.CanCollide = false
    orb.CanTouch = false
    orb.Anchored = true
    orb.Position = position
    orb.Parent = workspace

    task.delay(0.35, function()
        if orb.Parent then
            orb:Destroy()
        end
    end)
end

local function fireBotWebShot(botState, targetRootPart)
    if not botState or not targetRootPart or not botState.rootPart then
        return
    end

    local now = os.clock()
    if (botState.nextShotAt or 0) > now then
        return
    end

    botState.nextShotAt = now + 1.2
    emitWebShotVisual(botState.rootPart.Position + Vector3.new(0, 1.7, 0))

    task.delay(0.18, function()
        if botByModel[botState.model] ~= botState then
            return
        end

        if not targetRootPart.Parent then
            return
        end

        if (targetRootPart.Position - botState.rootPart.Position).Magnitude > 34 then
            return
        end

        if currentMode == "human_rabbit" then
            StatusEffects.ApplyNet(currentPlayer, 1.4)
        elseif currentMode == "human_hunter" then
            local rabbitBot = PracticeBots.GetRabbitBot()
            if rabbitBot and rabbitBot.rootPart == targetRootPart then
                rabbitBot.netUntil = math.max(rabbitBot.netUntil, os.clock() + 1.4)
            end
        end
    end)
end

local function createBotModel(index, role)
    local model = Instance.new("Model")
    model.Name = string.format("PracticeBot%d", index)
    model:SetAttribute("IsPracticeBot", true)
    model:SetAttribute("PracticeRole", role)

    local humanoid, rootPart, parts, joints = createBaseRig(model, role)

    local shellName
    local labelText
    local labelColor

    if role == BotRole.Rabbit then
        shellName = "RabbitAvatar"
        labelText = "RABBIT BOT"
        labelColor = Color3.fromRGB(255, 193, 227)
    else
        shellName = index % 2 == 0 and "HunterBotB" or "HunterBotA"
        labelText = string.format("BOT %d", index)
        labelColor = Color3.fromRGB(255, 228, 149)
    end

    local shell = nil
    local rabbitFallbackVisuals
    local astronautVisuals
    if role == BotRole.Rabbit then
        rabbitFallbackVisuals = attachFallbackRabbitVisual(model, parts)
    else
        local accentColor = index % 2 == 0 and Color3.fromRGB(255, 150, 210) or Color3.fromRGB(240, 210, 70)
        astronautVisuals = attachAstronautVisual(model, parts, accentColor)
    end

    createBillboard(parts.head, labelText, labelColor)

    model.Parent = getBotFolder()

    local botState = {
        model = model,
        role = role,
        humanoid = humanoid,
        rootPart = rootPart,
        joints = joints,
        shell = shell,
        rabbitFallbackVisuals = rabbitFallbackVisuals,
        astronautVisuals = astronautVisuals,
        slotIndex = index,
        hits = 0,
        slowUntil = 0,
        netUntil = 0,
        nextMoveAt = 0,
        nextShotAt = 0,
        touchDebounceUntil = 0,
        diedConnection = nil,
        touchConnection = nil,
    }

    botState.diedConnection = humanoid.Died:Connect(function()
        task.delay(0.8, function()
            if botByModel[model] ~= botState then
                return
            end

            botState.humanoid.Health = botState.humanoid.MaxHealth
            botState.hits = 0
            botState.slowUntil = 0
            botState.netUntil = 0
            if botState.role == BotRole.Rabbit then
                moveBotToRabbitSpawn(botState)
            else
                moveBotToHunterPen(botState)
            end
        end)
    end)

    botState.touchConnection = rootPart.Touched:Connect(function(hit)
        if workspace:GetAttribute("RoundPhase") ~= "round" then
            return
        end

        local now = os.clock()
        if botState.touchDebounceUntil > now then
            return
        end

        if botState.role == BotRole.Hunter then
            local rabbitCharacter = currentPlayer and currentMode == "human_rabbit" and currentPlayer.Character or nil
            if rabbitCharacter and hit:IsDescendantOf(rabbitCharacter) then
                botState.touchDebounceUntil = now + 0.75
                if currentCatchCallback then
                    currentCatchCallback()
                end
            end
        else
            local playerCharacter = currentPlayer and currentMode == "human_hunter" and currentPlayer.Character or nil
            if playerCharacter and hit:IsDescendantOf(playerCharacter) then
                botState.touchDebounceUntil = now + 0.75
                if currentCatchCallback then
                    currentCatchCallback()
                end
            end
        end
    end)

    table.insert(activeBots, botState)
    botByModel[model] = botState

    if role == BotRole.Rabbit then
        moveBotToRabbitSpawn(botState)
    else
        moveBotToPracticeHunterStart(botState, index)
    end

    return botState
end

local function clearBot(botState)
    if botState.diedConnection then
        botState.diedConnection:Disconnect()
    end
    if botState.touchConnection then
        botState.touchConnection:Disconnect()
    end
    if botState.model and botState.model.Parent then
        botState.model:Destroy()
    end
end

function PracticeBots.GetRabbitBot()
    for _, botState in ipairs(activeBots) do
        if botState.role == BotRole.Rabbit then
            return botState
        end
    end
    return nil
end

local function getHunterBots()
    local hunterBots = {}
    for _, botState in ipairs(activeBots) do
        if botState.role == BotRole.Hunter then
            table.insert(hunterBots, botState)
        end
    end
    return hunterBots
end

local function getNearestHunterPosition(rabbitPosition)
    local nearestPosition
    local nearestDistance = math.huge

    local playerRootPart = getCurrentPlayerRootPart()
    if playerRootPart then
        local distance = (playerRootPart.Position - rabbitPosition).Magnitude
        if distance < nearestDistance then
            nearestDistance = distance
            nearestPosition = playerRootPart.Position
        end
    end

    for _, hunterBot in ipairs(getHunterBots()) do
        if hunterBot.rootPart and hunterBot.rootPart.Parent then
            local distance = (hunterBot.rootPart.Position - rabbitPosition).Magnitude
            if distance < nearestDistance then
                nearestDistance = distance
                nearestPosition = hunterBot.rootPart.Position
            end
        end
    end

    return nearestPosition
end

local function getGroundAwareDestination(origin, direction, distance)
    local horizontalDirection = Vector3.new(direction.X, 0, direction.Z)
    if horizontalDirection.Magnitude < 0.001 then
        horizontalDirection = Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
    end

    horizontalDirection = horizontalDirection.Unit
    local target = origin + horizontalDirection * distance + Vector3.new(math.random(-8, 8), 0, math.random(-8, 8))
    return Vector3.new(target.X, origin.Y, target.Z)
end

local function setBotMovementState(botState, now)
    if now < botState.netUntil then
        botState.humanoid.WalkSpeed = 0
        botState.humanoid:Move(Vector3.zero)
        return false
    end

    if botState.role == BotRole.Rabbit then
        botState.humanoid.WalkSpeed = now < botState.slowUntil and Config.SlowWalk or Config.PracticeRabbitBotWalkSpeed
    else
        botState.humanoid.WalkSpeed = now < botState.slowUntil and Config.SlowWalk or Config.PracticeBotWalkSpeed
    end

    return true
end

local function updateHumanRabbitMode(now)
    local rabbitRootPart = getCurrentPlayerRootPart()
    if not rabbitRootPart then
        return
    end

    for _, hunterBot in ipairs(getHunterBots()) do
        local rootPart = hunterBot.rootPart
        if not rootPart or not rootPart.Parent then
            continue
        end

        if rootPart.Position.Y < -25 then
            moveBotToHunterPen(hunterBot)
        end

        if not setBotMovementState(hunterBot, now) then
            continue
        end

        local moveDirection = hunterBot.humanoid.MoveDirection
        local isMoving = moveDirection.Magnitude > 0.05
        local swing = isMoving and math.sin(now * 9) * 0.8 or 0
        hunterBot.joints.leftShoulder.Transform = CFrame.Angles(swing, 0, 0)
        hunterBot.joints.rightShoulder.Transform = CFrame.Angles(-swing, 0, 0)
        hunterBot.joints.leftHip.Transform = CFrame.Angles(-swing, 0, 0)
        hunterBot.joints.rightHip.Transform = CFrame.Angles(swing, 0, 0)

        local distance = (rabbitRootPart.Position - rootPart.Position).Magnitude
        if distance <= Config.PracticeBotCatchDistance then
            if currentCatchCallback then
                currentCatchCallback()
            end
            return
        end

        if distance <= 34 then
            fireBotWebShot(hunterBot, rabbitRootPart)
        end

        if hunterBot.nextMoveAt <= now then
            hunterBot.nextMoveAt = now + Config.PracticeBotMoveInterval
            hunterBot.humanoid:MoveTo(rabbitRootPart.Position + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4)))
        end
    end
end

local function updateHumanHunterMode(now)
    local rabbitBot = PracticeBots.GetRabbitBot()
    if not rabbitBot or not rabbitBot.rootPart or not rabbitBot.rootPart.Parent then
        return
    end

    local rabbitRootPart = rabbitBot.rootPart
    local playerRootPart = getCurrentPlayerRootPart()

    if playerRootPart and (playerRootPart.Position - rabbitRootPart.Position).Magnitude <= Config.PracticeBotCatchDistance then
        if currentCatchCallback then
            currentCatchCallback()
        end
        return
    end

    for _, hunterBot in ipairs(getHunterBots()) do
        local rootPart = hunterBot.rootPart
        if not rootPart or not rootPart.Parent then
            continue
        end

        if rootPart.Position.Y < -25 then
            moveBotToHunterPen(hunterBot)
        end

        if not setBotMovementState(hunterBot, now) then
            continue
        end

        local hunterMoveDirection = hunterBot.humanoid.MoveDirection
        local hunterMoving = hunterMoveDirection.Magnitude > 0.05
        local hunterSwing = hunterMoving and math.sin(now * 9) * 0.8 or 0
        hunterBot.joints.leftShoulder.Transform = CFrame.Angles(hunterSwing, 0, 0)
        hunterBot.joints.rightShoulder.Transform = CFrame.Angles(-hunterSwing, 0, 0)
        hunterBot.joints.leftHip.Transform = CFrame.Angles(-hunterSwing, 0, 0)
        hunterBot.joints.rightHip.Transform = CFrame.Angles(hunterSwing, 0, 0)

        local distance = (rabbitRootPart.Position - rootPart.Position).Magnitude
        if distance <= Config.PracticeBotCatchDistance then
            if currentCatchCallback then
                currentCatchCallback()
            end
            return
        end

        if distance <= 34 then
            fireBotWebShot(hunterBot, rabbitRootPart)
        end

        if hunterBot.nextMoveAt <= now then
            hunterBot.nextMoveAt = now + Config.PracticeBotMoveInterval
            hunterBot.humanoid:MoveTo(rabbitRootPart.Position + Vector3.new(math.random(-3, 3), 0, math.random(-3, 3)))
        end
    end

    if rabbitRootPart.Position.Y < -25 then
        moveBotToRabbitSpawn(rabbitBot)
    end

    if not setBotMovementState(rabbitBot, now) then
        return
    end

    local rabbitMoveDirection = rabbitBot.humanoid.MoveDirection
    local rabbitMoving = rabbitMoveDirection.Magnitude > 0.05
    local rabbitSwing = rabbitMoving and math.sin(now * 10) * 0.55 or 0
    rabbitBot.joints.leftShoulder.Transform = CFrame.Angles(rabbitSwing, 0, 0)
    rabbitBot.joints.rightShoulder.Transform = CFrame.Angles(-rabbitSwing, 0, 0)
    rabbitBot.joints.leftHip.Transform = CFrame.Angles(-rabbitSwing, 0, 0)
    rabbitBot.joints.rightHip.Transform = CFrame.Angles(rabbitSwing, 0, 0)

    if rabbitBot.nextMoveAt <= now then
        rabbitBot.nextMoveAt = now + Config.PracticeBotMoveInterval

        local nearestHunterPosition = getNearestHunterPosition(rabbitRootPart.Position)
        if nearestHunterPosition then
            local fleeDirection = rabbitRootPart.Position - nearestHunterPosition
            rabbitBot.humanoid:MoveTo(getGroundAwareDestination(rabbitRootPart.Position, fleeDirection, 26))
        else
            rabbitBot.humanoid:MoveTo(rabbitRootPart.Position + Vector3.new(math.random(-18, 18), 0, math.random(-18, 18)))
        end
    end
end

local function updateBots()
    if workspace:GetAttribute("RoundPhase") ~= "round" then
        return
    end

    local now = os.clock()
    if currentMode == "human_rabbit" then
        updateHumanRabbitMode(now)
    elseif currentMode == "human_hunter" then
        updateHumanHunterMode(now)
    end
end

local function ensureUpdateLoop()
    if updateConnection then
        return
    end

    updateConnection = RunService.Heartbeat:Connect(updateBots)
end

local function sendStateToClient(player)
    if player and player.Parent == Players then
        RemoteEvents.UpdatePracticeBots:FireClient(player, sanitizeCount(requestedCountByUserId[player.UserId]))
        RemoteEvents.UpdatePracticeRole:FireClient(player, sanitizeRole(requestedRoleByUserId[player.UserId]))
    end
end

function PracticeBots.GetRequestedCount(player)
    if not player then
        return 0
    end
    return sanitizeCount(requestedCountByUserId[player.UserId])
end

function PracticeBots.GetRequestedRole(player)
    if not player then
        return RequestRole.Rabbit
    end
    return sanitizeRole(requestedRoleByUserId[player.UserId])
end

function PracticeBots.GetBotFromCharacter(character)
    if not character then
        return nil
    end
    return botByModel[character]
end

function PracticeBots.ApplyCarrotHit(character)
    local botState = PracticeBots.GetBotFromCharacter(character)
    if not botState or botState.role ~= BotRole.Hunter then
        return false
    end

    botState.slowUntil = os.clock() + Config.SlowDuration
    botState.hits += 1

    if botState.hits >= Config.CarrotHitThreshold then
        botState.hits = 0
        botState.slowUntil = 0
        botState.netUntil = 0
        moveBotToHunterPen(botState)
    end

    return true
end

function PracticeBots.ApplyNet(character, duration)
    local botState = PracticeBots.GetBotFromCharacter(character)
    if not botState then
        return false
    end

    botState.netUntil = math.max(botState.netUntil, os.clock() + duration)
    return true
end

function PracticeBots.HandleBananaHit(character)
    local botState = PracticeBots.GetBotFromCharacter(character)
    if not botState then
        return false
    end

    botState.hits = 0
    botState.slowUntil = 0
    botState.netUntil = 0

    if botState.role == BotRole.Rabbit then
        moveBotToRabbitSpawn(botState)
    else
        moveBotToHunterPen(botState)
    end

    return true
end

function PracticeBots.StartRound(mode, player, botCount, catchCallback)
    PracticeBots.EndRound()

    currentMode = mode or "off"
    currentPlayer = player
    currentCatchCallback = catchCallback

    if currentMode == "human_hunter" then
        createBotModel(1, BotRole.Rabbit)
        for index = 2, botCount do
            createBotModel(index, BotRole.Hunter)
        end
    elseif currentMode == "human_rabbit" then
        for index = 1, botCount do
            createBotModel(index, BotRole.Hunter)
        end
    end

    ensureUpdateLoop()
end

function PracticeBots.EndRound()
    currentMode = "off"
    currentPlayer = nil
    currentCatchCallback = nil

    for _, botState in ipairs(activeBots) do
        clearBot(botState)
    end

    table.clear(activeBots)
    table.clear(botByModel)
end

function PracticeBots.Start()
    if started then
        return
    end

    started = true
    ensureUpdateLoop()

    for _, player in ipairs(Players:GetPlayers()) do
        sendStateToClient(player)
    end

    Players.PlayerAdded:Connect(function(player)
        requestedCountByUserId[player.UserId] = requestedCountByUserId[player.UserId] or 0
        requestedRoleByUserId[player.UserId] = requestedRoleByUserId[player.UserId] or RequestRole.Rabbit
        task.defer(sendStateToClient, player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        requestedCountByUserId[player.UserId] = nil
        requestedRoleByUserId[player.UserId] = nil
        if player == currentPlayer then
            PracticeBots.EndRound()
        end
    end)

    RemoteEvents.SetPracticeBots.OnServerEvent:Connect(function(player, requestedCount)
        requestedCountByUserId[player.UserId] = sanitizeCount(requestedCount)
        sendStateToClient(player)
    end)

    RemoteEvents.SetPracticeRole.OnServerEvent:Connect(function(player, requestedRole)
        requestedRoleByUserId[player.UserId] = sanitizeRole(requestedRole)
        sendStateToClient(player)
    end)
end

return PracticeBots
