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
- **Night Tide:** once in about 20 min, 45 seconds after a [[Battle]], for 4 min (`EventCalendar`). A toast goes to everyone, 3 Twilight plain corals turn into Ember Fans, and they fade when it ends. Admin → Tools → "Start Night Tide".
- **Rare spawn alert:** when an Epic or Legendary grows within 140 studs of you, a soft chime plays and a toast says "Something rare/legendary… is glowing nearby".
- **Testing:** `workspace:SetAttribute("CoralFastRespawn", true)` makes coral regrow after 3 s.

## Other
- `Ocean.Shark`: see [[Shark]]. `Ocean.LightRays`.
- Coral art is placeholder until the art pass: [[Coral Design Log]].

## New underwater (25 Dec 2026)
- `Ocean.ReefRocks` (stones, plate growths, barrel sponges), `Ocean.LedgeRocks` (the first coral's ledge), `Ocean.DiveMarker` (float line and flag buoy), `Ocean.FirstCoralLight` (three light shafts, four small corals and a soft lamp).
- Light and colour: `StarterPlayerScripts.Underwater_New`. Fish and sunbeams: `ReefLife`. What is drawn at what distance: `SceneryClient`.
- The first coral stands at (-6, -22.5, 181) in The Shallows.
- Stones are swapped by name from `ServerStorage.DeepMeshes.Rocks`; the generator is `~/Pictures/TheDeepIcons/deep25dec/gen.py`.
- Wall life is swapped by name from `ServerStorage.DeepMeshes.Wall` (`Plate1` lettuce, `Plate2` shelves, `Plate3` fan, `Barrel1/2` sponges); generator `~/Pictures/TheDeepIcons/props25dec/wall.py`. The shelves from before 25 Dec 17:00 are in `ServerStorage.OldProps_25Dec.OldShelfCorals`.

## Sea chart (25 Dec 2026)
The window at the ferry (`DistrictUI`, "Ferry") is a chart of the sea: The First Reef, The Lagoon and three **???** reefs in the fog. Picking a place shows what it needs. To add a reef: give one of the ??? entries in `PLACES` a name, a text and `sail = true`, and teach `ferry_go` in `Districts` the way.

## The Lagoon (Reef II), rebuilt 25 Dec 2026
- Cay centre (0, -713), about 86 x 52 studs, top at 10. Boardwalk along x = 0 from the ferry pier (z -678) to the lagoon pier (z -751). You arrive at `World.Reef2.Reef2Spawn` (0, -706).
- Lagoon centre (0, -840), sand floor at about -14, eleven patch reefs, reef wall at 95 to 120 studs from the centre, some of it above the water.
- Pieces that belong to it have the attribute `Lagoon` in `Ocean.ReefRocks`. The old ground is kept in `ServerStorage.OldProps_25Dec` (`OldCayTerrain_25Dec`, `OldLagoonTerrain_25Dec`).
