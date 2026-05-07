local Workspace = game:GetService("Workspace")

local PlotService = {}
local ownership = {}

function PlotService.assignPlot(player)
    local plots = Workspace:WaitForChild("Plots")
    for _, plot in ipairs(plots:GetChildren()) do
        if not plot:GetAttribute("OwnerUserId") or plot:GetAttribute("OwnerUserId") == 0 then
            plot:SetAttribute("OwnerUserId", player.UserId)
            ownership[player.UserId] = plot
            return plot
        end
    end
end

function PlotService.getPlot(player)
    return ownership[player.UserId]
end

function PlotService.releasePlot(player)
    local plot = ownership[player.UserId]
    if plot then plot:SetAttribute("OwnerUserId", 0) end
    ownership[player.UserId] = nil
end

return PlotService
