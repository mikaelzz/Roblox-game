local Grid = {}

function Grid.snap(v3, grid)
    local function s(n) return math.floor((n / grid) + 0.5) * grid end
    return Vector3.new(s(v3.X), v3.Y, s(v3.Z))
end

return Grid
