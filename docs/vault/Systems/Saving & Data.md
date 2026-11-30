---
tags: [system]
---
# Saving & Data
Back to [[00 The Deep - Home]]

- DataStore: **DeepSong_v1** (name kept from the old title; don't rename it or saves are lost).
- Saves: pearls, `inv` (coral species id → count), `book` (list of species ids), owned gear (picks, goggles, bags), equipped pick and goggles, level, XP.
- **Migration (27 Nov):** old saves had shards in `inv`. On load they're paid out as pearls at their old values (Reef 2, Twilight 6, Abyss 15, Glow 40). Not testable in Studio (DataStore API is off); check on the live game.
- Player folders: `leaderstats.Pearls`, `Inventory` (IntValues by species id), `Book` (BoolValues by species id), `Owned`.
- Player attributes: `Pick`, `Goggles`, `PickPower`, `MaxBreath`, `Breath`, `BagCount`, `BagCap`, `BonusBag`, `BookCount`, `Pass_<key>`, `SwimSpeedMult`, `SharkRepel`, `BonusAir`, `PearlMult`, `Level`, `XP`, `XPNeed`, `XPMult`, `IsAdmin`, `InArena`.
