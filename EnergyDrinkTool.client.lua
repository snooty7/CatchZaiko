local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local tool = script.Parent
local busy = false

tool.Activated:Connect(function()
    if busy then
        return
    end

    busy = true
    RemoteEvents.UseEnergyDrink:FireServer()
    task.delay(0.3, function()
        busy = false
    end)
end)
