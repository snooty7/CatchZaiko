local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Config)
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local shopGui = script.Parent
shopGui.ResetOnSpawn = false

local buttonByItem = {}
local practiceRoleButtonByName = {}
local practiceButtonByCount = {}
local currentCoins = 0
local currentPracticeCount = 0
local currentPracticeRole = "Rabbit"

local root = shopGui:FindFirstChild("Root")
if not root then
    root = Instance.new("Frame")
    root.Name = "Root"
    root.AnchorPoint = Vector2.new(1, 0)
    root.Position = UDim2.new(1, -24, 0, 24)
    root.Size = UDim2.new(0, 280, 0, 560)
    root.BackgroundColor3 = Color3.fromRGB(47, 37, 23)
    root.BorderSizePixel = 0
    root.Parent = shopGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 18)
    corner.Parent = root

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(168, 128, 73)
    stroke.Thickness = 1.5
    stroke.Parent = root

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 16)
    padding.PaddingBottom = UDim.new(0, 16)
    padding.PaddingLeft = UDim.new(0, 16)
    padding.PaddingRight = UDim.new(0, 16)
    padding.Parent = root

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 36)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.Text = "Farm Shop"
    title.TextColor3 = Color3.fromRGB(255, 239, 191)
    title.TextSize = 24
    title.Parent = root

    local coinLabel = Instance.new("TextLabel")
    coinLabel.Name = "CoinLabel"
    coinLabel.Position = UDim2.new(0, 0, 0, 42)
    coinLabel.Size = UDim2.new(1, 0, 0, 28)
    coinLabel.BackgroundTransparency = 1
    coinLabel.Font = Enum.Font.GothamMedium
    coinLabel.Text = "Coins: 0"
    coinLabel.TextColor3 = Color3.fromRGB(239, 203, 110)
    coinLabel.TextSize = 18
    coinLabel.TextXAlignment = Enum.TextXAlignment.Left
    coinLabel.Parent = root

    local hintLabel = Instance.new("TextLabel")
    hintLabel.Name = "HintLabel"
    hintLabel.Position = UDim2.new(0, 0, 0, 72)
    hintLabel.Size = UDim2.new(1, 0, 0, 34)
    hintLabel.BackgroundTransparency = 1
    hintLabel.Font = Enum.Font.Gotham
    hintLabel.Text = "Buy once-use gadgets for the next chase."
    hintLabel.TextWrapped = true
    hintLabel.TextColor3 = Color3.fromRGB(208, 193, 166)
    hintLabel.TextSize = 13
    hintLabel.TextXAlignment = Enum.TextXAlignment.Left
    hintLabel.Parent = root

    local roleTitle = Instance.new("TextLabel")
    roleTitle.Name = "RoleTitle"
    roleTitle.Position = UDim2.new(0, 0, 0, 112)
    roleTitle.Size = UDim2.new(1, 0, 0, 22)
    roleTitle.BackgroundTransparency = 1
    roleTitle.Font = Enum.Font.GothamMedium
    roleTitle.Text = "Solo practice role"
    roleTitle.TextColor3 = Color3.fromRGB(239, 203, 110)
    roleTitle.TextSize = 15
    roleTitle.TextXAlignment = Enum.TextXAlignment.Left
    roleTitle.Parent = root

    local roleRow = Instance.new("Frame")
    roleRow.Name = "RoleRow"
    roleRow.Position = UDim2.new(0, 0, 0, 138)
    roleRow.Size = UDim2.new(1, 0, 0, 36)
    roleRow.BackgroundTransparency = 1
    roleRow.Parent = root

    local roleLayout = Instance.new("UIListLayout")
    roleLayout.Padding = UDim.new(0, 8)
    roleLayout.FillDirection = Enum.FillDirection.Horizontal
    roleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    roleLayout.Parent = roleRow

    for _, roleName in ipairs({"Rabbit", "Hunter"}) do
        local roleButton = Instance.new("TextButton")
        roleButton.Name = roleName .. "RoleButton"
        roleButton.Size = UDim2.new(0, 92, 1, 0)
        roleButton.BackgroundColor3 = Color3.fromRGB(77, 60, 49)
        roleButton.BorderSizePixel = 0
        roleButton.AutoButtonColor = false
        roleButton.Font = Enum.Font.GothamMedium
        roleButton.Text = roleName
        roleButton.TextColor3 = Color3.fromRGB(255, 244, 220)
        roleButton.TextSize = 16
        roleButton.Parent = roleRow

        local roleCorner = Instance.new("UICorner")
        roleCorner.CornerRadius = UDim.new(0, 12)
        roleCorner.Parent = roleButton

        roleButton.MouseButton1Click:Connect(function()
            RemoteEvents.SetPracticeRole:FireServer(roleName)
        end)

        practiceRoleButtonByName[roleName] = roleButton
    end

    local practiceTitle = Instance.new("TextLabel")
    practiceTitle.Name = "PracticeTitle"
    practiceTitle.Position = UDim2.new(0, 0, 0, 186)
    practiceTitle.Size = UDim2.new(1, 0, 0, 22)
    practiceTitle.BackgroundTransparency = 1
    practiceTitle.Font = Enum.Font.GothamMedium
    practiceTitle.Text = "Solo practice bots"
    practiceTitle.TextColor3 = Color3.fromRGB(239, 203, 110)
    practiceTitle.TextSize = 15
    practiceTitle.TextXAlignment = Enum.TextXAlignment.Left
    practiceTitle.Parent = root

    local practiceHint = Instance.new("TextLabel")
    practiceHint.Name = "PracticeHint"
    practiceHint.Position = UDim2.new(0, 0, 0, 210)
    practiceHint.Size = UDim2.new(1, 0, 0, 34)
    practiceHint.BackgroundTransparency = 1
    practiceHint.Font = Enum.Font.Gotham
    practiceHint.Text = "When you are alone, add 3-5 bots and choose whether you play Rabbit or Hunter."
    practiceHint.TextWrapped = true
    practiceHint.TextColor3 = Color3.fromRGB(208, 193, 166)
    practiceHint.TextSize = 13
    practiceHint.TextXAlignment = Enum.TextXAlignment.Left
    practiceHint.Parent = root

    local practiceFrame = Instance.new("Frame")
    practiceFrame.Name = "PracticeFrame"
    practiceFrame.Position = UDim2.new(0, 0, 0, 250)
    practiceFrame.Size = UDim2.new(1, 0, 0, 86)
    practiceFrame.BackgroundTransparency = 1
    practiceFrame.Parent = root

    local practiceLayout = Instance.new("UIListLayout")
    practiceLayout.Padding = UDim.new(0, 8)
    practiceLayout.FillDirection = Enum.FillDirection.Vertical
    practiceLayout.Parent = practiceFrame

    local optionRow = Instance.new("Frame")
    optionRow.Name = "OptionRow"
    optionRow.Size = UDim2.new(1, 0, 0, 36)
    optionRow.BackgroundTransparency = 1
    optionRow.Parent = practiceFrame

    local optionLayout = Instance.new("UIListLayout")
    optionLayout.Padding = UDim.new(0, 8)
    optionLayout.FillDirection = Enum.FillDirection.Horizontal
    optionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    optionLayout.Parent = optionRow

    for _, practiceCount in ipairs(Config.PracticeBotOptions) do
        local label = practiceCount == 0 and "Off" or tostring(practiceCount)
        local button = Instance.new("TextButton")
        button.Name = string.format("Practice%d", practiceCount)
        button.Size = UDim2.new(0, 56, 1, 0)
        button.BackgroundColor3 = Color3.fromRGB(77, 60, 49)
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Font = Enum.Font.GothamMedium
        button.Text = label
        button.TextColor3 = Color3.fromRGB(255, 244, 220)
        button.TextSize = 16
        button.Parent = optionRow

        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 12)
        buttonCorner.Parent = button

        button.MouseButton1Click:Connect(function()
            RemoteEvents.SetPracticeBots:FireServer(practiceCount)
        end)

        practiceButtonByCount[practiceCount] = button
    end

    local practiceStatus = Instance.new("TextLabel")
    practiceStatus.Name = "PracticeStatus"
    practiceStatus.Size = UDim2.new(1, 0, 0, 32)
    practiceStatus.BackgroundTransparency = 1
    practiceStatus.Font = Enum.Font.Gotham
    practiceStatus.Text = "Solo bots: Off"
    practiceStatus.TextColor3 = Color3.fromRGB(208, 193, 166)
    practiceStatus.TextSize = 13
    practiceStatus.TextWrapped = true
    practiceStatus.TextXAlignment = Enum.TextXAlignment.Left
    practiceStatus.Parent = practiceFrame

    local listFrame = Instance.new("Frame")
    listFrame.Name = "List"
    listFrame.Position = UDim2.new(0, 0, 0, 352)
    listFrame.Size = UDim2.new(1, 0, 1, -352)
    listFrame.BackgroundTransparency = 1
    listFrame.Parent = root

    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 10)
    listLayout.FillDirection = Enum.FillDirection.Vertical
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.Parent = listFrame

    local itemNames = {}
    for itemName in pairs(Config.Shop) do
        table.insert(itemNames, itemName)
    end
    table.sort(itemNames)

    for _, itemName in ipairs(itemNames) do
        local itemData = Config.Shop[itemName]
        local button = Instance.new("TextButton")
        button.Name = itemName .. "Button"
        button.Size = UDim2.new(1, 0, 0, 48)
        button.BackgroundColor3 = Color3.fromRGB(118, 83, 39)
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Font = Enum.Font.GothamMedium
        button.Text = string.format("%s  -  %d coins", itemData.Name, itemData.Cost)
        button.TextColor3 = Color3.fromRGB(255, 244, 220)
        button.TextSize = 16
        button.Parent = listFrame

        local buttonCorner = Instance.new("UICorner")
        buttonCorner.CornerRadius = UDim.new(0, 12)
        buttonCorner.Parent = button

        button.MouseButton1Click:Connect(function()
            if currentCoins >= itemData.Cost then
                RemoteEvents.PurchaseItem:FireServer(itemName)
            end
        end)

        buttonByItem[itemName] = button
    end
