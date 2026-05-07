local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Modules.Config)
local Validation = require(script.Parent.SecurityValidation)
local PlotService = require(script.Parent.PlotService)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local placeRF = remotes:WaitForChild("RequestPlaceBuilding")
local uiStateRE = remotes:WaitForChild("UIState")

local BuildingService = {}
local state = {}

local function pushState(player)
    local s = state[player.UserId]
    if not s then return end
    uiStateRE:FireClient(player, {
        Money = s.Money,
        Resources = s.Resources,
        Population = s.Population or 0,
        MaxPopulation = Config.MaxPopulation,
    })
end

function BuildingService.initPlayer(player)
    state[player.UserId] = { Money = Config.StartMoney, Resources = 0, Buildings = {}, Population = 0 }
    pushState(player)
end

function BuildingService.getState(player)
    return state[player.UserId]
end

function BuildingService.start()
    Workspace:FindFirstChild("Buildings") or Instance.new("Folder", Workspace).Name = "Buildings"

    placeRF.OnServerInvoke = function(player, payload)
        if typeof(payload) ~= "table" then return false, "BadPayload" end
        local bType, requested = payload.Type, payload.Position
        local plot = PlotService.getPlot(player)

        local ok, result = Validation.validatePlacement(player, plot, requested, bType)
        if not ok then return false, result end

        local def = Config.Buildings[bType]
        local s = state[player.UserId]
        if not s then return false, "NoState" end
        if s.Money < def.Cost then return false, "InsufficientFunds" end

        s.Money -= def.Cost

        local model = Instance.new("Part")
        model.Name = bType
        model.Size = Vector3.new(def.Footprint.X, 2, def.Footprint.Y)
        model.CFrame = CFrame.new(result + Vector3.new(0,1,0))
        model.Anchored = true
        model.Parent = Workspace.Buildings
        model:SetAttribute("OwnerUserId", player.UserId)
        model:SetAttribute("Built", false)

        task.delay(def.BuildTime, function()
            if model and model.Parent then model:SetAttribute("Built", true) end
        end)

        table.insert(s.Buildings, model)
        pushState(player)

        return true, "Placed", result
    end
end

return BuildingService
