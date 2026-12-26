---
tags: [system, event]
---
# Golden Coral Event
Back to [[00 The Deep - Home]] · Arena: [[Coral Arena]] · Also there: [[Battle]] · [[Ranked]] · Server: `ServerScriptService.GoldenCoralEvent` (the coral) and `ArenaKit` (the fight) · Client: `EventUI`

## Flow
1. **Once in about 20 minutes** (since 25 Dec, see the timetable in [[Battle]]) a golden coral appears at a random spot on the reef floor, so the depth is random too (at least 14 m deep, always in open water).
2. Everyone gets a gold banner with a **15-second countdown** (ticks, last 5 s turn red), a marker with the distance, and the depth.
3. A clear **ring** shows the zone: a golden force-field sphere, radius **10 studs** (about 4 players), with glowing rings on the floor and around the middle, plus a light beam up to the surface.
4. When the timer hits 0:
   - **2+ divers inside** → all of them are pulled into the [[Coral Arena]].
   - **1 diver inside** → they claim it alone: +250 pearls, +150 XP.
   - **Nobody** → it sinks away.

## Arena rules
- Everyone gets a **Harpoon Gun**: 50 damage (2 hits kill), fires every **2.5 s**, starts with **2 harpoons**.
- Out of harpoons? Press **2** for your **pickaxe**: 25 damage (half a harpoon), swing every **1.5 s**.
- **Pickaxe kill = +1 harpoon**, up to **5**.
- No health regen in the arena, so 2 harpoons always kill.
- 3-second spawn protection, then "3, 2, 1, FIGHT!".
- Falling off the island kills you; whoever hit you in the last 8 s gets the KO.
- The last diver standing wins. After 2:30 the survivor with the most KOs (then most health) wins.
- If the last two knock each other out at the same moment it's a draw: nobody wins, both get the second prize.
- **Rewards:** pearls by the table below. Winner +400 XP · each KO +80 XP · everyone else +60 XP.
- Losers respawn on the island as normal; the winner is sent back after the results banner.

## Controls
1 = harpoon · 2 = pickaxe · Q = swap · click/tap to fire. Slots, ammo pips and cooldowns are at the bottom; timer and divers left at the top; kill feed on the right.

## Anti-cheat
Everything is checked on the server: cooldowns, ammo, round start, that you're holding the right tool, harpoon raycast, and the pickaxe range (8 studs, in front of you).

## Testing
Admin Panel → Tools → **Spawn Golden Coral** or **Golden Coral (solo arena test)**. Tested solo in Studio on 18 Nov: 2-hit kill, ammo cap, pickaxe 4-hit kill + bonus harpoon, fall death, rewards and returning to the island all worked. **25 Dec: tested with two real players** (`ServerStorage.Dev_TwoPlayers`): countdown, both pulled in, two hits, KO, prizes, both home again, and a second battle that ends in a draw.

## Rewards (since 25 Dec)
Pearls are paid as **minutes of your own income**, set by the pick you have equipped (`ReplicatedStorage.Economy`).
| | Minutes | Coral Pick | Shell | Pearl | Abyss | Song or Trident |
|---|---|---|---|---|---|---|
| Golden coral cash-in (alone) | 8 | 20K | 92K | 1.3M | 15M | 40M |
| Arena win | 6 | 15K | 69K | 950K | 11M | 30M |
| 2nd, or a draw | 3.5 | 8,800 | 40K | 550K | 6.4M | 18M |
| 3rd | 2 | 5,000 | 23K | 320K | 3.6M | 10M |
| Taking part | 1 | 2,500 | 12K | 160K | 1.8M | 5M |
| Each KO | 1 | 2,500 | 12K | 160K | 1.8M | 5M |

XP is unchanged. The result message also sends each player their own pearl amount (`you`).

**Scheduling (25 Dec):** `ServerScriptService.EventCalendar` starts the Golden Coral, the Battle and the Night Tide, always at least 5 minutes between the first two. Everybody is told 45 seconds before the golden coral rises.
