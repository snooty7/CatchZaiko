local Config = {
    MinimumPlayers = 2,
    RoundLength = 300,
    CountdownMin = 5,
    CountdownMax = 15,
    IntermissionLength = 5,

    StartingCoins = 100,
    RabbitReward = 100,
    HunterReward = 50,

    CarrotSpeed = 60,
    CarrotLifetime = 8,
    CarrotHitThreshold = 3,
    SlowDuration = 3,
    SlowWalk = 10,
    NormalWalk = 16,
    JumpPower = 50,

    DrinkDuration = 10,
    DrinkBoost = 24,
    ShieldDuration = 10,

    NetDuration = 3,
    NetSpeed = 35,
    NetLifetime = 5,

    BananaLifetime = 45,
    BananaPlacementDistance = 6,

    PortalCooldown = 1.5,
    AvatarShells = {
        RabbitAvatar = {
            DesiredHeight = 5.5,
            Offset = Vector3.new(0, -1.8, 0),
            Enabled = false,
        },
        HunterBotA = {
            DesiredHeight = 5.7,
            Offset = Vector3.new(0, -1.9, 0),
            Enabled = false,
        },
        HunterBotB = {
            DesiredHeight = 5.7,
            Offset = Vector3.new(0, -1.9, 0),
            Enabled = false,
        },
    },
    PracticeBotWalkSpeed = 22,
    PracticeRabbitBotWalkSpeed = 20,
    PracticeBotCatchDistance = 4.5,
    PracticeBotMoveInterval = 0.2,
    PracticeBotOptions = {0, 3, 4, 5},

    Shop = {
        Banana = {
            Cost = 50,
            Name = "Banana Trap",
            ToolName = "BananaTool",
        },
        EnergyDrink = {
            Cost = 30,
            Name = "Energy Drink",
            ToolName = "EnergyDrinkTool",
        },
        Net = {
            Cost = 40,
            Name = "Net",
            ToolName = "NetTool",
        },
        Shield = {
            Cost = 25,
            Name = "Shield",
            ToolName = "ShieldTool",
        },
    }
}

return Config
