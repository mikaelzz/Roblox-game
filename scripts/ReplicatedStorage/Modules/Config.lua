local Config = {}

Config.GridSize = 2
Config.StartMoney = 1000
Config.CommandRatePerSecond = 8
Config.MaxMoveCommandDistance = 250

Config.Buildings = {
    ResourceMaker = { Cost = 150, BuildTime = 6, Footprint = Vector2.new(4,4), ResourcePerTick = 10, TickSeconds = 3 },
    TroopSpawner = { Cost = 300, BuildTime = 8, Footprint = Vector2.new(4,4), SpawnSeconds = 2 },
    Marketplace = { Cost = 250, BuildTime = 7, Footprint = Vector2.new(6,6) }
}

Config.Troops = {
    Infantry = { MaxHealth = 100, Damage = 10, Range = 12, AttackCooldown = 1, Speed = 16, CostPopulation = 1 },
    Tank = { MaxHealth = 350, Damage = 35, Range = 20, AttackCooldown = 1.6, Speed = 10, CostPopulation = 3 },
}

Config.MaxPopulation = 40
Config.CaptureRadius = 20
Config.CaptureSeconds = 12

return Config
