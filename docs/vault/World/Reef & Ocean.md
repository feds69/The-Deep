---
tags: [world]
---
# Reef & Ocean
Back to [[00 The Deep - Home]] · Coral: [[Mining]] · Numbers: [[Reef 1 Balance]]

## Reef 1 layout
- **Shallow shelf** around the trench at about −11 (The Shallows).
- **Trench:** X ≈ −40…35, Z ≈ 196…274, with walls dropping to a floor at about −233.
- **Caves:** 10 hollow caves along the walls (`Ocean.Caves`, Vector3Values with radius `R`), from −49 down to −234.
- **The Bottom:** a pit carved under **The Song** (`Ocean.TheSong`, core at (0, −224, 236)). Pit centre (−4, 236), floor ≈ −262, radius ≈ 17. It's the only place the 3 Legendaries and Abyss Coral grow.

## Zones (depth in studs = metres)
| Zone | Depth |
|---|---|
| The Shallows | 0–40 |
| Twilight Walls | 40–100 |
| Deep Trench | 100–180 |
| Glow Caves | 180–238 |
| The Bottom | 238+ |

A title card ("TWILIGHT WALLS", plus a one-line subtitle) shows when you swim into a new zone (`ZoneTitle`).

## Coral spawning (`ServerScriptService.CoralSpawner`)
- **Spots:** `ServerStorage.CoralSpots`, ~1,770 CFrameValues on floors, ledges, walls and cave walls. Attributes: `Zone`, `Cave`, `Shark`.
- **Caps per zone:** Shallows 42, Twilight 36, Trench 40, Glow Caves 36, Bottom 12.
- **Mix:** 85% plain coral / 15% Book species (Bottom 50%; cave spots 35%). Species weights: Common 10, Uncommon 5, Rare 3, Epic 2, Legendary 1. Condition species ×3 on their spots.
- **Mined coral** disappears, and a new one grows later at a **different random spot** (rarity respawn time ±30%).
- **At start-up** every Book species (except night-only) is guaranteed to exist somewhere.
- **Conditions:**
  - Plum Feather and Glowvein Lattice only on **cave** spots.
  - Velvet Crown only in the **shark's patrol** (Trench, X −48…48, Z 180…290).
  - Ember Fan only during the **Night Tide**.
- **Night Tide:** every 15 min, for 4 min. A toast goes to everyone, 3 Twilight plain corals turn into Ember Fans, and they fade when it ends. Admin → Tools → "Start Night Tide".
- **Rare spawn alert:** when an Epic or Legendary grows within 140 studs of you, a soft chime plays and a toast says "Something rare/legendary… is glowing nearby".
- **Testing:** `workspace:SetAttribute("CoralFastRespawn", true)` makes coral regrow after 3 s.

## Other
- `Ocean.Shark`: see [[Shark]]. `Ocean.LightRays`.
- Coral art is placeholder until the art pass: [[Coral Design Log]].
