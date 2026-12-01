# Data, purchases and monetization

Sources: create.roblox.com pages for GlobalDataStore, data store limits, player data and purchasing,
MarketplaceService, passes, paid random items, PolicyService (checked 2026-12-01).

## Player data

Use **ProfileStore** (MadStudioRoblox, maintained; ProfileService is unsupported) or the official
session-locking pattern below. Never hand-roll `SetAsync` saves for player data.

Official pattern:

1. **Load** with `UpdateAsync`. Inside the transform, read the key's metadata: if another server's lock is
   younger than the expiry, return nil (cancel) and retry later or kick. Otherwise write this server's lock
   (a GUID) into the metadata and keep it.
2. **If the load fails, the player gets no data.** Retry, then kick with a message. Never fall back to default
   data: the next save would wipe their real progress.
3. **Every write** goes through `UpdateAsync` and aborts if the lock is no longer this server's.
4. **Autosave** about every 180 s, with a random offset per player so servers do not save together. Autosave
   refreshes the lock.
5. **On leave and in `game:BindToClose`**, do a final save that releases the lock. In BindToClose save every
   player **in parallel** and wait for all of them (about 30 s total).
6. **Retry** with exponential backoff and jitter (for example 5 tries, 2 s up to 32 s) in a per-key queue, so an
   old retry can never overwrite a newer save.

`UpdateAsync` rules: the transform must not yield and may run more than once; return nil to cancel. It costs a
read and a write. Pass metadata on every write or it is lost. Strings must be valid UTF-8.

A failed write means "no success reply", not "nothing written". Before refunding or retrying something that
matters, re-read with `DataStoreGetOptions.UseCache = false`. Never auto-replay `IncrementAsync`.

## Limits (per server, per minute)

| Request | Budget |
|---|---|
| Standard read / write / remove | 60 + 40 x players each |
| List | 5 + 2 x players |
| Ordered store write / remove | 30 + 5 x players |

Values up to 4,194,304 characters. Check `DataStoreService:GetRequestBudgetForRequestType` before bursts. Older
skills and posts say 60 + 10 x players; that is out of date.

## Keys and schema

- Few stores, one value per player, key `player_<UserId>` (makes data deletion requests easy).
- Keep a `version` field in the data and migrate on load; do not start a new store name per schema change (it
  strands the old data).
- No Instances in saved data; flat tables with string keys; no NaN or infinity.
- `OrderedDataStore` holds integers only (leaderboards). `MemoryStoreService` is temporary (queues, matchmaking,
  cross-server caches); the source of truth stays in DataStores. `MessagingService` is best effort.
- Studio with "Enable Studio Access to API Services" writes **live** data. Use a separate test game.

## Developer products (ProcessReceipt)

- Set `MarketplaceService.ProcessReceipt` once, in one server Script, routing by product ID. (Newer:
  `BindReceiptHandler`; bound handlers run first.) With no handler, receipts are lost.
- Roblox does **not** retry on a timer. A `NotProcessedYet` receipt comes back only when the player buys
  another product or rejoins. The same receipt can run on two servers at once.
- Handler, in order:
  1. Wait for the player's data to load (stop if they leave).
  2. If `receipt.PurchaseId` is already in their saved purchase history, return `PurchaseGranted`.
  3. Grant in memory, add the PurchaseId to the history, save.
  4. Return `PurchaseGranted` only if the save succeeded; otherwise `NotProcessedYet`.
- Never grant from `PromptProductPurchaseFinished`. Products cannot be deleted; take retired ones off sale.

## Passes

- Free trials on passes start **2026-12-02**. During a trial, `PromptGamePassPurchaseFinished` fires with success
  and ownership checks may report the pass. `MarketplaceService:GetPassOwnershipAsync` returns `Owned` (bought)
  and `Active` (bought or trial). Grant anything permanent (currency, saved unlocks) only when `Owned` is true.
- Pass perks are applied at runtime (join, spawn, use) from an ownership check, never saved as owned.
- Roblox revokes passes on refund; reversing developer-product benefits is up to you.

## Paid random items and policy

Anything random bought with Robux, or with currency bought with Robux (eggs, crates, spins, enhancement rolls,
luck boosts), must:

- show every outcome with percentage odds summing to 100% **before** purchase (an "Info"/"Details" button is
  allowed for long lists; a bare (i) icon is not);
- update odds per player when an outcome can only be won once, and show boosted odds as numbers;
- check `PolicyService:GetPolicyInfoForPlayerAsync` (in `pcall`; on failure, refuse the paid path). If
  `ArePaidRandomItemsRestricted`, apply one treatment: free earnable path, disclosed fixed order, direct
  purchase priced at expected value, hide it, block with a message, or keep the player out of that area. If
  `IsPaidItemTradingAllowed` is false, no trading of paid items.

Generate the displayed odds from the server's weight table; keep pity counters on the server. Timers and
discounts must be real; no pushy copy aimed at children ("View" beats "BUY NOW!!").

## Other monetization

- Engagement-based Premium Payouts ended 2025-07-24 (replaced by Creator Rewards).
- No API tells you whether a player liked or favorited the game; only group membership can be checked.
- Deprecated: `GetProductInfo` (use `GetProductInfoAsync`), `PlayerOwnsAsset` (`PlayerOwnsAssetAsync`),
  `PromptPremiumPurchase` (`PromptRobloxSubscriptionPurchase`), `GlobalDataStore.OnUpdate` (MessagingService).

## Review checklist

- [ ] session-locked loads and saves; no default data after a failed load
- [ ] parallel saves in BindToClose; autosave with offsets; per-key retry queue
- [ ] one receipt handler; PurchaseId history saved with the grant; Granted only after save
- [ ] permanent pass grants check `Owned`
- [ ] paid random items: odds shown, PolicyService branch, server-side weights
- [ ] test game separate from live data
