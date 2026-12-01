# Review checklists

Short forms of the `roblox-game` references, so the loop works even without that skill. With it installed, read
`security.md` and `data.md` there for the reasons and examples.

## Security

For every RemoteEvent, RemoteFunction, ProximityPrompt, ClickDetector, DragDetector and `Touched` handler that
changes game state:

- [ ] per-player rate limit on the server
- [ ] `typeof` check on every argument
- [ ] numbers: `math.isfinite`, integer where needed, range checked; vectors checked per component
- [ ] strings: length cap, valid UTF-8; tables: key count and key types capped
- [ ] instances: class checked, `IsDescendantOf` the expected folder, player allowed to use it
- [ ] player owns the target; server-side distance check
- [ ] invalid input rejected (not clamped)
- [ ] prices, odds, rewards and damage computed on the server from server data
- [ ] no `InvokeClient`; no `UnreliableRemoteEvent` for money, items or damage
- [ ] no payout from `Touched` on parts a client can move
- [ ] admin actions check UserId or rank on the server every call

## Data and purchases

- [ ] player data loaded and saved with a session lock (`UpdateAsync` with lock metadata, or ProfileStore)
- [ ] failed load gives no default data (retry, then kick)
- [ ] saves in parallel in `BindToClose`; autosave with random offsets; retries with backoff
- [ ] one `ProcessReceipt` handler; PurchaseId stored in saved data; `PurchaseGranted` only after the save
- [ ] permanent pass rewards only when `GetPassOwnershipAsync(...).Owned`
- [ ] paid random items show odds before purchase and follow `PolicyService`
- [ ] tests use a separate test game (Studio API access writes live data)

## Code

- [ ] `--!strict` modules, no deprecated APIs (`task.*`, `PivotTo`, `Raycast`, spatial queries with `OverlapParams`)
- [ ] every connection disconnected by its owner; per-player state cleared on leave
- [ ] external calls (`DataStore`, `Marketplace`, `Policy`, `HTTP`, `Teleport`) in `pcall` with a real failure path

## World

- [ ] OverlapCheck `overlaps=0 coplanar=0`
- [ ] four or more screenshots reviewed after the last change
- [ ] static parts anchored; decor without collision and touch
