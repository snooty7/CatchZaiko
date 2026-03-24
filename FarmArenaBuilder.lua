local FarmArenaBuilder = {}

local function ensureFolder(parent, name)
    local folder = parent:FindFirstChild(name)
    if folder then
        return folder
    end

    folder = Instance.new("Folder")
    folder.Name = name
    folder.Parent = parent
    return folder
end

local function ensurePart(parent, name, properties)
    local part = parent:FindFirstChild(name)
    if not part then
        part = Instance.new("Part")
        part.Name = name
        part.Anchored = true
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.Parent = parent
    end

    for propertyName, value in pairs(properties) do
        part[propertyName] = value
    end

    return part
end

local function ensureParts(parent, definitions)
    for _, definition in ipairs(definitions) do
        ensurePart(parent, definition.name, definition.properties)
    end
end

local function createFenceRing(parent, center, size)
    local halfX = size.X * 0.5
    local halfZ = size.Z * 0.5
    local fenceHeight = 5
    local thickness = 1

    ensureParts(parent, {
        {
            name = "NorthFence",
            properties = {
                Size = Vector3.new(size.X + 2, fenceHeight, thickness),
                Position = center + Vector3.new(0, fenceHeight * 0.5, -halfZ),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(83, 55, 34),
                CanCollide = true,
            },
        },
        {
            name = "SouthFence",
            properties = {
                Size = Vector3.new(size.X + 2, fenceHeight, thickness),
                Position = center + Vector3.new(0, fenceHeight * 0.5, halfZ),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(83, 55, 34),
                CanCollide = true,
            },
        },
        {
            name = "WestFence",
            properties = {
                Size = Vector3.new(thickness, fenceHeight, size.Z + 2),
                Position = center + Vector3.new(-halfX, fenceHeight * 0.5, 0),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(83, 55, 34),
                CanCollide = true,
            },
        },
        {
            name = "EastFence",
            properties = {
                Size = Vector3.new(thickness, fenceHeight, size.Z + 2),
                Position = center + Vector3.new(halfX, fenceHeight * 0.5, 0),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(83, 55, 34),
                CanCollide = true,
            },
        },
    })
end

local function createHayCluster(parent, prefix, origin)
    ensureParts(parent, {
        {
            name = prefix .. "A",
            properties = {
                Size = Vector3.new(8, 5, 8),
                Position = origin + Vector3.new(0, 2.5, 0),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(206, 176, 87),
                CanCollide = true,
            },
        },
        {
            name = prefix .. "B",
            properties = {
                Size = Vector3.new(8, 5, 8),
                Position = origin + Vector3.new(8, 2.5, 4),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(206, 176, 87),
                CanCollide = true,
            },
        },
        {
            name = prefix .. "Top",
            properties = {
                Size = Vector3.new(8, 5, 8),
                Position = origin + Vector3.new(4, 7.5, 2),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(214, 187, 99),
                CanCollide = true,
            },
        },
    })
end

local function createBridge(parent)
    ensureParts(parent, {
        {
            name = "CreekBed",
            properties = {
                Size = Vector3.new(48, 2, 22),
                Position = Vector3.new(0, -1.5, 0),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(80, 88, 91),
                CanCollide = true,
            },
        },
        {
            name = "Water",
            properties = {
                Size = Vector3.new(44, 1, 18),
                Position = Vector3.new(0, -0.25, 0),
                Material = Enum.Material.Glass,
                Color = Color3.fromRGB(90, 155, 190),
                Transparency = 0.35,
                CanCollide = false,
            },
        },
        {
            name = "BridgeDeck",
            properties = {
                Size = Vector3.new(18, 1, 10),
                Position = Vector3.new(0, 2, 0),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(111, 78, 55),
                CanCollide = true,
            },
        },
        {
            name = "BridgeRailNorth",
            properties = {
                Size = Vector3.new(18, 2, 1),
                Position = Vector3.new(0, 3.5, -5.5),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(83, 55, 34),
                CanCollide = true,
            },
        },
        {
            name = "BridgeRailSouth",
            properties = {
                Size = Vector3.new(18, 2, 1),
                Position = Vector3.new(0, 3.5, 5.5),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(83, 55, 34),
                CanCollide = true,
            },
        },
    })
