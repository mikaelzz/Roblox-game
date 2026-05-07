local State = {}

State.Player = {
    Money = 0,
    Resources = 0,
    Population = 0,
    MaxPopulation = 0,
}

function State.apply(snapshot)
    if typeof(snapshot) ~= "table" then return end
    for k, v in pairs(snapshot) do
        State.Player[k] = v
    end
end

return State
