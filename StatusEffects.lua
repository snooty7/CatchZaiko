local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Config"))

local StatusEffects = {}

local started = false
local effectsByUserId = {}

local function getEffects(player)
    local effects = effectsByUserId[player.UserId]
    if effects then
        return effects
    end

    effects = {
        slowUntil = 0,
        drinkUntil = 0,
        netUntil = 0,
        shieldUntil = 0,
    }
    effectsByUserId[player.UserId] = effects
    return effects
end

local function getHumanoid(player)
    local character = player.Character
    if not character then
        return nil
    end

    return character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
end

local function hasShield(player)
    return getEffects(player).shieldUntil > os.clock()
end

local function refreshShieldVisual(player)
    local character = player.Character
    if not character then
        return
    end

    local existing = character:FindFirstChild("ShieldEffect")
    if hasShield(player) then
        if not existing then
            local forceField = Instance.new("ForceField")
            forceField.Name = "ShieldEffect"
            forceField.Visible = true
            forceField.Parent = character
        end
    elseif existing then
        existing:Destroy()
    end
end

local function getDesiredWalkSpeed(player)
    local effects = getEffects(player)
    local now = os.clock()

    if effects.netUntil > now then
        return 0
    end

    if effects.slowUntil > now then
        return Config.SlowWalk
    end

    if effects.drinkUntil > now then
        return Config.DrinkBoost
    end

    return Config.NormalWalk
end

local function scheduleRefresh(player, duration)
    task.delay(duration + 0.1, function()
        if player.Parent == Players then
            StatusEffects.ApplyCurrentState(player)
        end
    end)
end

function StatusEffects.ApplyCurrentState(player)
    local humanoid = getHumanoid(player)
    if humanoid then
        local effects = getEffects(player)
        humanoid.WalkSpeed = getDesiredWalkSpeed(player)
        humanoid.JumpPower = Config.JumpPower
        humanoid.AutoRotate = effects.netUntil <= os.clock()
    end

    refreshShieldVisual(player)
end

function StatusEffects.ApplySlow(player, duration)
    local effects = getEffects(player)
    effects.slowUntil = math.max(effects.slowUntil, os.clock() + duration)
    StatusEffects.ApplyCurrentState(player)
    scheduleRefresh(player, duration)
end

function StatusEffects.ApplyDrink(player, duration)
    local effects = getEffects(player)
    effects.drinkUntil = math.max(effects.drinkUntil, os.clock() + duration)
    StatusEffects.ApplyCurrentState(player)
    scheduleRefresh(player, duration)
end

function StatusEffects.ApplyNet(player, duration)
    local effects = getEffects(player)
    effects.netUntil = math.max(effects.netUntil, os.clock() + duration)
    StatusEffects.ApplyCurrentState(player)
    scheduleRefresh(player, duration)
end

function StatusEffects.ApplyShield(player, duration)
    local effects = getEffects(player)
    effects.shieldUntil = math.max(effects.shieldUntil, os.clock() + duration)
    StatusEffects.ApplyCurrentState(player)
    scheduleRefresh(player, duration)
end

function StatusEffects.HasShield(player)
    return hasShield(player)
end

function StatusEffects.ConsumeShield(player)
    if not hasShield(player) then
        return false
    end

    getEffects(player).shieldUntil = 0
    StatusEffects.ApplyCurrentState(player)
    return true
end

function StatusEffects.ClearAll(player)
    effectsByUserId[player.UserId] = {
        slowUntil = 0,
        drinkUntil = 0,
        netUntil = 0,
        shieldUntil = 0,
    }
    StatusEffects.ApplyCurrentState(player)
end

local function bindPlayer(player)
    getEffects(player)

    player.CharacterAdded:Connect(function()
        task.defer(function()
            if player.Parent == Players then
                StatusEffects.ApplyCurrentState(player)
            end
        end)
    end)

    if player.Character then
        task.defer(function()
            if player.Parent == Players then
                StatusEffects.ApplyCurrentState(player)
            end
        end)
    end
end

function StatusEffects.Start()
    if started then
        return
    end

    started = true

    for _, player in ipairs(Players:GetPlayers()) do
        bindPlayer(player)
    end

    Players.PlayerAdded:Connect(bindPlayer)
    Players.PlayerRemoving:Connect(function(player)
        effectsByUserId[player.UserId] = nil
    end)
end

return StatusEffects
