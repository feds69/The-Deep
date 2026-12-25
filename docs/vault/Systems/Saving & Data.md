---
tags: [system]
---
# Saving & Data
Back to [[00 The Deep - Home]]

- DataStore: **DeepSong_v1** (name kept from the old title; don't rename it or saves are lost).
- Saves: pearls, `inv` (coral species id → count), `book` (list of species ids), owned gear (picks, goggles, bags), equipped pick and goggles, level, XP.
- **Migration (27 Nov):** old saves had shards in `inv`. On load they're paid out as pearls at their old values (Reef 2, Twilight 6, Abyss 15, Glow 40). Not testable in Studio (DataStore API is off); check on the live game.
- **Safety (25 Dec, `ServerScriptService.SaveStore`):** a load retries 6 times and never treats a failure as a new player (the player is asked to rejoin instead). One server at a time holds a save (`lock`: server id + time, ignored after 5 minutes). Saves use UpdateAsync, retry, keep fields they don't know, and never overwrite another server's newer save. On shutdown everyone is saved at once.
- Also saved: `receipts` (last 50 Robux purchase ids), `page1`, `tut`, and `ext`: every player attribute whose name starts with `S_` (streak, goals, lifetime totals, potions, breeding, wheel, settings as `S_Opt_`...). To save something new, give it an `S_` name.
- New on 25 Dec, all of them `S_` attributes, so old saves load as before: `S_Battles`, `S_BattleWins`, `S_Trophies`, `S_TrophyBest`, `S_RoadGot`, `S_Ranked`, `S_RankedWins`, `S_Life`, `S_Pets`, `S_PetsOn`, `S_BreedPair`, `S_BreedLuck`, `S_Page2`, `S_Helmet`. Hybrids are saved in `inv` and `book` like every other coral.
- Other server scripts save through `ServerStorage.SaveApi`: `:Invoke(player,"save")`.
- Player folders: `leaderstats.Pearls`, `Inventory` (IntValues by species id), `Book` (BoolValues by species id), `Owned`.
- Player attributes: `Pick`, `Goggles`, `PickPower`, `MaxBreath`, `Breath`, `BagCount`, `BagCap`, `BonusBag`, `BookCount`, `Pass_<key>`, `SwimSpeedMult`, `SharkRepel`, `BonusAir`, `PearlMult`, `Level`, `XP`, `XPNeed`, `XPMult`, `IsAdmin`, `InArena`.
