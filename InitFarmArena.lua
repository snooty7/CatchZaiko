local FarmArenaBuilder = require(script.Parent.FarmArenaBuilder)

local InitFarmArena = {}
local started = false

function InitFarmArena.Start()
    if started then
        return
    end

    started = true
    FarmArenaBuilder.Build()
end

return InitFarmArena
