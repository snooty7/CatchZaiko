local TerrainTweaks = {}
local started = false

function TerrainTweaks.Start()
    if started then
        return
    end

    started = true

    local terrain = workspace.Terrain
    pcall(function()
        terrain:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(95, 132, 62))
    end)
end

return TerrainTweaks
