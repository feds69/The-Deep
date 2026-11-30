---
tags: [planning]
---
# Build Program: everything before Phase F
Back to [[00 The Deep - Home]] · [[Build Plan]] · Started 30 Nov 2026

Fedor (30 Nov): "implement all features before phase F, skip my review parts, one clear memorable aesthetic, make the game look proper and addictive, island 5× bigger. Use the vault to save usage."
Claude makes the "ask first" calls itself and posts a one-line plan before each part.

**House style:** "sea-worn pirate log with bioluminescent glow".
- Leather panels, brass rims, parchment and ink text, wax-red actions, cyan glow for anything alive or rare.
- Fonts: Fondamento (titles), Merriweather (text), Special Elite (numbers).
- One source of truth: `UITheme` (every window) + `UIAssets` (textures).

## Parts
1. ✅ Unified look (30 Nov, v112):
   - UITheme recoloured, so every window, event screen, toast and dialogue now uses leather/brass/wax and the new fonts.
   - HUDReef has leather capsules, brass rims and pirate fonts.
   - Shop/settings cards are leather. The tutorial note sits under windows.
   - Old looks kept: `UI_v1_Backup`, `UI_v2_Backup`, `archive/`.
2. ✅ Island 5× bigger (30 Nov, v114):
   - Land went from about 360 to 1,959 sampled cells. The new area is x −270…260, z −380…130; the reef side (+Z) stays open water.
   - Terrain: grass hills, shore rocks, 110 cloned palms, sandstone paths from the spawn to every district, and a signpost by the spawn.
   - District positions (all under `workspace.Island.Districts`):
     - Harbour Town (−175,−40): 7 houses, 2 stalls, a well, a west jetty
     - Shipwreck Cove (175,−120): a wreck, benches, and the **BattlePad** (`Feature=BattleLobby`)
     - Breeding Lab (172,40): 4 glowing tanks and the **BreedingDesk** (`Feature=Breeding`)
     - Crafting Workshop (−150,−210): workbench (`Feature=Crafting`) and cauldron (`Feature=Potions`)
     - Trading Plaza (0,−200): 8 closed tents and the **LeaderboardWall** (5 boards, `Leaderboard` attribute)
     - Boat Dock (0,−330): pier and **Ferry** (`Feature=BoatToReef2`)
     - SpinWheel (22,−78), `Feature=DailySpin`
   - Built with `ServerStorage.IslandKit` (hut, stall, barrel, crates, signpost, board, fence, path, wreck, tank, flatten).
   - Later features hook onto the `Feature` attributes.
   - Still to do: fill the Pod Sanctuary with pets (Part 8).
3. ☐ Balance pass (step 8)
4. ☐ Event scheduler + battle lobby + pot (step 9)
5. ☐ Battle modes: Harpoon FFA, Coral Rush (solo mining race), Reef Defence (2 teams) + pot payout (step 10)
6. ☐ Ranked: unlocks at Lv 10; Driftwood → Reef → Pearl → Abyss → Leviathan; reward road (step 11)
7. ☐ Breeding + Book pages II–V (80 species) (step 12)
8. ☐ Crafting, potions (air/speed/luck/XP) + coral pets (step 13)
9. ☐ Boat + Reef 2 + ??? map + trading plaza placeholder (step 14)
10. ☐ Daily spin + 15-min streak (step 15)
11. ☐ Friend boost +10/12/14% (step 16)
12. ☐ Five leaderboards (step 17)
13. ☐ Skins/pets/passes/packs in the Store. Fedor creates the real Robux products and pastes the IDs (step 18)
14. ☐ Full balance + multiplayer checklist (step 19)

## Resume notes (read this first in a new chat)
- Studio MCP is the main tool. The repo is at `the-deep` (local clone). Push is blocked until the Claude app has access to feds69/The-Deep.
- Image upload route: PNG → commit to `~/Pictures/TheDeepIcons/coral_photos/` → Blender PUTs it to a ForgeGUI signed upload → register → `artifact_publish` to Roblox (no credits).
- Exporting big scripts: return the JSON from execute_luau padded to ~88 KB so the tool output is saved to a file.
