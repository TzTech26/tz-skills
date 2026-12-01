# Luau

Sources: luau.org/types, create.roblox.com (RobloxGlobals, Instance), plus field notes from roblox-brain.

## Types

- Luau's default mode is nonstrict, which quietly falls back to `any`. Start every new module with `--!strict`.
- Annotate public functions and module tables; `export type` the shapes other modules use and reach them as
  `Module.TypeName` after `require`.
- Optional is `T?`, generics are `<T>`, casts are `::` (checked: one side must fit the other). A cast on a
  call that returns several values keeps only the first.
- Narrowing `t.field` is fragile; copy it to a local first, then check.
- Roblox is moving between type solvers (`Workspace.UseNewLuauTypeSolver`). A new error in unchanged code can
  come from the switch. Do not use new-solver-only syntax (`keyof`, type functions, `read`/`write` properties)
  in a project still on the old one.
- Use `typeof(x)` (Roblox types such as `Instance`, `Vector3`) rather than `type(x)` for engine values.

## Modules

Layout of a module: services, required modules, constants (frozen), the module table, private state, typed
public functions, then `init`/`start` if it is a system.

```lua
--!strict
local Players = game:GetService("Players")

local Config = table.freeze({ MaxCoins = 1_000_000 })

local Wallet = {}
export type Balance = { coins: number }

local balances: { [Player]: Balance } = {}

function Wallet.get(player: Player): Balance?
	return balances[player]
end

function Wallet.init() end
function Wallet.start()
	Players.PlayerRemoving:Connect(function(p) balances[p] = nil end)
end

return Wallet
```

- Naming: PascalCase for modules, types and classes; camelCase for locals and functions; UPPER_SNAKE for
  constants.
- No top-level yields in a module: every first `require` would wait. No cyclic requires: pass a dependency in
  `init`, or move shared code to a third module.
- `table.freeze` and `table.clone` are shallow. Freezing a frozen table errors; check `table.isfrozen`.

## Scheduling

- Use `task.wait`, `task.spawn`, `task.defer`, `task.delay`. The globals `wait`, `spawn`, `delay` are
  deprecated (they also throttle and have a minimum of about 29 ms).
- `task.wait()` returns the real elapsed time; use it, not the time you asked for.
- `task.spawn` runs now; `task.defer` runs at the end of the current cycle (better for starting batch work).
- `coroutine.resume` swallows errors (returns false and the message). Prefer `task.spawn`, or check the result.
- Time: `os.clock()` for durations, `os.time()` or `DateTime` for wall time, `workspace:GetServerTimeNow()` for
  synced time (not secure for rewards). `tick()` is discouraged (time zone and drift issues).
- Long boot loops must yield; about 10 seconds without yielding raises "Script timeout".

## Cleanup

- Every connection has an owner that disconnects it. Per player: create a cleanup object (Trove from
  Sleitnick/RbxUtil or Janitor, both MIT, or a small table of connections) and clean it on `PlayerRemoving`.
  Per character: clean on `CharacterRemoving` or the character's `Destroying`.
- `Destroy()` disconnects only that instance's own events. A `CharacterAdded` handler that connects to a
  long-lived signal (RunService, Players, a RemoteEvent) adds a duplicate handler on every respawn.
- Use `:Once()` for one-shot events.
- Old characters and Player objects are only destroyed when `Workspace.PlayerCharacterDestroyBehavior` is
  enabled (a Studio setting); enable it.

## Pitfalls

- Arrays are 1-based; `#t` is unreliable when the array has nil holes.
- Build strings in loops with `table.concat` or interpolation (`` `{a} {b}` ``), not repeated `..`.
- `print` with a boolean or Vector3 inside `..` errors; use `tostring` or interpolation.
- `Vector3` table keys compare by value; `Vector2` keys compare by identity (field case). Key 2D grids with
  `Vector3.new(x, 0, z)` or a string.
- Remote tables lose metatables, functions and mixed keys (see `security.md`).
- Caching `local floor = math.floor` gains nothing (globals are resolved at load); `getfenv`, `setfenv` and
  `loadstring` turn that optimization off. `--!native` helps only server scripts and some clients.
- `pcall` every call that can fail for reasons outside your code: DataStores, MarketplaceService, HTTP,
  `PolicyService`, `TeleportService`, asset loading.

## Review checklist

- [ ] `--!strict` and typed public API in every module
- [ ] no deprecated globals or APIs (`deprecated.md`)
- [ ] every connection has an owner and is disconnected
- [ ] no top-level yields, no cycles
- [ ] external calls wrapped in `pcall` with a real failure path
- [ ] constants frozen; no magic numbers in logic
