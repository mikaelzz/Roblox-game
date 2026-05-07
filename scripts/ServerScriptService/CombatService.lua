local CombatService = {}

-- No health regen: troop health only decreases.
-- Tick: find nearest enemy in range, apply cooldown-based damage.
-- Destroy troop when health <= 0.

return CombatService
