local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = require(ReplicatedStorage.Modules.State)

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local placeRF = remotes:WaitForChild("RequestPlaceBuilding")
local moveRE = remotes:WaitForChild("RequestMoveTroops")
local uiStateRE = remotes:WaitForChild("UIState")

uiStateRE.OnClientEvent:Connect(function(snapshot)
    State.apply(snapshot)
end)

-- Example placement trigger (bind to your UI buttons)
local selectedBuildingType = "ResourceMaker"

mouse.Button1Down:Connect(function()
    if not mouse.Hit then return end

    local ok, reason = placeRF:InvokeServer({
        Type = selectedBuildingType,
        Position = mouse.Hit.Position,
    })

    if not ok then
        warn("Place failed:", reason)
    end
end)

-- Example troop move trigger (replace with your selection system)
mouse.Button2Down:Connect(function()
    if not mouse.Hit then return end
    moveRE:FireServer({
        TroopIds = {}, -- Fill from your selected troop IDs
        Target = mouse.Hit.Position,
    })
end)