end

local function refresh()
    local coinLabel = root:FindFirstChild("CoinLabel")
    if coinLabel then
        coinLabel.Text = string.format("Coins: %d", currentCoins)
    end

    local practiceStatus = root:FindFirstChild("PracticeStatus")
    if practiceStatus then
        if currentPracticeCount > 0 then
            practiceStatus.Text = string.format("Solo bots: %d, role: %s", currentPracticeCount, currentPracticeRole)
        else
            practiceStatus.Text = string.format("Solo bots: Off, role: %s", currentPracticeRole)
        end
    end

    for itemName, button in pairs(buttonByItem) do
        local affordable = currentCoins >= Config.Shop[itemName].Cost
        button.BackgroundColor3 = affordable and Color3.fromRGB(118, 83, 39) or Color3.fromRGB(77, 60, 49)
        button.TextTransparency = affordable and 0 or 0.25
        button.Active = affordable
        button.Selectable = affordable
    end

    for practiceCount, button in pairs(practiceButtonByCount) do
        local selected = practiceCount == currentPracticeCount
        button.BackgroundColor3 = selected and Color3.fromRGB(143, 103, 48) or Color3.fromRGB(77, 60, 49)
    end

    for roleName, button in pairs(practiceRoleButtonByName) do
        local selected = roleName == currentPracticeRole
        button.BackgroundColor3 = selected and Color3.fromRGB(143, 103, 48) or Color3.fromRGB(77, 60, 49)
    end
end

RemoteEvents.UpdateCoins.OnClientEvent:Connect(function(coins)
    if type(coins) == "number" then
        currentCoins = coins
        refresh()
    end
end)

RemoteEvents.UpdatePracticeBots.OnClientEvent:Connect(function(practiceCount)
    if type(practiceCount) == "number" then
        currentPracticeCount = practiceCount
        refresh()
    end
end)

RemoteEvents.UpdatePracticeRole.OnClientEvent:Connect(function(practiceRole)
    if practiceRole == "Rabbit" or practiceRole == "Hunter" then
        currentPracticeRole = practiceRole
        refresh()
    end
end)

refresh()
