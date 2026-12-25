---
tags: [system, progression]
---
# Levels & Titles
Back to [[00 The Deep - Home]] · Config: `ReplicatedStorage.LevelConfig` · Server: `ServerScriptService.Progression` · UI: `LevelUI`

## How XP works
- Every hit on coral gives XP, breaking it gives a bonus. Deeper tiers give more.
  - Hit XP by tier: 1 / 2 / 4 / 8
  - Break XP by tier: 12 / 30 / 60 / 120
- XP needed for the next level: `40 × level^1.45 + 60`. Max level 100.
- The `XPMult` attribute (e.g. from a pass) multiplies all XP.
- Saved with the player's data (`level`, `xp`) in DeepSong_v1.
- Other XP sources: Golden Coral (solo claim 150, arena kill 80, arena win 400, taking part 60).

## Titles (a new one every 10 levels)
| Level | Title |
|---|---|
| 1 | Beach Paddler |
| 10 | Reef Snorkeler |
| 20 | Coral Cracker |
| 30 | Tide Runner |
| 40 | Twilight Diver |
| 50 | Trench Breaker |
| 60 | Pressure Proof |
| 70 | Glowcave Hunter |
| 80 | Abyss Walker |
| 90 | Shark Whisperer |
| 100 | Legend of the Deep |

Each milestone pays **level × 60 pearls** and shows a big "NEW TITLE" banner.

## Rank under the title (25 Dec)
From level 10 your rank from [[Ranked]] stands under your title over your head, and its badge beside your level opens the Ranked window.

## UI
- Level card under the pearl counter: coral ring with the level, title, gradient XP bar.
- "+N XP" popups; level-up banners queue up so several at once don't overlap.
- Overhead tag "Lv N · Title" (gold for VIP), seen by everyone except the player it belongs to: their own title is in the level card at the bottom right. Level also shows in the player list.
- Hidden during the intro.