end

local function createTower(parent)
    ensureParts(parent, {
        {
            name = "TowerBase",
            properties = {
                Size = Vector3.new(20, 2, 20),
                Position = Vector3.new(-90, 1, -70),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(91, 67, 45),
                CanCollide = true,
            },
        },
        {
            name = "TowerTop",
            properties = {
                Size = Vector3.new(16, 2, 16),
                Position = Vector3.new(-90, 18, -70),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(91, 67, 45),
                CanCollide = true,
            },
        },
        {
            name = "TowerRamp",
            properties = {
                Size = Vector3.new(10, 2, 32),
                Position = Vector3.new(-78, 9, -70),
                Orientation = Vector3.new(0, 0, -28),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(107, 79, 56),
                CanCollide = true,
            },
        },
        {
            name = "TowerPillarA",
            properties = {
                Size = Vector3.new(2, 18, 2),
                Position = Vector3.new(-98, 9, -78),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(79, 58, 39),
                CanCollide = true,
            },
        },
        {
            name = "TowerPillarB",
            properties = {
                Size = Vector3.new(2, 18, 2),
                Position = Vector3.new(-82, 9, -78),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(79, 58, 39),
                CanCollide = true,
            },
        },
        {
            name = "TowerPillarC",
            properties = {
                Size = Vector3.new(2, 18, 2),
                Position = Vector3.new(-98, 9, -62),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(79, 58, 39),
                CanCollide = true,
            },
        },
        {
            name = "TowerPillarD",
            properties = {
                Size = Vector3.new(2, 18, 2),
                Position = Vector3.new(-82, 9, -62),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(79, 58, 39),
                CanCollide = true,
            },
        },
    })
end

local function createRabbitLanes(parent)
    ensureParts(parent, {
        {
            name = "NorthLane",
            properties = {
                Size = Vector3.new(90, 1, 14),
                Position = Vector3.new(55, 0.5, -82),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(132, 102, 77),
                CanCollide = true,
            },
        },
        {
            name = "SouthLane",
            properties = {
                Size = Vector3.new(90, 1, 14),
                Position = Vector3.new(55, 0.5, 82),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(132, 102, 77),
                CanCollide = true,
            },
        },
        {
            name = "EastLane",
            properties = {
                Size = Vector3.new(14, 1, 110),
                Position = Vector3.new(108, 0.5, 0),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(132, 102, 77),
                CanCollide = true,
            },
        },
        {
            name = "CenterCross",
            properties = {
                Size = Vector3.new(84, 1, 12),
                Position = Vector3.new(18, 0.5, 0),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(132, 102, 77),
                CanCollide = true,
            },
        },
    })
end

