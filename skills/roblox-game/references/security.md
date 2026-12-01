# Security

Source of truth: https://create.roblox.com/docs/scripting/security/client-server-boundary. Exploiters run any
client code, fire any remote with any arguments, and read everything replicated. Only server checks hold.
Obfuscation, renamed or "hidden" remotes and encrypted payloads do not help.

## Remote handler template

```lua
--!strict
local MAX_QTY = 99

local function isInt(n: any, lo: number, hi: number): boolean
	return typeof(n) == "number" and math.isfinite(n) and n % 1 == 0 and n >= lo and n <= hi
end

Remotes.BuyItem.OnServerEvent:Connect(function(player: Player, itemId: unknown, qty: unknown)
	if not RateLimit.take(player, "BuyItem") then return end
	if typeof(itemId) ~= "string" or #itemId > 32 or not Catalog[itemId] then return end
	if not isInt(qty, 1, MAX_QTY) then return end
	Shop.buy(player, itemId, qty :: number) -- server looks up the price; client never sends it
end)
```

Validation rules:

- **Types:** `typeof` every argument. Reject tables posing as Instances.
- **Numbers:** `math.isfinite` (rejects NaN and infinity; also check each Vector3 component), integer check
  where needed, range check. NaN spreads: one NaN in shared data (a trade offer, a leaderboard) poisons others.
- **Strings:** length cap, `utf8.len` not nil, never RichText or `loadstring` on them.
- **Tables:** cap key count and depth, check key types. Remote tables lose metatables and functions, turn
  non-string keys into strings, and truncate arrays at nil; send flat arrays or string-keyed dictionaries.
  Normalize IDs (`2`, `"2"`, `"02"` are different keys) and look them up in the server's own table.
- **Instances:** check class, `IsDescendantOf(expectedFolder)`, and that this player may use that object. Never
  let the client name a path or instance for the server to delete, move, require or load.
- **Ownership and distance:** the player owns the plot, item or pet; the player's server-side character is
  close enough to the target.
- **Reject, do not clamp.** Clamping hides abuse and still lets the attacker pick the best allowed value.

## Rate limits

Limit every client-triggerable path, not just remotes: `Touched` on payout parts, ProximityPrompts,
ClickDetectors, and anything that calls DataStores, badges, cloning of big models, or broadcasts to all clients.
A token bucket per player per action (for example capacity 5, one token every 2 seconds), cleared on
`PlayerRemoving`. Client-side cooldowns are cosmetic only.

## Interaction objects

- **ProximityPrompt:** the client can fire it while it is disabled on the server and can change its
  `Enabled`, `MaxActivationDistance` and `RequiresLineOfSight` locally. Only `Triggered` gets a server distance
  check. Re-check state and distance in the handler.
- **ClickDetector:** no server checks at all (any distance, even disabled). Check everything.
- **DragDetector:** checks only `Enabled` and its permission policy.
- **Unanchored parts:** an exploiter can take network ownership and move them, fire or suppress `Touched`, or
  write NaN positions. Never pay out from `Touched` on client-owned parts; use anchored parts or server checks.
  A client also controls its own character's speed and position: check movement on the server.

## Combat

The client sends the shot origin and what it thinks it hit (part and position), never "damage this target".
The server checks: origin near the shooter's server-side head (with latency slack, about 6 studs), hit point
near the claimed part (about 4 studs plus target speed times about 0.35 s), line of sight through static
geometry only, fire rate (token bucket a little above the weapon rate), ammo, team, target alive, and states
such as reloading. Server computes damage. Set accessories `CanQuery = false` so they do not block hits.

## Economy

- Leaderstats are display only; the real values live in server tables and saved data.
- Prices, drop tables, rewards and odds live on the server (ServerStorage), never in replicated modules.
- Make each grant and its "claimed" mark one idempotent write keyed by an operation ID, or mark claimed only
  after the grant succeeds. Marking first and then failing loses the reward; granting twice duplicates it.
- Trades: both sides validate, then commit together, or nothing changes. Across save keys, write a transfer
  record first, make each step idempotent, and finish pending records at start-up.
- Log large or unusual transactions.

## Anti-exploit

- Never punish on one signal. Score suspicion across several (speed, teleport distance, impossible rates,
  failed validations, a honeypot remote no real client fires), then escalate: log, mitigate quietly
  (rubber-band, ignore), restrict, ban.
- `Players:BanAsync` is server-only, needs `Players.BanningEnabled` (Studio), yields, and goes in `pcall`.
- Admin commands: check UserId or group rank on the server on every call, deny if the check errors, log use.
- Avoid `RemoteFunction:InvokeClient`: it errors if the client errors or leaves, and hangs forever if the
  client never answers.
- `UnreliableRemoteEvent` can drop, reorder and truncate (about 1,000 bytes); never use it for money,
  inventory or damage.
- Inserted Creator Store models can hide backdoors (`require(id)`, `loadstring`, `getfenv`). Search new inserts
  for scripts before keeping them.
- Places: Access Control "Secure within universe only"; test places in a separate game.

## Review checklist

- [ ] every remote handler: rate limit, type, finite, range, size, instance ancestry, ownership, distance
- [ ] no prices, odds or secrets in replicated code
- [ ] no payout from client-controllable `Touched`, ClickDetector or prompt without server checks
- [ ] grants idempotent; claims and grants in one write
- [ ] no `InvokeClient`; no unreliable remotes for state that matters
- [ ] enforcement uses several signals and escalates
- [ ] admin checks server-side on every call
- [ ] inserted assets searched for scripts
