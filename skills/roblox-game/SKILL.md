---
name: roblox-game
description: "Make Roblox games: Luau (strict types, modules, cleanup), client/server architecture, security (remote validation, rate limits, economy), DataStores (UpdateAsync, session locking, ProcessReceipt), performance, GUI for PC, mobile and console, game design (core loop, onboarding, economy), monetization rules, testing, and all Roblox building (parts, collision flags, models and pivots, welds, unions vs meshes, materials, terrain, lighting, streaming, part budgets, tycoon and grid placement) with a Luau overlap and z-fighting checker. Drives Roblox Studio through the built-in Studio MCP server and can connect it to Claude Code. Use for any Roblox, Roblox Studio or Luau task: writing scripts, building maps or props, fixing exploits or data loss, designing UI or systems, reviewing a game."
---

# Roblox game making

This file is a router. Read only the reference a task needs, when it needs it. Every API name in the references
was checked against create.roblox.com on 2026-12-01; `references/deprecated.md` lists what not to use.

| Read | When |
|---|---|
| `references/studio-mcp.md` | Before the first Studio tool call, or when Studio tools are missing |
| `references/building.md` | Any geometry: parts, models, maps, lighting, terrain, placement systems |
| `references/luau.md` | Writing or reviewing any Luau |
| `references/architecture.md` | Where code lives, start-up order, performance, testing and tooling |
| `references/security.md` | Remotes, anything the client can trigger, economy, anti-exploit |
| `references/data.md` | DataStores, player data, purchases, passes, paid random items |
| `references/ui.md` | Any GUI, input or device support; UI frameworks and tools |
| `references/devices.md` | Testing UI on phone, tablet, console; per-device layouts; gamepad and console controls |
| `references/game-design.md` | Core loop, onboarding, progression, economy design, playtests, design tools |
| `references/deprecated.md` | Before using an API you are not sure about |
| `scripts/BuildKit.luau` | Paste at the top of every building `execute_luau` call |
| `scripts/OverlapCheck.luau` | Run after every build phase; must report zero overlaps and zero coplanar |
| `scripts/BuildStats.luau` | Run with the screenshots each pass; flags plain surfaces, flat palettes, unlit neon |
| `scripts/DeviceSweep.luau` | After any UI change: measures the UI on phone, tablet, console, desktop in the Device Simulator |

For how screens look, the `ui-design` skill (same plugin) has the game-UI style rules and a GUI scanner; for
game icons, thumbnails, badges and the game description, its `references/icons.md`.
For geometry, the engine-neutral `3d-building` skill (same plugin) has the full placement, looks and verify
rules; `references/building.md` repeats the core of them so this skill also works alone. For a whole game from
plan to playtest, use the `roblox-build-loop` skill, which runs on top of this one.

## Step 0: is Studio connected?

Look for the Studio MCP tools (`list_roblox_studios`, `execute_luau`, `screen_capture`; often prefixed
`mcp__Roblox_Studio__`). If they are missing and the task needs Studio, do not guess or write files instead:

1. Check whether the launcher exists: Windows `%LOCALAPPDATA%\Roblox\mcp.bat`, macOS
   `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP`. If not, Studio needs updating.
2. Check `~/.claude.json` for an `mcpServers.Roblox_Studio` entry.
3. Ask the user before changing their config. On yes, follow `references/studio-mcp.md` (add the server,
   back up first), then tell them to turn on **Assistant > ... > Manage MCP Servers > Enable Studio as MCP
   server** in Studio and to **fully quit and reopen Claude** (or start a new session). Stop there; the tools
   only load in the next session.

When connected: call `list_roblox_studios`, pick the `studio_id` (place ID tells same-named windows apart),
then `get_studio_state`. Never edit while a playtest runs; a playtest you did not start is the user's.

## Rules that apply to every task

- **The server decides.** Anything a client sends is a request to validate, never a fact. Money, damage,
  inventory and saving happen only on the server (`references/security.md`).
- **Every code call is stateless.** Each `execute_luau` starts empty: re-find your root by exact name, read
  real positions back, store cross-call data as attributes, and print a short summary at the end. A call that
  errors or times out may still have run; read back before retrying.
- **Test place only.** `execute_luau` runs with the user's Studio rights; DataStore calls from Studio with API
  access hit live data. Ask before publishing, saving over a place, or inserting someone else's asset.
- **Measure, then claim.** No "done" without the overlap checker, screenshots from at least four angles,
  console output read back, and for gameplay a playtest.
- **Current APIs only.** `task.wait/spawn/delay`, `PivotTo/GetPivot`, `Raycast`, `GetPartBoundsInBox` and
  `GetPartsInPart`, `UpdateAsync`, the Input Action System. Check `references/deprecated.md` when unsure.
- **Write lessons back.** When a build or test teaches something, add it as a rule to the matching reference.

## Building in Studio, short form

1. Write the build sheet: root name, anchor, named dimensions, height stack, palette, part budget. Run
   `siteCheck` from BuildKit over the planned bounds and clear what is there (templates put a SpawnLocation
   at the origin).
2. Each call: paste `scripts/BuildKit.luau`, set `ROOT_NAME`, build one bounded phase (about 10-40 parts),
   end with `summary(root())`.
3. After each phase run `scripts/OverlapCheck.luau` (set `ROOT_NAME`). Fix until it reports
   `overlaps=0 coplanar=0`.
4. `screen_capture` from at least four camera positions (eye level at the entrance, high three-quarter,
   opposite side, a close-up), look at each picture and describe it before moving on.
5. Write at least five defects per picture and score the `3d-building` rubric; run `scripts/BuildStats.luau`.
6. Fix the worst defects, re-run 3 to 5. At least three passes (blockout, detail, dressing); curved or
   detailed objects come from Blender as meshes (`references/building.md`). Before "done", a fresh subagent
   that sees only the target and the screenshots lists the worst problems.

Details, numbers and Roblox-specific traps: `references/building.md`.

## Writing game code, short form

- Strict Luau: `--!strict` at the top of every new module, `export type` for public types, the `task` library,
  one owner per connection and a cleanup path for each (`references/luau.md`).
- One server entry Script and one client entry LocalScript, each running module `init` then `start`
  (`references/architecture.md`).
- Every RemoteEvent handler: check types, finite numbers, sizes, instance ancestry, ownership, distance and a
  per-player rate limit, then act. Reject; do not clamp (`references/security.md`).
- Player data: session-locked `UpdateAsync` or ProfileStore; never default data after a failed load; developer
  products granted only from the receipt handler, idempotent on `PurchaseId` (`references/data.md`).
- UI: Scale plus constraints, safe-area insets set explicitly, touch targets about 44-48 px, a layout per
  mode (phone, tablet, gamepad, desktop) where one layout does not fit, every action on the pad
  (`references/ui.md`). Never check only on this PC: run `scripts/DeviceSweep.luau` and screenshot each device
  (`references/devices.md`).

## Reviewing a game

Go through, in order: security (`references/security.md` checklist), data and purchases (`references/data.md`
checklist), deprecated APIs (`references/deprecated.md`), performance (`references/architecture.md`), UI on
every device and gamepad (`references/devices.md`), then design (`references/game-design.md`). Report each finding with the
file, the risk in one plain sentence, and the fix.