local function createParkourZone(parent)
    ensureParts(parent, {
        {
            name = "WindmillBase",
            properties = {
                Size = Vector3.new(14, 22, 14),
                Position = Vector3.new(-18, 11, 86),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(98, 71, 48),
                CanCollide = true,
            },
        },
        {
            name = "WindmillTop",
            properties = {
                Size = Vector3.new(18, 2, 18),
                Position = Vector3.new(-18, 23, 86),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(112, 82, 56),
                CanCollide = true,
            },
        },
        {
            name = "WindmillMidPlatform",
            properties = {
                Size = Vector3.new(10, 1, 10),
                Position = Vector3.new(-18, 14, 86),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(126, 93, 62),
                CanCollide = true,
            },
        },
        {
            name = "WindmillRamp",
            properties = {
                Size = Vector3.new(8, 2, 34),
                Position = Vector3.new(-34, 7, 86),
                Orientation = Vector3.new(0, 0, -24),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(124, 89, 59),
                CanCollide = true,
            },
        },
        {
            name = "SiloBody",
            properties = {
                Size = Vector3.new(16, 30, 16),
                Position = Vector3.new(82, 15, 84),
                Material = Enum.Material.Concrete,
                Color = Color3.fromRGB(129, 133, 138),
                Shape = Enum.PartType.Cylinder,
                Orientation = Vector3.new(0, 0, 90),
                CanCollide = true,
            },
        },
        {
            name = "SiloCap",
            properties = {
                Size = Vector3.new(18, 4, 18),
                Position = Vector3.new(82, 32, 84),
                Material = Enum.Material.Metal,
                Color = Color3.fromRGB(103, 110, 118),
                Shape = Enum.PartType.Ball,
                CanCollide = true,
            },
        },
        {
            name = "SiloCatwalk",
            properties = {
                Size = Vector3.new(14, 1, 14),
                Position = Vector3.new(82, 24, 84),
                Material = Enum.Material.Metal,
                Color = Color3.fromRGB(97, 99, 103),
                CanCollide = true,
            },
        },
        {
            name = "RockSpireBase",
            properties = {
                Size = Vector3.new(18, 16, 18),
                Position = Vector3.new(110, 8, -10),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(91, 95, 101),
                CanCollide = true,
            },
        },
        {
            name = "RockSpireTop",
            properties = {
                Size = Vector3.new(12, 2, 12),
                Position = Vector3.new(110, 18, -10),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(98, 104, 111),
                CanCollide = true,
            },
        },
        {
            name = "NorthCliffBase",
            properties = {
                Size = Vector3.new(32, 18, 20),
                Position = Vector3.new(18, 9, -106),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(89, 92, 98),
                CanCollide = true,
            },
        },
        {
            name = "NorthCliffTop",
            properties = {
                Size = Vector3.new(28, 2, 18),
                Position = Vector3.new(18, 19, -106),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(100, 104, 109),
                CanCollide = true,
            },
        },
        {
            name = "NorthCliffRamp",
            properties = {
                Size = Vector3.new(12, 2, 34),
                Position = Vector3.new(40, 9, -106),
                Orientation = Vector3.new(0, 0, -29),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(123, 91, 61),
                CanCollide = true,
            },
        },
    })

    local stairDefinitions = {}
    for index = 1, 7 do
        table.insert(stairDefinitions, {
            name = string.format("SiloStep%d", index),
            properties = {
                Size = Vector3.new(5, 1, 5),
                Position = Vector3.new(56 + index * 4, 2 + index * 3.2, 84 + (index % 2 == 0 and 7 or -7)),
                Material = Enum.Material.Metal,
                Color = Color3.fromRGB(122, 123, 128),
                CanCollide = true,
            },
        })
    end

    for index = 1, 8 do
        table.insert(stairDefinitions, {
            name = string.format("SkyStep%d", index),
            properties = {
                Size = Vector3.new(7, 1, 7),
                Position = Vector3.new(-4 + index * 9, 14 + index * 2.4, 58 - index * 7),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(129, 94, 61),
                CanCollide = true,
            },
        })
    end

    for index = 1, 6 do
        table.insert(stairDefinitions, {
            name = string.format("CliffJump%d", index),
            properties = {
                Size = Vector3.new(6, 1, 6),
                Position = Vector3.new(-46 + index * 7, 8 + index * 2.5, -86 - index * 5),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(120, 87, 58),
                CanCollide = true,
            },
        })
    end

    ensureParts(parent, stairDefinitions)
end

