local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

Players.CharacterAutoLoads = false

local function ensureRemoteEvents()
    local remoteFolder = ReplicatedStorage:FindFirstChild("RemoteEvents")
    if not remoteFolder then
        remoteFolder = Instance.new("Folder")
        remoteFolder.Name = "RemoteEvents"
        remoteFolder.Parent = ReplicatedStorage
    end

    for _, eventName in ipairs({
        "StartRound",
        "AnnounceRoles",
        "UpdateCountdown",
        "ThrowCarrot",
        "PlaceBanana",
        "PurchaseItem",
        "UpdateCoins",
        "SetPracticeBots",
        "SetPracticeRole",
        "UpdatePracticeBots",
        "UpdatePracticeRole",
        "UseEnergyDrink",
        "ThrowNet",
        "UseShield",
    }) do
        if not remoteFolder:FindFirstChild(eventName) then
            local remoteEvent = Instance.new("RemoteEvent")
            remoteEvent.Name = eventName
            remoteEvent.Parent = remoteFolder
        end
    end
end

local function startModule(moduleScript)
    local module = require(moduleScript)
    if type(module) == "table" and type(module.Start) == "function" then
        module.Start()
    end
    return module
end

ensureRemoteEvents()

local farmArenaFolder = ServerScriptService:WaitForChild("FarmArena")

startModule(farmArenaFolder:WaitForChild("InitFarmArena"))
startModule(ServerScriptService:WaitForChild("TerrainTweaks"))
startModule(ServerScriptService:WaitForChild("EconomyServer"))
startModule(ServerScriptService:WaitForChild("PracticeBots"))
startModule(ServerScriptService:WaitForChild("StatusEffects"))
startModule(ServerScriptService:WaitForChild("CarrotServer"))
startModule(ServerScriptService:WaitForChild("BananaServer"))
startModule(ServerScriptService:WaitForChild("GadgetsServer"))
startModule(ServerScriptService:WaitForChild("Portals"))
startModule(ServerScriptService:WaitForChild("GameManager"))

Players.PlayerAdded:Connect(function(player)
    task.defer(function()
        if player.Parent == Players then
            player:LoadCharacter()
        end
    end)
end)

for _, player in ipairs(Players:GetPlayers()) do
    task.defer(function()
        if player.Parent == Players then
            player:LoadCharacter()
        end
    end)
end
