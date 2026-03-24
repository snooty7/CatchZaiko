local PlayerStats = {}
local Players = game:GetService("Players")

local statsByUserId = {}

function PlayerStats.Ensure(player)
    local userId = player.UserId
    local playerStats = statsByUserId[userId]

    if not playerStats then
        playerStats = {
            hits = 0,
            role = "None",
        }
        statsByUserId[userId] = playerStats
    end

    return playerStats
end

function PlayerStats.Get(player, key, defaultValue)
    local value = PlayerStats.Ensure(player)[key]
    if value == nil then
        return defaultValue
    end
    return value
end

function PlayerStats.Set(player, key, value)
    PlayerStats.Ensure(player)[key] = value
    return value
end

function PlayerStats.Increment(player, key, amount)
    local nextValue = PlayerStats.Get(player, key, 0) + (amount or 1)
    PlayerStats.Set(player, key, nextValue)
    return nextValue
end

function PlayerStats.SetRole(player, roleName)
    PlayerStats.Set(player, "role", roleName or "None")
end

function PlayerStats.GetRole(player)
    return PlayerStats.Get(player, "role", "None")
end

function PlayerStats.ResetRound(player)
    local playerStats = PlayerStats.Ensure(player)
    playerStats.hits = 0
    playerStats.role = "None"
end

function PlayerStats.Remove(player)
    statsByUserId[player.UserId] = nil
end

Players.PlayerRemoving:Connect(function(player)
    PlayerStats.Remove(player)
end)

return PlayerStats
