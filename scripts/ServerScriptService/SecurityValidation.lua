local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Modules.Config)
local Grid = require(ReplicatedStorage.Modules.Grid)

local Validation = {}

function Validation.isPointInPartXZ(part, p)
    local localP = part.CFrame:PointToObjectSpace(p)
    local half = part.Size * 0.5
    return math.abs(localP.X) <= half.X and math.abs(localP.Z) <= half.Z
end

function Validation.validatePlacement(player, plotPart, rawPosition, buildingType)
    local def = Config.Buildings[buildingType]
    if not def then return false, "InvalidBuilding" end
    if not plotPart then return false, "NoPlot" end

    local snapped = Grid.snap(rawPosition, Config.GridSize)
    if not Validation.isPointInPartXZ(plotPart, snapped) then
        return false, "OutOfPlot"
    end

    local overlapParams = OverlapParams.new()
    overlapParams.FilterType = Enum.RaycastFilterType.Include
    overlapParams.FilterDescendantsInstances = {Workspace.Buildings}

    local hits = Workspace:GetPartBoundsInBox(CFrame.new(snapped), Vector3.new(def.Footprint.X, 8, def.Footprint.Y), overlapParams)
    if #hits > 0 then
        return false, "Blocked"
    end

    return true, snapped
end

function Validation.validateMoveTarget(target)
    if typeof(target) ~= "Vector3" then return false, "InvalidType" end

    local mapBounds = Workspace:FindFirstChild("MapBounds")
    if mapBounds and not Validation.isPointInPartXZ(mapBounds, target) then
        return false, "OutOfBounds"
    end

    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    local ray = Workspace:Raycast(target + Vector3.new(0,100,0), Vector3.new(0,-300,0), rayParams)
    if not ray then return false, "NoGround" end

    return true, ray.Position
end

return Validation
