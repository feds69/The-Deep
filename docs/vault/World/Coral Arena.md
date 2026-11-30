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