function FarmArenaBuilder.Build()
    local arena = ensureFolder(workspace, "FarmArena")

    local surfaces = ensureFolder(arena, "Surfaces")
    local structures = ensureFolder(arena, "Structures")
    local cover = ensureFolder(arena, "Cover")
    local paths = ensureFolder(arena, "Paths")
    local teleportPoints = ensureFolder(arena, "TeleportPoints")
    local portalAnchors = ensureFolder(arena, "PortalAnchors")
    local waitingSpawns = ensureFolder(arena, "WaitingSpawns")
    local markers = ensureFolder(arena, "Markers")

    ensureParts(surfaces, {
        {
            name = "WaitingPad",
            properties = {
                Size = Vector3.new(36, 2, 36),
                Position = Vector3.new(0, 1, 0),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(113, 82, 58),
                CanCollide = true,
            },
        },
        {
            name = "Ground",
            properties = {
                Size = Vector3.new(320, 4, 320),
                Position = Vector3.new(0, -2, 0),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(107, 153, 68),
                CanCollide = true,
            },
        },
        {
            name = "CenterYard",
            properties = {
                Size = Vector3.new(90, 1, 90),
                Position = Vector3.new(0, 0.5, 0),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(123, 95, 70),
                CanCollide = true,
            },
        },
        {
            name = "RabbitField",
            properties = {
                Size = Vector3.new(120, 1, 96),
                Position = Vector3.new(78, 0.5, 0),
                Material = Enum.Material.Ground,
                Color = Color3.fromRGB(120, 164, 77),
                CanCollide = true,
            },
        },
    })

    ensurePart(markers, "HunterPen", {
        Size = Vector3.new(28, 2, 28),
        Position = Vector3.new(-70, 1, 0),
        Material = Enum.Material.WoodPlanks,
        Color = Color3.fromRGB(102, 72, 47),
        CanCollide = true,
        Transparency = 0,
    })

    ensurePart(markers, "WaitingSpawn", {
        Size = Vector3.new(8, 1, 8),
        Position = Vector3.new(0, 3, 0),
        Material = Enum.Material.SmoothPlastic,
        Color = Color3.fromRGB(255, 255, 255),
        CanCollide = false,
        Transparency = 1,
    })

    local waitingSpawnLocations = {
        Vector3.new(-24, 1, -24),
        Vector3.new(-24, 1, 24),
        Vector3.new(0, 1, -30),
        Vector3.new(0, 1, 30),
        Vector3.new(24, 1, -24),
        Vector3.new(24, 1, 24),
    }

    for index, position in ipairs(waitingSpawnLocations) do
        ensurePart(waitingSpawns, string.format("Waiting%d", index), {
            Size = Vector3.new(6, 1, 6),
            Position = position,
            Material = Enum.Material.SmoothPlastic,
            Color = Color3.fromRGB(255, 255, 255),
            CanCollide = false,
            Transparency = 1,
        })
    end

    ensurePart(markers, "RabbitSpawn", {
        Size = Vector3.new(8, 1, 8),
        Position = Vector3.new(98, 1, 0),
        Material = Enum.Material.SmoothPlastic,
        Color = Color3.fromRGB(255, 255, 255),
        CanCollide = false,
        Transparency = 1,
    })

    local penFences = ensureFolder(structures, "HunterPenFence")
    createFenceRing(penFences, Vector3.new(-70, 0, 0), Vector3.new(28, 0, 28))

    ensureParts(structures, {
        {
            name = "BarnBody",
            properties = {
                Size = Vector3.new(28, 18, 22),
                Position = Vector3.new(10, 9, -48),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(138, 64, 54),
                CanCollide = true,
            },
        },
        {
            name = "BarnRoof",
            properties = {
                Size = Vector3.new(32, 4, 24),
                Position = Vector3.new(10, 19, -48),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(74, 44, 39),
                CanCollide = true,
            },
        },
        {
            name = "BarnLoft",
            properties = {
                Size = Vector3.new(18, 1, 10),
                Position = Vector3.new(10, 12, -36),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(105, 73, 46),
                CanCollide = true,
            },
        },
        {
            name = "BarnRamp",
            properties = {
                Size = Vector3.new(10, 2, 26),
                Position = Vector3.new(28, 6, -36),
                Orientation = Vector3.new(0, 0, -24),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(123, 90, 59),
                CanCollide = true,
            },
        },
        {
            name = "RockMound",
            properties = {
                Size = Vector3.new(36, 12, 26),
                Position = Vector3.new(52, 6, 50),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(88, 92, 98),
                Shape = Enum.PartType.Ball,
                CanCollide = true,
            },
        },
        {
            name = "RockTop",
            properties = {
                Size = Vector3.new(20, 2, 14),
                Position = Vector3.new(52, 14, 50),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(93, 98, 104),
                CanCollide = true,
            },
        },
        {
            name = "RockRamp",
            properties = {
                Size = Vector3.new(10, 2, 30),
                Position = Vector3.new(34, 7, 50),
                Orientation = Vector3.new(0, 0, -24),
                Material = Enum.Material.Slate,
                Color = Color3.fromRGB(102, 107, 113),
                CanCollide = true,
            },
        },
    })

    createBridge(structures)
    createTower(structures)
    createParkourZone(structures)
    createRabbitLanes(paths)

    createHayCluster(cover, "HayNorth", Vector3.new(-18, 0, -66))
    createHayCluster(cover, "HaySouth", Vector3.new(20, 0, 66))
    createHayCluster(cover, "HayEast", Vector3.new(78, 0, 24))

    ensureParts(cover, {
        {
            name = "CrateStackA",
            properties = {
                Size = Vector3.new(8, 8, 8),
                Position = Vector3.new(-26, 4, 42),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(120, 86, 59),
                CanCollide = true,
            },
        },
        {
            name = "CrateStackB",
            properties = {
                Size = Vector3.new(8, 8, 8),
                Position = Vector3.new(-14, 4, 42),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(120, 86, 59),
                CanCollide = true,
            },
        },
        {
            name = "CrateTop",
            properties = {
                Size = Vector3.new(8, 8, 8),
                Position = Vector3.new(-20, 12, 42),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(130, 94, 66),
                CanCollide = true,
            },
        },
        {
            name = "TreeTrunk",
            properties = {
                Size = Vector3.new(8, 24, 8),
                Position = Vector3.new(88, 12, -58),
                Material = Enum.Material.Wood,
                Color = Color3.fromRGB(98, 70, 48),
                Shape = Enum.PartType.Cylinder,
                Orientation = Vector3.new(0, 0, 90),
                CanCollide = true,
            },
        },
        {
            name = "TreeCanopy",
            properties = {
                Size = Vector3.new(26, 20, 26),
                Position = Vector3.new(88, 28, -58),
                Material = Enum.Material.Grass,
                Color = Color3.fromRGB(83, 141, 70),
                Shape = Enum.PartType.Ball,
                CanCollide = true,
            },
        },
        {
            name = "TreePlatform",
            properties = {
                Size = Vector3.new(18, 2, 18),
                Position = Vector3.new(88, 16, -58),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(106, 75, 50),
                CanCollide = true,
            },
        },
        {
            name = "TreeRamp",
            properties = {
                Size = Vector3.new(8, 2, 30),
                Position = Vector3.new(72, 8, -58),
                Orientation = Vector3.new(0, 0, -23),
                Material = Enum.Material.WoodPlanks,
                Color = Color3.fromRGB(122, 89, 60),
                CanCollide = true,
            },
        },
    })

    local teleportLocations = {
        Vector3.new(-110, 1, -90),
        Vector3.new(-110, 1, 90),
        Vector3.new(0, 1, 112),
        Vector3.new(112, 1, -92),
        Vector3.new(112, 1, 92),
        Vector3.new(95, 17, -58),
        Vector3.new(82, 26, 84),
        Vector3.new(-18, 25, 86),
        Vector3.new(18, 21, -106),
        Vector3.new(110, 20, -10),
        Vector3.new(42, 26, 28),
        Vector3.new(-72, 18, 62),
    }

    for index, position in ipairs(teleportLocations) do
        ensurePart(teleportPoints, string.format("Point%d", index), {
            Size = Vector3.new(5, 1, 5),
            Position = position,
            Material = Enum.Material.SmoothPlastic,
            Color = Color3.fromRGB(255, 255, 255),
            CanCollide = false,
            Transparency = 1,
        })
    end

    local anchorLocations = {
        Vector3.new(-46, 1, -22),
        Vector3.new(72, 1, 34),
        Vector3.new(88, 17, -58),
        Vector3.new(84, 25, 84),
        Vector3.new(-18, 24, 86),
        Vector3.new(18, 20, -106),
        Vector3.new(110, 19, -10),
        Vector3.new(-94, 18, -70),
    }

    for index, position in ipairs(anchorLocations) do
        ensurePart(portalAnchors, string.format("Anchor%d", index), {
            Size = Vector3.new(2, 8, 2),
            Position = position,
            Material = Enum.Material.SmoothPlastic,
            Color = Color3.fromRGB(255, 255, 255),
            CanCollide = false,
            Transparency = 1,
        })
    end

    return arena
end

return FarmArenaBuilder
