---
tags: [world, event]
---
# Coral Arena
Back to [[00 The Deep - Home]] · Event: [[Golden Coral Event]] · `Workspace.Arena`

A floating coral island far from spawn, at (2400, 260, 2400), well above any water, so swimming and air never kick in.

## Layout
- **Central plaza**: sand disc with a coral rim. The **Sweeper** (slow spinning coral arm on a motor) sweeps the whole plaza, so you have to jump it.
- **4 outer islands**, each with its own theme and 3 coral cover pieces:
  - North — Brain Garden (pink and peach coral)
  - East — Wreck Deck (wood planks, raised)
  - South — Clam Bed (pale limestone, teal coral)
  - West — Crystal Grotto (glowing purple and cyan crystals, raised)
- **Paths:**
  - North bridge with coral rails.
  - Wooden ramp up to the Wreck Deck.
  - A narrow ramp with no rails up to the Crystal Grotto.
  - The south bridge is broken: the **Sinking Clam** fills the gap, then drops 14 studs and comes back.
- **Ferries**: 4 moving platforms shuttling between the outer islands.
- Rising bubbles, tall coral pillars in the void around it, and 8 spawn points (2 per outer island).

Moving floors are physics platforms on constraints, so players ride them properly. `Arena.ArenaMotion` drives them.

## Who uses it (25 Dec 2026)
One thing at a time: the [[Golden Coral Event]], the [[Battle]] or a [[Ranked]] match. `ServerScriptService.ArenaKit` lends it out (`take` and `free`) and runs every round:
| Mode | Used by | Rule |
|---|---|---|
| `last` | Golden Coral | out after one knock-out, last diver wins |
| `kos` | Battle (Harpoon Hunt), Ranked | you come back after 3 seconds, most knock-outs wins |
| `rush` | Battle (Coral Rush) | grab glowing corals, no weapons |
| `teams` | Battle (Reef Defence) | two teams, one big coral each |

- Every 6 seconds each diver gets a harpoon back, up to 3 (not in `last`).
- The team corals and the glowing corals are in `workspace.ArenaLive` while a round runs.
- Damage, reload, shield and coral health: the table at the top of `ArenaKit`.
- The light of the golden statue is dimmer since 25 Dec (it washed out the sand).
