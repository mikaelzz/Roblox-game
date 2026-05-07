local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Modules.Config)
local Validation = require(script.Parent.SecurityValidation)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local moveRE = remotes:WaitForChild("RequestMoveTroops")

local TroopService = {}
local playerTroops = {}
local rateState = {}

function TroopService.initPlayer(player)
    playerTroops[player.UserId] = {}
    rateState[player.UserId] = { t = 0, count = 0 }
end

local function rateLimit(userId)
    local now = os.clock()
    local s = rateState[userId]
    if now - s.t >= 1 then s.t = now; s.count = 0 end
    s.count += 1
    return s.count <= Config.CommandRatePerSecond
end

function TroopService.start()
    Workspace:FindFirstChild("Troops") or Instance.new("Folder", Workspace).Name = "Troops"

    moveRE.OnServerEvent:Connect(function(player, payload)
        if typeof(payload) ~= "table" then return end
        if not rateLimit(player.UserId) then return end

        local troopIds = payload.TroopIds
        local ok, target = Validation.validateMoveTarget(payload.Target)
        if not ok then return end

        for _, troop in ipairs(playerTroops[player.UserId]) do
            if troop and troop.Parent and table.find(troopIds, troop:GetAttribute("TroopId")) then
                if (troop.Position - target).Magnitude <= Config.MaxMoveCommandDistance then
                    troop:SetAttribute("MoveTargetX", target.X)
                    troop:SetAttribute("MoveTargetY", target.Y)
                    troop:SetAttribute("MoveTargetZ", target.Z)
                end
            end
        end
    end)
end

return TroopService
