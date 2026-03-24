local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local RabbitCostume = require(script.Parent:WaitForChild("RabbitCostume"))
local EconomyServer = require(script.Parent:WaitForChild("EconomyServer"))
local PlayerStats = require(script.Parent:WaitForChild("PlayerStats"))
local PracticeBots = require(script.Parent:WaitForChild("PracticeBots"))
local StatusEffects = require(script.Parent:WaitForChild("StatusEffects"))
local ArenaRuntime = require(script.Parent:WaitForChild("FarmArena"):WaitForChild("ArenaRuntime"))

local GameManager = {}

local Role = {
    None = "None",
    Rabbit = "Rabbit",
    Hunter = "Hunter",
}

local started = false
local state = {
    phase = "waiting",
    roundActive = false,
    roundEnding = false,
    rabbit = nil,
    hunters = {},
    practiceBotCount = 0,
    practiceMode = nil,
    connections = {},
    lastOutcomeMessage = "Waiting for players...",
}

local function setPhase(phase)
    state.phase = phase
    workspace:SetAttribute("RoundPhase", phase)
end

local function clearConnections()
    for _, connection in ipairs(state.connections) do
        connection:Disconnect()
    end
    table.clear(state.connections)
end

local function removeToolFromPlayer(player, toolName)
    if player.Character then
        local equippedTool = player.Character:FindFirstChild(toolName)
        if equippedTool and equippedTool:IsA("Tool") then
            equippedTool:Destroy()
        end
    end

    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then
        local backpackTool = backpack:FindFirstChild(toolName)
        if backpackTool and backpackTool:IsA("Tool") then
            backpackTool:Destroy()
        end
    end
end

local function resetRoundState()
    clearConnections()

    if state.rabbit then
        RabbitCostume.RemoveCostume(state.rabbit)
    end

    for _, player in ipairs(Players:GetPlayers()) do
        removeToolFromPlayer(player, "CarrotLauncher")
        StatusEffects.ClearAll(player)
        PlayerStats.ResetRound(player)
    end

    PracticeBots.EndRound()
    state.rabbit = nil
    table.clear(state.hunters)
    state.practiceBotCount = 0
    state.practiceMode = nil
    state.roundActive = false
    state.roundEnding = false
    setPhase("waiting")
end

local function announceRoles()
    local hunterUserIds = {}
    for _, hunter in ipairs(state.hunters) do
        table.insert(hunterUserIds, hunter.UserId)
    end

    RemoteEvents.AnnounceRoles:FireAllClients({
        rabbitUserId = state.rabbit and state.rabbit.UserId or nil,
        hunterUserIds = hunterUserIds,
        practiceMode = state.practiceMode,
    })
end

local function fireCountdown(message, seconds)
    RemoteEvents.UpdateCountdown:FireAllClients({
        message = message,
        seconds = seconds,
    })
end

