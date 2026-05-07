# Roblox RTS / Tycoon Hybrid Implementation Guide

This repo contains a secure-by-default architecture for:
- Plot ownership + 2-stud grid building placement
- Build costs + build timers
- Resource production and marketplace selling with fluctuating prices
- Troop spawners with per-player troop caps
- Troop combat (no health regen)
- Click-to-move commands with robust server validation
- Base capture only when enemies are cleared

## Where to put things in Roblox Studio

### ReplicatedStorage
- `Remotes` (Folder)
  - `RequestPlaceBuilding` (RemoteFunction)
  - `RequestMoveTroops` (RemoteEvent)
  - `UIState` (RemoteEvent)
- `Modules` (Folder)
  - `Config` (ModuleScript)
  - `Grid` (ModuleScript)
  - `State` (ModuleScript, client-readable state cache)

### ServerScriptService
- `GameBootstrap` (Script)
- `PlotService` (ModuleScript)
- `EconomyService` (ModuleScript)
- `BuildingService` (ModuleScript)
- `TroopService` (ModuleScript)
- `CombatService` (ModuleScript)
- `CaptureService` (ModuleScript)
- `SecurityValidation` (ModuleScript)

### StarterPlayer > StarterPlayerScripts
- `ClientController` (LocalScript)

### Workspace
- `Plots` (Folder) with Parts named `Plot_1`, `Plot_2`, etc
- `Bases` (Folder) with base parts/models with `OwnerUserId` NumberAttribute default 0
- `MapBounds` (Part) optional for hard bounds check

---

## Security model (important)

Client can only *request* actions; server decides if legal.

For **placing buildings** server validates:
1. Player owns the plot.
2. Position is on that plot and snapped to 2-stud grid.
3. Building type is whitelisted.
4. Player can pay cost.
5. No collision overlap with existing buildings.

For **moving troops** server validates:
1. Troop IDs belong to requesting player.
2. Target point is in map bounds and on walkable surface.
3. Command rate limit per player.
4. Maximum move distance from troop current position.

This prevents exploiters from spoofing arbitrary CFrame/positions.

---

## Why RequestPlaceBuilding should be a RemoteFunction

Use `RemoteFunction` so placement returns immediate results:
- `(true, "Placed")`
- `(false, "InsufficientFunds")`
- `(false, "OutOfPlot")`

This makes UI feedback easy and avoids extra acknowledgment events.

---

## State module pattern

Add `ReplicatedStorage.Modules.State` to keep a **client cache** (money/resources/population).
- Server pushes sanitized snapshots via `UIState` event.
- UI reads instantly from `State` for responsiveness.
- Server still does final validation for all spend/move logic.

---

## Spatial partitioning for scalable combat

When troop counts rise, avoid O(n^2) enemy checks.
- Option A: `Workspace:GetPartBoundsInRadius()` around each troop for local candidate enemies.
- Option B: Spatial hash grid (bucket troops by cell, check neighboring cells only).

Both reduce per-tick work and keep server frame-time stable in large battles.

---

## Gameplay flow

1. Player joins → assigned a free plot.
2. UI shows money/resources/prices.
3. Player places buildings on grid (deduct money, ghost build → complete after build time).
4. Resource makers increment inventory each cycle.
5. Player sells at marketplace at current dynamic market price.
6. Spawners create troops every X seconds (up to cap).
7. Player selects troops and sends right-click move requests.
8. Troops auto-engage enemies in range.
9. Base capture ticks only if no enemy troops present in base radius.

---

## Notes

- Add DataStore persistence after your core loop stabilizes.
- Use CollectionService tags (`Building`, `Troop`, `Base`) for efficient queries.
