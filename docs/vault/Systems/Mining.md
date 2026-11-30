---
tags: [system]
---
# Mining
Back to [[00 The Deep - Home]] · Server: `ServerScriptService.CoralMining` · Client: `Coral Pick.PickClient`, `CoralFX`

- Tool: **Coral Pick** (StarterPack). Its look changes per equipped pick via `PickVisuals` — see [[Pickaxe Design Log]].
- Aim at coral (highlight + HP bar), click to swing. Range **13** studs, cooldown **0.42 s**.
- Damage per swing = player attribute `PickPower` (from the equipped pick).
- Server remote `Remotes.Mine`; FX via `Remotes.MineFX` (`hit` / `break` / `regrow`, now also passes the miner so the trident can play its impact).
- 

## Coral species (since 27 Nov 2026)
- Every reef coral is one of the **20 Page-1 species** in `ReplicatedStorage.CoralCatalog` (rarity, zone, `minPower`, HP, value, XP, respawn, hint, fact, condition).
- Placeholder models: `ReplicatedStorage.CoralTemplates/<speciesId>`, built with CoralKit3. Rarer = bigger. Rare+ has a light in its rarity colour; Epic and Legendary add glow motes.
- Coral attributes: `Species`, `Rarity`, `MinPower`, `HP`, `MaxHP`, `Tier` (zone index, still used for the old shard drops until Build Plan step 3), `Mineable`, `Broken`.
- **Min pick power:** if `PickPower < minPower`, the hit does nothing. The server fires `MineFX(m,"locked")` to that player only: grey sparks, dull clank, toast "X needs a <pick>".
- **XP** per hit and break comes from rarity (Common 1/12 … Legendary 14/250). **Respawn** times also come from rarity (45 s … 200 s).
- **Hover label** (`PickClient`): species name in its rarity colour plus the rarity name, or red "✕ name · needs <pick>".

Corals are spawned at runtime by `CoralSpawner` (see [[Reef & Ocean]]). When one breaks, `CoralMining` calls `Spawner.Broken(m)`.

## Plain coral
85% of every zone (50% at The Bottom) is plain filler coral (`plain_<zone>` species, rarity `Plain`, 3–4 shape variants each in muted colours, templates `plain_<zone>_<n>`). It sells for pearls but isn't in the Book, and the hover label shows no rarity. Values: [[Reef 1 Balance]].

## Mining VFX by rarity (`CoralFX`)
| Rarity | Hit | Break |
|---|---|---|
| Common | burst | burst |
| Uncommon | + glints | + glints |
| Rare | + glints | + blue ring + flash |
| Epic | + flash | + second ring, crystal chime, small camera kick |
| Legendary | + flash | + light beam 40 studs up, coral ring, big flash, chime, bigger camera kick |

Numbers and the progression design: [[Reef 1 Balance]] · Species list: [[Coral Book]] / `CoralCatalog`.


## Coral bag (27 Nov)
- A broken coral goes into `Inventory` as **that coral** (species id +1). `Remotes.ShardGain(id,1,pos)` plays the fly-in. Book corals show a toast ("+1 Pebble Brain · new! Add it to your Book"); plain coral doesn't.
- **Full bag:** the hit is refused before any damage. `MineFX(m,"bagfull")` → clank + "Bag full" toast + the bag counter shakes.
- Bag actions: `Remotes.CoralAction:InvokeServer("sell", id, n)` (near Finn) / `("book", id)`. Finn's sell = `Remotes.Sell` (plain coral only). See [[Economy & Shop]].
