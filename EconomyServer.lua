local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Config)
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local EconomyServer = {}
local started = false

local playerCoinsByUserId = {}

local function updateCoins(player)
    if player.Parent == Players then
        RemoteEvents.UpdateCoins:FireClient(player, EconomyServer.GetCoins(player))
    end
end

local function ensureAnimator(humanoid)
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if animator then
        return animator
    end

    animator = Instance.new("Animator")
    animator.Parent = humanoid
    return animator
end

function EconomyServer.GetCoins(player)
    return playerCoinsByUserId[player.UserId] or 0
end

function EconomyServer.SetCoins(player, amount)
    playerCoinsByUserId[player.UserId] = math.max(0, math.floor(amount))
    updateCoins(player)
end

function EconomyServer.AddCoins(player, amount)
    EconomyServer.SetCoins(player, EconomyServer.GetCoins(player) + amount)
end

local function setupCharacter(character)
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    if not humanoid then
        return
    end

    humanoid.WalkSpeed = Config.NormalWalk
    humanoid.JumpPower = Config.JumpPower
    humanoid.AutoRotate = true
    ensureAnimator(humanoid)
end

local function findTool(player, toolName)
    if player.Character then
        local equippedTool = player.Character:FindFirstChild(toolName)
        if equippedTool and equippedTool:IsA("Tool") then
            return equippedTool
        end
    end

    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then
        local backpackTool = backpack:FindFirstChild(toolName)
        if backpackTool and backpackTool:IsA("Tool") then
            return backpackTool
        end
    end

    return nil
end

function EconomyServer.HasTool(player, toolName)
    return findTool(player, toolName) ~= nil
end

function EconomyServer.ConsumeTool(player, toolName)
    local tool = findTool(player, toolName)
    if not tool then
        return false
    end

    tool:Destroy()
    return true
end

function EconomyServer.GiveTool(player, toolName)
    local toolTemplate = ServerStorage:WaitForChild("Tools"):FindFirstChild(toolName)
    local backpack = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
    if not toolTemplate or not backpack then
        return false
    end

    toolTemplate:Clone().Parent = backpack
    return true
end

local function initializePlayer(player)
    if playerCoinsByUserId[player.UserId] == nil then
        playerCoinsByUserId[player.UserId] = Config.StartingCoins
    end

    player.CharacterAdded:Connect(setupCharacter)
    if player.Character then
        setupCharacter(player.Character)
    end

    task.defer(updateCoins, player)
end

function EconomyServer.Start()
    if started then
        return
    end

    started = true

    for _, player in ipairs(Players:GetPlayers()) do
        initializePlayer(player)
    end

    Players.PlayerAdded:Connect(initializePlayer)
    Players.PlayerRemoving:Connect(function(player)
        playerCoinsByUserId[player.UserId] = nil
    end)

    RemoteEvents.PurchaseItem.OnServerEvent:Connect(function(player, itemName)
        local item = Config.Shop[itemName]
        if not item then
            return
        end

        if EconomyServer.GetCoins(player) < item.Cost then
            return
        end

        if not EconomyServer.GiveTool(player, item.ToolName) then
            return
        end

        EconomyServer.SetCoins(player, EconomyServer.GetCoins(player) - item.Cost)
    end)
end

return EconomyServer
