---
tags: [system, progression]
---
# Ranked
Back to [[00 The Deep - Home]] · Arena: [[Coral Arena]] · Titles: [[Levels & Titles]]

Built 25 Dec 2026 (Build Plan step 11). Server: `ServerScriptService.Ranked` · Numbers: `ReplicatedStorage.RankConfig` · Screen: `StarterPlayerScripts.RankedUI`

## How it goes
- Opens at **level 10**. The badge beside your level opens the window (also the grey plate with a lock before that).
- **Find a match** puts you in a queue. You keep mining; a small strip at the top shows who is waiting.
- 2 to 6 divers. 12 seconds after the second diver joins it starts (5 seconds when it is full).
- One match: knock-outs in the arena, 90 seconds or first to **5**. You come back 3 seconds after a knock-out.
- It never starts when the Golden Coral or the Battle needs the arena within the next 2 minutes. The strip then says that the arena is busy.

## Trophies and ranks
| Rank | From |
|---|---|
| Driftwood | 0 |
| Reef | 200 |
| Pearl | 500 |
| Abyss | 1,000 |
| Leviathan | 1,800 |

- Two divers: +30 for a win, -12 for a loss. More divers: see `GAIN` in `RankConfig`.
- You **never drop out of a rank** you have reached.
- The loss is taken off when the match starts and given back at the end, so leaving never pays.
- A match also pays 3 minutes of income to the winner and 1.5 to the others. A match that is over in under 45 seconds pays less, so friends can't trade quick wins for pearls.
- Your rank stands under your title over your head, with a badge beside your level. Five badges: `ReplicatedStorage.RankBadges` (made in Blender).

## Reward road
13 rewards by your **best trophies ever**, so losing never closes one: pearls, corals of your own or a higher rarity, and two potions. Taken one after the other. All amounts grow with the player.

Saved: `S_Trophies`, `S_TrophyBest`, `S_RoadGot`, `S_Ranked`, `S_RankedWins`.

## Test it
Admin > Tools > **100 trophies**. With two players: `ServerStorage.Dev_TwoPlayers`, part `ranked`.
