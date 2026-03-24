local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local tool = script.Parent
local busy = false

tool.Activated:Connect(function()
    if busy then
        return
    end

    local camera = workspace.CurrentCamera
    if not camera then
        return
    end

    busy = true
    local direction = camera.CFrame.LookVector
    RemoteEvents.ThrowCarrot:FireServer(direction)
    task.delay(0.2, function()
        busy = false
    end)
end)
