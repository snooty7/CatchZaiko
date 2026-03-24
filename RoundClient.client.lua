local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local roundEndsAt = 0

local roundGui = playerGui:FindFirstChild("CatchZaikoUI")
if not roundGui then
    roundGui = Instance.new("ScreenGui")
    roundGui.Name = "CatchZaikoUI"
    roundGui.ResetOnSpawn = false
    roundGui.Parent = playerGui
end

local banner = roundGui:FindFirstChild("Banner")
if not banner then
    banner = Instance.new("Frame")
    banner.Name = "Banner"
    banner.AnchorPoint = Vector2.new(0.5, 0)
    banner.Position = UDim2.new(0.5, 0, 0, 24)
    banner.Size = UDim2.new(0, 420, 0, 96)
    banner.BackgroundColor3 = Color3.fromRGB(31, 25, 19)
    banner.BorderSizePixel = 0
    banner.Parent = roundGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = banner

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(139, 102, 62)
    stroke.Thickness = 1.5
    stroke.Parent = banner
end

local statusLabel = banner:FindFirstChild("StatusLabel")
if not statusLabel then
    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Position = UDim2.new(0, 18, 0, 14)
    statusLabel.Size = UDim2.new(1, -36, 0, 40)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamBold
    statusLabel.Text = "Waiting for round..."
    statusLabel.TextColor3 = Color3.fromRGB(255, 243, 214)
    statusLabel.TextSize = 26
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = banner
end

local timerLabel = banner:FindFirstChild("TimerLabel")
if not timerLabel then
    timerLabel = Instance.new("TextLabel")
    timerLabel.Name = "TimerLabel"
    timerLabel.Position = UDim2.new(0, 18, 0, 56)
    timerLabel.Size = UDim2.new(1, -36, 0, 24)
    timerLabel.BackgroundTransparency = 1
    timerLabel.Font = Enum.Font.GothamMedium
    timerLabel.Text = ""
    timerLabel.TextColor3 = Color3.fromRGB(214, 192, 153)
    timerLabel.TextSize = 16
    timerLabel.TextXAlignment = Enum.TextXAlignment.Left
    timerLabel.Parent = banner
end

local function formatTime(secondsRemaining)
    local totalSeconds = math.max(0, math.floor(secondsRemaining))
    local minutes = math.floor(totalSeconds / 60)
    local seconds = totalSeconds % 60
    return string.format("Round timer: %d:%02d", minutes, seconds)
end

RemoteEvents.AnnounceRoles.OnClientEvent:Connect(function(payload)
    if type(payload) ~= "table" then
        statusLabel.Text = "Waiting for next round..."
        timerLabel.Text = ""
        return
    end

    local playerIsHunter = false
    if type(payload.hunterUserIds) == "table" then
        for _, hunterUserId in ipairs(payload.hunterUserIds) do
            if hunterUserId == player.UserId then
                playerIsHunter = true
                break
            end
        end
    end

    if payload.rabbitUserId == player.UserId then
        statusLabel.Text = "You are the Rabbit."
        timerLabel.Text = "Use carrots to slow the hunters and survive."
    elseif playerIsHunter then
        statusLabel.Text = "You are a Hunter."
        timerLabel.Text = payload.practiceMode == "human_hunter" and "Use gadgets and touch the Rabbit Bot." or "Touch the Rabbit to end the round."
    else
        statusLabel.Text = "Waiting for next round..."
        timerLabel.Text = ""
    end
end)

RemoteEvents.UpdateCountdown.OnClientEvent:Connect(function(payload)
    roundEndsAt = 0

    if type(payload) == "table" then
        if payload.seconds then
            if payload.message == "Round starts in" or not payload.message then
                statusLabel.Text = string.format("Round starts in %d", payload.seconds)
            else
                statusLabel.Text = string.format("%s Next round in %d", payload.message, payload.seconds)
            end
            timerLabel.Text = ""
        elseif payload.message then
            statusLabel.Text = payload.message
            timerLabel.Text = ""
        end
    end
end)

RemoteEvents.StartRound.OnClientEvent:Connect(function(payload)
    local rabbitUserId = type(payload) == "table" and payload.rabbitUserId or nil
    local roundLength = type(payload) == "table" and payload.roundLength or 0

    roundEndsAt = os.clock() + roundLength
    if rabbitUserId == player.UserId then
        statusLabel.Text = "Run."
    else
        statusLabel.Text = "Catch the Rabbit."
    end
end)

RunService.RenderStepped:Connect(function()
    if roundEndsAt > 0 then
        local secondsRemaining = roundEndsAt - os.clock()
        if secondsRemaining <= 0 then
            roundEndsAt = 0
            timerLabel.Text = ""
        else
            timerLabel.Text = formatTime(secondsRemaining)
        end
    end
end)
