---
tags: [system, event]
---
# Battle
Back to [[00 The Deep - Home]] · Arena: [[Coral Arena]] · Also in the arena: [[Golden Coral Event]] · [[Ranked]]

Built 25 Dec 2026 (Build Plan steps 9 and 10). Server: `ServerScriptService.Battle` · Numbers: `ReplicatedStorage.BattleConfig` · Screen: `StarterPlayerScripts.BattleUI` · Weapons, health and knock-outs: `ServerScriptService.ArenaKit` (server) and `EventUI` (screen).

## How it goes
1. **Invite.** Everybody gets a card with **Join** and **No** (keys Y and N, D-pad up and down on a controller), 30 seconds. It drops to 5 seconds once everybody has answered. If a window is open, a small strip shows instead of the card.
2. **The pot.** A giant clam filled with coral, so it always looks full. The real amounts stand beside it.
3. **Three short games**, about 4 minutes in all:
   | Game | Time | With others | Alone |
   |---|---|---|---|
   | Coral Rush | 45 s | grab the most glowing corals | the same, against the clock |
   | Harpoon Hunt | 70 s | knock out divers, you come back after 3 s | hit the flying fish |
   | Reef Defence | 80 s | two teams, smash the other team's coral | smash the far coral as fast as you can |
4. **Points** after each game: 10, 7, 5, 4, 3, 2, 1 by place. Reef Defence: 10 for the winning team, 7 for a draw, 5 for the losers, +2 for the best diver of a team of two or more.
5. **The pot is shared** by the final place, and everybody goes back to where they were.

## The pot
- The **game** fills it. Players never put in their own coral.
- Every diver who joins adds 4 corals and 3 minutes of income, and there is one coral of a higher rarity for every two divers (at least one).
- Everybody sees and gets the pot in **their own** rarity and income, so a new player and a rich player can play together.
- Shares: weights 6, 4, 3 and then 1.5 each. Two divers: 60% and 40%.
- Alone: 40% for playing, the rest for medals (3 per game).

What that comes to, in minutes of the player's own mining (a battle takes about 4.5):
| Divers | First | Last |
|---|---|---|
| 1 | 4 to 8 with some medals, up to 12 | 2.5 to 5 |
| 2 | 6 to 10 | 4 to 7 |
| 4 | 9 to 14 | 2 to 3.5 |
| 6 | 11 to 18 | 3 to 4.5 |

## When (`ServerScriptService.EventCalendar`)
One Golden Coral, one Battle and one Night Tide in about 20 minutes, never close together:
- Golden Coral 4.5 to 7 minutes after the server starts
- Battle 8 to 10 minutes after the Golden Coral, and at least 5 minutes after it ended
- Night Tide 45 seconds after the Battle ends, for 4 minutes
- the next Golden Coral 10.5 to 11.5 minutes after the Battle began

The Goals window shows all the times (`GoldenNextAt`, `BattleNextAt`, `NightNextAt` on the workspace).

## Good to know
- Saved: `S_Battles`, `S_BattleWins`. The Top Divers board and the goal "win battles" count these with the Golden Coral wins (`GoalConfig.wins`).
- Leaving, resetting or falling in the middle is handled. A diver who is gone gets nothing.
- Test it: Admin > Tools > **Battle**, or `ServerStorage.BattleTrigger:Fire()`. With two players: `ServerStorage.Dev_TwoPlayers`, part `battle`.

## Changing it
- Times, points, shares and the size of the pot: `BattleConfig`.
- Damage, reload, shield, health of the team corals: the table at the top of `ArenaKit`.