local function canStartRound()
    local playersInServer = Players:GetPlayers()
    if #playersInServer >= Config.MinimumPlayers then
        return true
    end

    if #playersInServer == 1 then
        local practiceBotCount = PracticeBots.GetRequestedCount(playersInServer[1])
        return (#playersInServer + practiceBotCount) >= Config.MinimumPlayers
    end

    return false
end

local function rewardPlayers(winningRole)
    if winningRole == Role.Rabbit then
        if state.rabbit and state.rabbit.Parent == Players then
            EconomyServer.AddCoins(state.rabbit, Config.RabbitReward)
        end
        state.lastOutcomeMessage = "Rabbit survived the round."
    elseif winningRole == Role.Hunter then
        for _, hunter in ipairs(state.hunters) do
            if hunter.Parent == Players then
                EconomyServer.AddCoins(hunter, Config.HunterReward)
            end
        end
        state.lastOutcomeMessage = "Hunters caught the Rabbit."
    else
        state.lastOutcomeMessage = "Round cancelled."
    end

    RemoteEvents.UpdateCountdown:FireAllClients({
        message = state.lastOutcomeMessage,
    })
end

local function setRoles(playersInRound)
    state.practiceBotCount = 0
    state.practiceMode = nil
    local rabbit = playersInRound[math.random(1, #playersInRound)]

    if #playersInRound == 1 then
        local soloPlayer = playersInRound[1]
        local practiceBotCount = PracticeBots.GetRequestedCount(soloPlayer)
        if practiceBotCount > 0 then
            table.clear(state.hunters)
            state.practiceBotCount = practiceBotCount
            if PracticeBots.GetRequestedRole(soloPlayer) == "Hunter" then
                state.rabbit = nil
                state.practiceMode = "human_hunter"
                PlayerStats.SetRole(soloPlayer, Role.Hunter)
                table.insert(state.hunters, soloPlayer)
            else
                state.rabbit = soloPlayer
                state.practiceMode = "human_rabbit"
                PlayerStats.SetRole(soloPlayer, Role.Rabbit)
            end
            return
        end
    end

    state.rabbit = rabbit
    table.clear(state.hunters)

    for _, player in ipairs(playersInRound) do
        if player == rabbit then
            PlayerStats.SetRole(player, Role.Rabbit)
        else
            PlayerStats.SetRole(player, Role.Hunter)
            table.insert(state.hunters, player)
        end
    end
end

local function hasValidCountdownRabbit()
    if state.practiceMode == "human_hunter" then
        return true
    end

    return state.rabbit ~= nil and state.rabbit.Parent == Players
end

local function onRabbitTouched(otherPart)
    if not state.roundActive then
        return
    end

    local otherCharacter = otherPart and otherPart:FindFirstAncestorOfClass("Model")
    if not otherCharacter then
        return
    end

    local otherPlayer = Players:GetPlayerFromCharacter(otherCharacter)
    if otherPlayer and GameManager.IsHunter(otherPlayer) then
        GameManager.EndRound(Role.Hunter, "rabbit_caught")
    end
end

local function bindRoundEndConditions()
    if not state.rabbit or not state.rabbit.Character then
        return
    end

    local rabbitCharacter = state.rabbit.Character
    local rabbitHumanoid = rabbitCharacter:FindFirstChildOfClass("Humanoid")
    local rabbitRootPart = rabbitCharacter:FindFirstChild("HumanoidRootPart")

    if rabbitHumanoid then
        table.insert(state.connections, rabbitHumanoid.Died:Connect(function()
            GameManager.EndRound(Role.Hunter, "rabbit_died")
        end))
    end

    if rabbitRootPart then
        table.insert(state.connections, rabbitRootPart.Touched:Connect(onRabbitTouched))
    end
end

local function sendPlayerToSafeWaitingSpawn(player)
    task.defer(function()
        if player.Parent ~= Players then
            return
        end

        if not state.roundActive then
            ArenaRuntime.EnsureArena()
            ArenaRuntime.SendPlayerToWaitingSpawn(player)
        end
    end)
end

function GameManager.GetRole(player)
    return PlayerStats.GetRole(player)
end

function GameManager.IsRabbit(player)
    return GameManager.GetRole(player) == Role.Rabbit
end

function GameManager.IsHunter(player)
    return GameManager.GetRole(player) == Role.Hunter
end

function GameManager.IsRoundActive()
    return state.roundActive
end

function GameManager.GetRabbit()
    return state.rabbit
end

function GameManager.GetHunters()
    return state.hunters
end

function GameManager.EndRound(winningRole, _reason)
    if state.roundEnding then
        return
    end

    state.roundEnding = true
    state.roundActive = false
    setPhase("intermission")

    rewardPlayers(winningRole)
    resetRoundState()
    setPhase("intermission")
end

function GameManager.Start()
    if started then
        return
    end

    started = true
    math.randomseed(os.time())
    workspace:SetAttribute("RoundPhase", "waiting")

    for _, player in ipairs(Players:GetPlayers()) do
        player.CharacterAdded:Connect(function()
            sendPlayerToSafeWaitingSpawn(player)
        end)
    end

    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function()
            sendPlayerToSafeWaitingSpawn(player)
        end)
    end)

    Players.PlayerRemoving:Connect(function(player)
        if player == state.rabbit then
            if state.roundActive then
                GameManager.EndRound(Role.Hunter, "rabbit_left")
            else
                resetRoundState()
            end
            return
        end

        for index, hunter in ipairs(state.hunters) do
            if hunter == player then
                table.remove(state.hunters, index)
                break
            end
        end

        if state.roundActive and #Players:GetPlayers() < Config.MinimumPlayers then
            GameManager.EndRound(Role.Rabbit, "not_enough_players")
        end
    end)

    task.spawn(function()
        while true do
            if not canStartRound() then
                setPhase("waiting")
                ArenaRuntime.EnsureArena()
                RemoteEvents.UpdateCountdown:FireAllClients({
                    message = string.format("Waiting for %d players...", Config.MinimumPlayers),
                })
                task.wait(2)
            else
                resetRoundState()

                local playersInRound = Players:GetPlayers()
                setRoles(playersInRound)

                ArenaRuntime.EnsureArena()
                ArenaRuntime.SpawnPlayers(state.rabbit, state.hunters)
                if state.practiceBotCount > 0 then
                    PracticeBots.StartRound(state.practiceMode, playersInRound[1], state.practiceBotCount, function()
                        GameManager.EndRound(Role.Hunter, "practice_bot_catch")
                    end)
                end
                if state.rabbit then
                    RabbitCostume.ApplyCostume(state.rabbit)
                    EconomyServer.GiveTool(state.rabbit, "CarrotLauncher")
                end
                announceRoles()

                setPhase("countdown")
                local countdown = math.random(Config.CountdownMin, Config.CountdownMax)
                local countdownCancelled = false

                for remaining = countdown, 1, -1 do
                    if not canStartRound() or not hasValidCountdownRabbit() then
                        countdownCancelled = true
                        break
                    end

                    fireCountdown("Round starts in", remaining)
                    task.wait(1)
                end

                if countdownCancelled then
                    resetRoundState()
                    task.wait(1)
                else
                    setPhase("round")
                    state.roundActive = true
                    bindRoundEndConditions()

                    RemoteEvents.StartRound:FireAllClients({
                        rabbitUserId = state.rabbit and state.rabbit.UserId or nil,
                        roundLength = Config.RoundLength,
                    })

                    local deadline = os.clock() + Config.RoundLength
                    while state.roundActive and os.clock() < deadline do
                        if not canStartRound() then
                            GameManager.EndRound(Role.Rabbit, "not_enough_players")
                            break
                        end
                        task.wait(0.25)
                    end

                    if state.roundActive then
                        GameManager.EndRound(Role.Rabbit, "timer")
                    end

                    for remaining = Config.IntermissionLength, 1, -1 do
                        RemoteEvents.UpdateCountdown:FireAllClients({
                            message = state.lastOutcomeMessage,
                            seconds = remaining,
                        })
                        task.wait(1)
                    end
                end
            end
        end
    end)
end

return GameManager
