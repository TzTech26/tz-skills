# Architecture, performance, testing

## Authority

The server owns the truth: currency, inventory, damage, progress, saves, purchases, placement. The client owns
input, camera, UI and cosmetic effects, and asks the server to act through remotes. Anything replicated to the
client (ReplicatedStorage, ReplicatedFirst, Workspace, StarterPlayer, StarterGui) can be read and decompiled,
including disabled scripts and server branches inside shared modules.

## Folder layout

| Place | Holds |
|---|---|
| `ServerScriptService` | Server entry Script and server-only modules (data, economy, combat rules) |
| `ServerStorage` | Server-only assets and configs (templates, drop tables, prices) |
| `ReplicatedStorage` | `Remotes` folder, shared non-secret modules (types, constants, pure utilities), `Inputs` (Input Action System contexts) |
| `ReplicatedFirst` | Loading screen only |
| `StarterPlayer.StarterPlayerScripts` | Client entry LocalScript and client modules |
| `StarterGui` | ScreenGuis (HUD, menus) |
| `Workspace` | The world; one Folder or Model per zone, never loose parts |

## Start-up

- Order on a client: ReplicatedFirst scripts, then `game.Loaded`, then PlayerScripts and client-RunContext
  scripts, then the character spawns, then character scripts. Only ReplicatedFirst content is safe without
  `WaitForChild`.
- A `Script` with `RunContext` Legacy runs only in server containers; set `RunContext` to Server or Client to
  run it from ReplicatedStorage. LocalScripts cannot use RunContext.
- **One entry per side.** One server Script and one client LocalScript each require every system module, call
  all `init` (no cross-module calls yet), then all `start`. This gives a fixed order and one place to see it.
- **One player lifecycle owner.** Connect `PlayerAdded`/`PlayerRemoving` once; call each system's join hook in
  order and leave hooks in reverse. Loop over `Players:GetPlayers()` after connecting, for players who joined
  first.
- Knit is archived; do not start new games on it. A plain init/start loader is enough.

## Rojo and tooling (optional)

Studio-only is fine for small games; keep the same layout. With Rojo (7.7.x, active), let Rojo own code only and
keep maps, models and UI in Studio. Pin tool versions with Rokit (Aftman is archived). One dev place per
developer; production, staging and test as separate games so data and secrets do not mix. With Rojo, edits made
in Studio by MCP `multi_edit` are overwritten by the next sync, so edit the files.

## Performance

Measure before optimizing; Studio solo play misleads (server and client in one process, about 15 FPS when
unfocused). Use the MicroProfiler (Ctrl+F6) with `debug.profilebegin/profileend` labels, and confirm on a phone.

- Anchor static parts. Turn off CanTouch and CanCollide where not needed.
- No `FindFirstChild`, `GetDescendants` or `new` instances in per-frame code; cache references.
- Cap per-frame work by time (`os.clock()` budget of a few ms), not by item count.
- Pool objects created often (projectiles, effects, UI rows): pooled reuse was about 5x cheaper than new.
- Create many instances in a detached Folder and parent once; destroy huge maps in slices.
- Many similar props: keep their state as data driven by one server system and one client system (and
  `workspace:BulkMoveTo` for movement), not a script per prop.
- Network cost is bytes times recipients; `FireAllClients` multiplies. Send IDs, not instances or big tables.
- Parallel Luau only for measured, isolated CPU work.
- Streaming and part budgets: `building.md`.

## Testing

- **Unit tests:** Jest Roblox (`roblox/jest` on Wally, maintained by Roblox) runs inside Studio or Open Cloud
  Luau Execution. TestEZ is archived; keep it only where a project already has it. Pure modules can also run
  under Lune.
- **Static checks:** `luau-lsp analyze` (types; it prints `TypeError:`), Selene with `std = "roblox"` (lint),
  `stylua --check` (format). Run them in CI; gate on parsed results, not only the exit code.
- **In Studio via MCP:** add a temporary test Script that prints `TEST START`, `PASS name` or `FAIL name: why`,
  playtest, poll `get_console_output` for the markers, stop, delete the script.
- **Multiplayer and replication:** Test > Server & Clients with two or more clients, by hand.
- **Devices:** Device Simulator and Controller Emulator (`ui.md`).
- Open Cloud Luau Execution and Studio with API access touch live DataStores; use a test game.
