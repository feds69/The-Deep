---
tags: [system, event]
---
# Golden Coral Event
Back to [[00 The Deep - Home]] · Arena: [[Coral Arena]] · Server: `ServerScriptService.GoldenCoralEvent` · Client: `EventUI`

## Flow
1. **Every 15 minutes** a golden coral appears at a random spot on the reef floor, so the depth is random too (at least 14 m deep, always in open water).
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
- **Rewards:** winner +500 pearls, +400 XP · each KO +80 XP · everyone else +60 XP.
- Losers respawn on the island as normal; the winner is sent back after the results banner.

## Controls
1 = harpoon · 2 = pickaxe · Q = swap · click/tap to fire. Slots, ammo pips and cooldowns are at the bottom; timer and divers left at the top; kill feed on the right.

## Anti-cheat
Everything is checked on the server: cooldowns, ammo, round start, that you're holding the right tool, harpoon raycast, and the pickaxe range (8 studs, in front of you).

## Testing
Admin Panel → Tools → **Spawn Golden Coral** or **Golden Coral (solo arena test)**. Tested solo in Studio on 18 Nov: 2-hit kill, ammo cap, pickaxe 4-hit kill + bonus harpoon, fall death, rewards and returning to the island all worked. Still needs a real 2+ player test.

## Rewards (rescaled 30 Nov)
Pearls are paid as **minutes of your own income**, set by your pick tier: Coral = Shallows, Shell = Twilight, Pearl = Trench, Abyss/Song = Glow.
| | Minutes | Shallows | Twilight | Trench | Glow |
|---|---|---|---|---|---|
| Golden coral cash-in (alone) | 8 | 130 | 370 | 840 | 1,900 |
| Arena win | 6 | 100 | 280 | 630 | 1,425 |
| 2nd | 3.5 | 55 | 160 | 370 | 830 |
| 3rd | 2 | 35 | 95 | 210 | 475 |
| Taking part | 1 | 15 | 45 | 105 | 240 |
| Each KO | 1 | 15 | 45 | 105 | 240 |

XP is unchanged. The result message also sends each player their own pearl amount (`you`).

**Scheduling:** the event won't start within ~9 min before a Night Tide, during one, or within 5 min after one. Night Tide also waits 5 min around the event.
