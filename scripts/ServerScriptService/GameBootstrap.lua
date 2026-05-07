local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

if not remotes:FindFirstChild("RequestPlaceBuilding") then
    local rf = Instance.new("RemoteFunction")
    rf.Name = "RequestPlaceBuilding"
    rf.Parent = remotes
end

for _, name in ipairs({"RequestMoveTroops", "UIState"}) do
    if not remotes:FindFirstChild(name) then
        local re = Instance.new("RemoteEvent")
        re.Name = name
        re.Parent = remotes
    end
end

local PlotService = require(script.Parent.PlotService)
local BuildingService = require(script.Parent.BuildingService)
local TroopService = require(script.Parent.TroopService)

Players.PlayerAdded:Connect(function(player)
    PlotService.assignPlot(player)
    BuildingService.initPlayer(player)
    TroopService.initPlayer(player)
end)

Players.PlayerRemoving:Connect(function(player)
    PlotService.releasePlot(player)
end)

BuildingService.start()
TroopService.start()
