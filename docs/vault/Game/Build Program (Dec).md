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
3. ◐ Balance pass (step 8): prices and rewards checked with numbers on 25 Dec, a timed run with real players is left
4. ✅ Event scheduler + battle lobby + pot (step 9), 25 Dec
5. ✅ Battle modes: Harpoon FFA, Coral Rush (solo mining race), Reef Defence (2 teams) + pot payout (step 10), 25 Dec
6. ✅ Ranked: unlocks at Lv 10; Driftwood → Reef → Pearl → Abyss → Leviathan; reward road (step 11), 25 Dec
7. ◐ Breeding + Book pages II–V (80 species) (step 12): page II with 30 hybrids done 25 Dec, pages III–V come with new reefs
8. ✅ Crafting, potions + coral pets (step 13), 25 Dec
9. ✅ Boat + Reef 2 + ??? map (step 14), 25 Dec
10. ✅ Daily spin + 15-min streak (step 15), 25 Dec
11. ✅ Friend boost +10/12/14% (step 16), 25 Dec
12. ✅ Five leaderboards (step 17), 25 Dec
13. ☐ Skins/pets/passes/packs in the Store. Fedor creates the real Robux products and pastes the IDs (step 18)
14. ☐ Full balance + multiplayer checklist (step 19)

## Resume notes (read this first in a new chat)
- Studio MCP is the main tool. The repo is at `the-deep` (local clone). Push is blocked until the Claude app has access to feds69/The-Deep.
- Image upload route: PNG → commit to `~/Pictures/TheDeepIcons/coral_photos/` → Blender PUTs it to a ForgeGUI signed upload → register → `artifact_publish` to Roblox (no credits).
- Exporting big scripts: return the JSON from execute_luau padded to ~88 KB so the tool output is saved to a file.

## 30 Nov evening — liveliness + working districts (Studio v118)
- Island Life: 8 villagers, waving flags, ferry bob, chimney smoke, jumping fish, district compass (IslandLife / IslandLifeClient).
- Districts.server + DistrictUI.client: Trading Ledger (two-player server-checked swaps), Breeding Lab (same-rarity pair → timed tank, 25% rarity up), Workbench (Net +10 bag, Air Valve +10 air, Book Lens +15% pearls), Cauldron potions (Pearl Tonic, Sage Draught, Deep Lung, 10 min), Daily Wheel (24h), Coral Rush at Shipwreck Cove (stand on pad, 60s, pot by pick tier; 1 player in Studio, 2 live), Ferry gate (Page I + Lv25, Reef II itself not built), live leaderboard wall (OrderedDataStore, server fallback).
- Save: every S_ attribute goes into data.ext in DeepSong_v1 (key unchanged).
- Visual pass (video principles, no Lighting): Precise fidelity on big meshes, per-building shades, darker see-through glass, grime bands, fill lights, sign lights, dust motes, flag glow.
- Lighting steps from the video (sky, atmosphere, bloom, shadow softness, sun time) skipped — rule since lifted by Fedor (30 Nov).
- Next: Blender prop pass (bevelled crates/barrels/bollards/rope posts as meshes), then Part 3 balance.
- Blender prop pass (done 30 Nov 17:25, Studio v119+): Crate (planks + bevelled frame + brace), Barrel (bulged staves + iron hoops), Bollard (iron), RopePost (post + rope coils + cap), all bevelled in Blender, FBX at ~/Pictures/TheDeepIcons/props, uploaded via Open Cloud. Asset IDs: Crate 86283341775249, Barrel 123921481323705, Bollard 116681256863058, RopePost 92071262621943. Kit in ServerStorage.PropKit (Root part = bottom-centre pivot). 85 blocky crates/barrels swapped; rope posts ring the Trading Plaza with gaps at the entrances.

## 30 Nov 17:30 — New direction (Fedor's 5 inspo photos: Sea of Thieves island, Subnautica glow tree, Dave the Diver reef + quest box, sunken colosseum) — Studio v123
- Lighting: SoT noon (Clock 14.2, lat 28, ShadowSoftness 0.12, light-blue Atmosphere, Bloom/SunRays/CC/DoF tuned), turquoise water. Old look backed up in ServerStorage.Lighting_Backup_Nov30.
- Blender → Open Cloud models (workspace.World): Spire 75675388198415 (6 placed), Pier 82369117866098 (north beach), Rowboat 90390089834353 (2), GlowTree 127785668770494 (pit floor by The Song), Colosseum 117828837638276 + RuinArch 136168968996917 + RuinColumn 129850852124623 (Sunken Ruins, east seabed ~ -78 at 300,100).
- Reef: 140 glowing plate-corals + 120 sea-pen clumps (World.ReefGlow).
- Orders.server + OrdersUI.client: 3 customer orders + Daily (streak up to +105%), Swap reroll every 10 min, deliver on the island. Saved in S_Orders.
- RuinRelics.server: 8 glowing chests in the ruins, 10 min per-chest cooldown, pearls by tier + 12% Rare / 4% Epic Reef Coral.
- Studio screen_capture timing out since the big models went in — visuals not yet eyeballed.

## 30 Nov 19:20 — Playable base pass (Studio v128)
- Removed: walking villagers (IslandLife), Orders system + tracker, compass tag. Tutorial note now small, bottom-right. Island billboards capped at 90 studs.
- Admin panel (Settings → Admin → Tools): Start Coral Rush, Give All Materials, Craft Every Upgrade, Brew Every Potion, Reset Crafts+Potions, Reset Daily Spin, Finish Breeding, Unlock Reef II Ferry, Teleport Reef II / Ruins / Island. (AdminTools → ServerStorage.AdminDistrict in Districts.)
- North pier flipped + moved so it runs off the beach with the hut at the sea end.
- Reef I: plateau widened (~x±210, z140–450) + 7 distributary canyons from the central drop, branching twice (21 channels). 253 new coral spots. Caps Shallows 70, Twilight 50.
- Reef II "The Lagoon": atoll at (0,-820): ring reef, cay with Blender palms + pier + spire, coral lagoon, blue hole to -130. New plain coral "Lagoon Coral" (plain_reef2, value 60, power 3) + all Reef Corals (30% special). 220 spots, cap 60. Ferry "Set sail" (Page I + Lv25) → fade + teleport; "Sail home" post on the cay.
- Blender: 3 palm models (curved ringed trunks, arched fronds) replaced all 135 palms. Textures baked in Blender for Sand/Rock/Grass/Wood/Stone (IDs in repo assets/textures/README.md), applied as MaterialVariant overrides.
- Playtested: materials, craft all, brew all, spin, breed + collect, brew, ferry to Reef II, Reef II corals spawning (60), Coral Rush via admin, ruins teleport — all OK.

## 1 Dec — Island v2 (place v146)
- **Villas v3**: ground floor 13 tall (≈15 stud clearance, no glitching over), full-length open stairwell with rails, climb tested (reaches floor 1). Assets in `assets/villas/README.md`. Workshop items + V7 counter moved off the stair line. v2 kept in `OldBuildings_Backup`.
- **Island**: near-circle with a slight bow at the dive pier, ≈330 radius, centre (-2,-214); +75% area. Everything spread ×1.32 about (-17,140) (north shore stays by Reef 1) and re-grounded. Old terrain backed up as `OldBuildings_Backup/Terrain_PreIsland2`.
- **Water**: `WaterZones.client` — emerald lagoon round the island, extra-clear over Reef 1, deep blue at Reef II.
- **Rocks** (Blender): 42 multicolour mossy boulders inland, 32 sharp basalt clumps on the shoreline. `RockKit2`.
- **Palms** (Blender): 5 styles (TallCurve, ShortBushy, Twin, BeachLean, Fan), 52 placed + 54 existing = 106 total; palms in water removed. `PalmKit5`.
- Scripts updated for the new layout: TRADE_POS follows Villa5, seagull centres, intro camera path.

**15:14 — Island v2 REVERTED by Fedor ("horrible").** Back to the original island shape, layout, water, palms and rocks (place v147). Kept: villas v3 (tall ceilings, open stairs) + trade ledger fix. Island v2 kits are still in ServerStorage (RockKit2, PalmKit5) if any part is wanted later.

## 2 Dec
- Island flattened: hills squashed to 45% above 1.5 studs (max ground 23→11), every object lowered with its ground. Backup: OldBuildings_Backup/Terrain_PreFlatten. Place v156.
- Concepts (Blender scene "Concepts", renders in ~/Pictures/TheDeepIcons/concepts): coral tunnel (16 tall = ~3x avatar, glowing orb lights, coral on walls+ceiling) and melted Coral Dome lore museum (34 radius, display cases + ancient coral centrepiece). Waiting on Fedor to choose.

**2 Dec 11:15** — Map +75% keeping the exact same shape/layout (scaled x1.32 about (-17,140); north shore + Reef 1 unchanged). Coral Dome (image 10 style) placed at (-70,-225) near the middle, door facing spawn, "Coral Archive" prompt. Two coral tunnels (image 7 style, 17 tall, floor y=-20): Boat Dock (60,-470) -> Dive Pier beach (60,55), and Harbour Town (-210,-30) -> Trading Plaza (-70,-410). Walk-through tested. Place v160. Details: assets/coral/README.md.

## 2 Dec — Start of game (designing with Fedor, one question at a time)
- Loading: THE DEEP title restyled in villa coral colours (peach→salmon→pink fill, deep teal outline, cyan shadow) + pearl loading bar; replaces Roblox default (ReplicatedFirst.LoadingScreen).
- Spawn: Welcome Reef — coral platform same size/style as the Coral Dome (66 across), alone in open sea at (-2600,-214), island out of sight. Island flyover removed. Place v161.
- Next: design the introduction that happens on the platform.
- Intro (Fedor 13:20): no NPCs. Frozen ~4.5s facing the horizon → island bursts up out of the sea with big spray (client-side 1:5 copy ReplicatedStorage.IslandProxy, 260 studs away = looks like the real island ~1300 away) → "BE THE BEST. / MINE THE BEST. / CREATE THE BEST." pops line by line (coral prefix, gold BEST with moving rainbow glow, Adopt-Me-style) + narrator TTS voice. Script: IslandRise.client. Old Leilani tutorial note hidden on the reef. Place v162.
- 15:45 Fedor: no voice (TTS removed), text 1.4x scale lower on screen; after the text a white flash and the player is moved straight to the main island spawn (IntroSpawn.server + IntroFinished remote); island is the respawn point after that. Place v168.
- 15:52 Fedor: after the words, 0.5 s then the player is placed underwater by the Starter Coral (Pebble Brain, sand below the dive pier, z=168) with the Coral Pick equipped; can mine at once. On the 2nd hit a "WATCH YOUR OXYGEN!" callout + bouncing arrow + pulsing ring point at the air gauge (FirstDive.client). Old Leilani tutorial note hidden after the intro. Island spawn is still the respawn. Place v170.
- 15:58 Fedor: die underwater → respawn beside the Starter Coral with the pick (CoralSpawn). New gadget every player has: AIR LIFT (Blender model from his reference image: orange puffy caps, chrome + glass body, cyan rings). Button next to tool slot / key F, underwater only: 2 s inflate then dragged up by the raised right arm, 8→55 studs/s (+12/s per second), pop at the surface, 6 s cooldown. Tested: 150 m in ~6.5 s. Place v171. See assets/gadget/README.md.

## 2 Dec — Main dock + lift (done)
- New main dock (Blender, asset 99433936996594) in Workspace.Island.MainDock: main straight 30 wide (2.5x), 92 long; side dead-end paths with 3 rowboats; lamps.
- Exit: glass lift tube on the LEFT at the end. Swim up, press E → rides up and launches you onto the dock, landing standing.
- Entry: flip-dive on the RIGHT, press E only (standing on it no longer auto-dives).
- Ladder removed (old pier backed up in ServerStorage.OldBuildings_Backup). Tutorial now points at MainDock.DiveEntrance.

## 2 Dec — Dock v2 (detailed planks) + launch lift
- Dock re-planked in Blender (asset 128420038717403): individual boards with gaps, staggered joints, nail heads, joists, stringers, rim boards on every path. Old meshes in ServerStorage.OldBuildings_Backup.MainDock_v1_Meshes.
- Lift tube cut to half height above the deck (6 studs). Press E in water → shoot up the tube in 0.4 s → real parabola peaking 2 character heights above the tube top → land on feet on the main path.
- Ladder under the dive board removed.

## 2 Dec — Reef pit caves
- Kept the rectangular reef pit (x -45..45, z 171..297, floor -262). Walls repainted in layered blue slate/rock/basalt bands.
- Light beams in the pit removed (moved to ServerStorage.OldBuildings_Backup.PitLightRays_Removed).
- 9 new random cave systems off the pit walls (entrances listed in Ocean.PitCaves), each branching up to 2 levels, all swimmable (tested: swam 55 studs in).
- Corals/spots untouched (no tunnel touches a coral spot). Terrain backup: ServerStorage.OldBuildings_Backup.Terrain_PrePitCaves.
- Concepts made in Figma ("The Deep – Reef Base Concepts") + Blender.

## 2 Dec — Pit rim (design A, sandstone) + cleanup
- Blue orb (TheSong halo/core + beam) removed → backup. 2/3 of cave glow rocks removed (ReefGlow_Thinned backup).
- New pit caves: 24 glow rocks (World.PitCaveGlow), 14 coral spots (Zone PitCaves, always stocked, Glow Caves species).
- Dive board rebuilt (MainDock.DiveBoard); planked deck around the lift tube (MainDock.LiftDeck).
- Pit rim: dark-beige sandstone ledges, 2 corner arches (kept below the water surface), pebble trails. Blender asset 122310438377375 → Ocean.PitRim.

## 4 Dec – Villa shops
- New walk-up villa shops (no shopkeepers): Trade (replaced Villa 7, Harbour Town), Breed Coral (replaced Villa 2 at Breeding Lab), Gear (replaced Palm Shack), Sell (replaced Clam Shop).
- Each has a coloured glow box to stand in + glowing floating name. Selling / Gear / Trade / Breed all tested in Play.
- Trading Plaza villa (Villa 5) + Trading Ledger removed. Finn & Leilani removed. All in ServerStorage.OldBuildings_Backup.ShopSwap_Dec4.
- "Mine Here" blue glow zone over the reef pit.
- Map planner page made (top-down island layout, drag to plan).
- Saved v206, committed to GitHub.

## Gear Shop window (E on Gear pad) — done, place v241
- Pressing E on the purple Gear pad opens GearShopUI: navy + purple lattice, same rarity rings / I–V / ★ rank tags as the shop wall.
- Tabs: Pickaxes, Goggles, Bags, Air Lifts (coming soon). Live spinning 3D model per card, stat, price, BUY / NEED MORE / EQUIP / EQUIPPED / GET (Robux → Store).
- Abyssal Helmet shows both styles (A and II). Close with X, Esc or clicking outside.
- Repo commit 2ad0f7b.

## Dec 10–15: Sell window, pearl wall, economy "go"
- Sell window (E on Sell pad): coral list with -/+ (hold speeds up), type amount, SELL, ADD TO DEX, SELL ALL, "Are you sure?". Fixed bug: Book coral wasn't sellable.
- Shared pearl icon (ReplicatedStorage.PearlIcon) on HUD counter, Gear Shop, Sell window. Big numbers shortened (5K, 1.15M).
- Sell shop back wall: 535 glowing rainbow pearls (PearlWall + PearlWallClient shimmer). Old coral sticks hidden. Blender coral clusters either side of the Sell pad.
- Spreadsheet applied (Dec 15): pick powers 1/10/100/250/500, Trident 1000; pick prices 0/5K/100K/3M/40M; coral sell 800/5K/75K/1.15M/5M; coral HP 5/100/1500/4250/10000; one rarity per zone; goggles 7.5K/150K/4M; Abyssal Helmet 80M pearls or 349 R$; bags 5K/60K/800K/10M. Reef Epic moved to Glow Caves (shark condition dropped).
- Golden Coral rewards, Districts/RuinRelics tiers and Coral Book pick names updated to new powers.
- Still at old scale: Districts crafting/potion pearl costs, lucky-draw prizes, relic pearls.

## 22 Dec: redesign round 2 (design only, NOT in the game)
- Canvas "The Deep redesign" updated: modelled Blender signs (Sansita Swashed lettering, `Game/signs/signs.py`), modelled menu icons (`Game/signs/icons.py`), solid rarity colours, brighter Sell pearls.
- Waiting for Fedor to pick what to push. The game is still v260.

## 22 Dec - redesign pushed to Studio, new intro film
- Saved in Studio, NOT published. Old scripts kept in `ServerStorage.PreRedesign_22Dec`.
- New look pushed: shops, pads, pearl wall, gear wall, HUD and menus (`ReplicatedStorage.DeepUI` holds the shared style). Signs pinned, no style picked.
- Intro is now a film (`StarterPlayerScripts.IslandRise`): calm sea, glow below, breach, water pouring off, real island + title + Play. Skip button from 1.6 s. Shot times are at the top of the script (`CUT_B` to `CUT_E`).
- Loading screen restyled to match. Game music waits until the film ends.
- Logic tested with no errors. STILL TO DO: look at the film on screen (Studio window was hidden), check Settings/Trade/Breed windows, buying and selling by click, copy scripts to GitHub.

## 22 Dec (later) - three video tips applied
Saved in Studio, NOT published. Originals in `ServerStorage.PreSpawnTest_22Dec`.
- Spawn test (3 blind Sonnet players a round, 3 rounds, no arrows or text): all three now pick the right first move at both starts.
  - Island: player and camera face the sea (`IntroSpawn`, `SpawnView`), boardwalk + pearl arch in `Island.DiveWay`, chest moved beside the pad, `GearPreview` box removed from the sky.
  - Underwater: less dark (`Underwater` stops), first coral is orange with lead corals and lights (`Ocean.FirstCoralLight`), no other coral within 34 studs of the ledge (`CoralSpawner`), loose `ReefGlow` discs removed.
  - Still said by the players: the arch does not say "dive here" by itself; after the first coral there is no clear next place.
- Sounds: `ReplicatedStorage.UISound` + `UISoundClient` (hover, press, open, close, success, fail). Success only after the server says yes. Settings > Sound Effects mutes them.
- UI v3 design (not pushed): `ReplicatedStorage.ReefKit`. Rules: colours from our shops, dark copy under buttons, same outline on every item, squint test.

## 23 Dec - island clean-up and new Golden Coral arena
Saved in Studio, NOT published. Place version 294 is the full copy from before; old arena also in `ServerStorage.PreArena_23Dec`.
- Island: 116 loose objects were floating or buried, now 0. Cove battle pad and benches back above the sand, harbour jetty rebuilt level.
- Arena (`Workspace.Arena.Look` + terrain): floating rock islands, Golden Coral statue in the middle (decoration only, not mineable), plank bridges, columns, waterfalls. Old platforms are invisible floors, layout unchanged.
- Solo test battle passed: pull-in, all four routes, payout, return. Not tested with two real players.
- Seen in the test: arena timer sits behind the tutorial card and off centre; harpoon text overlaps the tool slot. Fix with the new menus.
- Waiting for a yes: UI v3 (Gear shop, Coral Book). After that: water, underwater rocks and coral, pickaxes.

## 24 Dec - New menus pushed (UI v3)
- Fedor approved the UI v3 pictures ("this ui will do for now push").
- **ReefKit** is now the live look. Windows: `K.win(id, guiName, title, colour, w, h, build)`, opened with `K.open(id)` or `RS.OpenWindow`. One window open at a time.
- Rebuilt: GearShopUI, SellShopUI, CoralBook, HUDReef (main screen), ToolSlot, EventUI (arena), Air Lift button. New: `MenusUI` (Bag, Store, Settings) and `BreedTradeUI` (Breed, Trade).
- `HUD` now only holds the Admin window. `DistrictUI` keeps crafting, potions, wheel, ferry, Coral Rush and the trade invite.
- Items in menus are the real models (GearModels, CoralTemplates), so new models show up by themselves. Flat icons that do NOT update: Store passes, harpoon, air, heart.
- Fixed an old bug: breeding never worked, because the server looked for a BreedingDesk that was removed. It now uses the Breed shop pad (`Districts`).
- The tutorial card hides during arena battles.
- Backup of the old scripts: `ServerStorage.PreMenus_24Dec`.
- Clicked through and working: Bag, Book, Store, Settings, Gear (buy + refused), Sell. Breeding tested on the server. Trade window only seen with made-up offers.
- **Still to check:** arena screen, dive screen and Air Lift button by eye; a real two-player trade; a phone-size screen.
- **Still old look:** crafting, potions, wheel, ferry, pop-ups, tutorial cards, Coral Rush. Design and show first.

### 24 Dec (afternoon) - menu checks finished
- Seen working on a computer: dive screen, low-air warning, Air Lift button, Breed (growing + collect), a full solo arena battle.
- Fixed: arena screen sat too far right and low (EventUI root was not resized after scaling), hint over the health bar, Air Lift button showing in battles, level-up pop-up over the winner card, long prize numbers.
- Phones: air bar moved clear of the tool slot, level card moved off the jump button. **Not seen on a real phone yet**; text in the big windows may be small there.
- To decide: the Golden Coral can appear deeper than a beginner's depth barrier lets them go (seen at about 119 m or deeper; first barrier is 40 m).

## 24 Dec - New water pushed (step 2)
- Fedor approved ("push water"). The arch with the hanging pearl is gone; it was a dive marker that didn't read as one.
- `ReplicatedStorage.SeaLook` (started by `SeaLookClient`): foam round the whole island, glowing shallows, sun glints, flat horizon. Water and haze colours are set on Terrain and Lighting.Atmosphere.
- The coastline is baked into `SeaLook.Coast`. **If the island's shape changes, trace it again.**
- Phones and Low graphics get one thin foam line per wave and only draw foam nearby. Measured in Studio on Fedor's Mac: about 3 ms full, 1.3 ms light.
- During the opening film the water is cloudier (0.7) to hide the film island's blocky underside.
- Dock lamps switch on up to a minute after joining. That was already the case, not caused by the water.
- Backup: `ServerStorage.PreWater_24Dec` (old foam script, arch, old atmosphere, old water values as attributes).
- From very high up (title screen) the sea still has a visible end.
- To do in step 3: a smaller, clearer "dive here" marker. Still not tested on a real phone.

## 24 Dec - Front screen and film island (PROPOSAL, waiting for Fedor's yes)
- Everything is switched off in `ServerStorage.Dev_Intro`; the live film is unchanged.
- `IslandRise_New`: new THE DEEP title (white above a rocking waterline, sea below), menu-style PLAY and Skip buttons, no black bars on the title, low title camera.
- `IslandProxyNew`: film island rebuilt from the real island (smooth ground, rock base, current buildings). `GroundBuilder` rebuilds the ground if the island changes. The old copy was ~3,800 flat bricks and the old buildings.
- `SeaLook_NewSource`: horizon strip off until Play is pressed (it drew over the rock tower on the title).
- To push: back up `IslandRise`, `IslandProxy`, `SeaLook`; swap in the new ones; rename the proxy; test; save.

## 24 Dec - Island look (3 designs, waiting for Fedor to choose)
- Fedor didn't like the front-screen proposal; wants the island based on three painted-sky beach pictures, with better water. `Dev_Intro` stays switched off.
- Blender scenes on the real coastline, in `Game/blender/` (`kit.py`, `d1-d3.py`, `island designs.blend`, renders in `out/`):
  1. Lagoon village: thatched huts, lots of trees, blue mountains, turquoise water with reef patches.
  2. White bay: current shops, white sand, green hills behind, deep blue sea.
  3. Big sky: current shops, very blue sky, huge clouds, water fading into the sand.
- Nothing is in the game yet. After he picks: show it in-game first, then push.

## 24 Dec - Island ground and plants (PROPOSAL, built in-game, switched off, waiting for a yes)
- Fedor on the Blender designs: no detail, keep the current island and shops, improve the ground you walk on.
- Everything is in `ServerStorage.Dev_Island`: `IslandPlants` (palms, ferns, broad leaves, shrubs, dune grass, boulders, shells, flecks, dry leaves), `Kit` (one of each piece), `Plants` (builds them), `NewLook` / `OldLook` (sand colour, sand texture override, clouds).
- Shops, buildings, paths and coral are not touched. New pieces have no collision. Placement kept clear of shops and paths.
- To push: `IslandPlants` into workspace.Island; back up and remove `NewPalms` and `Decor.BeachGrass`; apply `NewLook`; make a lighter phone version; test; save. The sand colour is one setting for all sand, so check the sea floor too.
- Checked: 60 fps on his Mac, no client errors. Phone not tested.
- Roblox's material generator is failing (error in its own code), so no custom sand texture.

## 24 Dec - Island ground and plants PUSHED
- Fedor said push. Live in `workspace.Island.IslandPlants` (111 palms, plants, rocks, shells). New sand colour (Roblox's own sand texture) and fuller clouds.
- `StarterPlayerScripts.IslandPlantsClient`: full plants near the camera, simple copies (`ReplicatedStorage.IslandPlantsLow`) past ~100 studs. Phones / Low graphics: simple copies everywhere, about half the small plants, small ones hidden past 170 studs, no plant shadows.
- Palms moved off the shop signs, "Mine Here" and the leaderboards (as seen from spawn, dock and paths).
- Measured from the dock: 4.5M triangles full, 3.1M light, 2.5M light with no plants at all. 60 fps on his Mac, no script errors.
- The island was already heavy before the plants (that 2.5M). Worth trimming before publishing for phones.
- Mining pit unchanged; the flat sea bed round its rim is paler.
- Backup: `ServerStorage.PreIsland_24Dec` (old palms, old beach grass, old sand and cloud values as attributes). Builders kept in `Dev_Island`.
- The rising island in the opening film is still the OLD copy. New front screen and film island still switched off in `Dev_Intro`; its `IslandProxyNew` was made before these plants, so rebuild it if approved.
- Not tested: a real phone.

## 24 Dec - Front screen, second round (PROPOSAL, waiting for Fedor to pick 1, 2 or 3)
- Film island rebuilt from the new island (white sand, new palms and plants): `ServerStorage.Dev_Intro.IslandProxyNew`. Film: smaller sun (6, back to 14 afterwards), less mist. Low title camera.
- Titles shown: 1 Waterline (built into `IslandRise_New`, coral PLAY), 2 Clean (white, upper left, white Play lower left), 3 Sinking (small THE, DEEP stepping down and getting darker, gold PLAY). 2 and 3 were only drawn over the film for the pictures, so the chosen one still has to be built in.
- Live film unchanged.
- To push: back up `IslandRise`, `IslandProxy`, `SeaLook`; build the chosen title; swap in; use `SeaLook_NewSource`; test first-time and returning player, plus a small phone-size screen.

## 24 Dec - Front screen and film PUSHED (title 1, Waterline)
- Fedor: "push 1 but keep 3 just in case". Live: `IslandRise` (new title, coral PLAY, menu-style Skip, low title camera, smaller film sun, less mist), `ReplicatedStorage.IslandProxy` (film island made from the new island), `SeaLook` (horizon strip off until the film ends).
- **Title 3 (Sinking) is kept** in `ServerStorage.Dev_Intro.Title3_Sinking`, with notes on how to swap it in. Picture: "Title 3 - Sinking.jpg" (sent in chat).
- If the island changes a lot, rebuild the film copy with `Dev_Intro.GroundBuilder`.
- Backup: `ServerStorage.PreFilm_24Dec` (old `IslandRise`, `IslandProxy`, `SeaLook`).
- Checked: new player into the first dive, returning player onto the island, 60 fps on his Mac, no script errors, layout at 844x390. Not tested on a real phone.
- For step 3 (underwater): new players start at the first coral at 111 m, which the depth panel calls Deep Trench, while beginners are pushed back at 40 m. Ask Fedor about moving the first coral to the Shallows.

## 24 Dec - Underwater, step 3 (IN PROGRESS, built but NOT SEEN YET, switched off)
- Fedor: "underwater move it" = design the underwater and move the first coral to the Shallows.
- `ServerStorage.Dev_Reef`: `ReefRocks` (723 rock shelves under corals that had nothing beneath them, 109 boulders, 210 plate growths, 37 barrel sponges), `LedgeRocks`, `DiveMarker` (float line and flag buoy), `Underwater_New` (true colours, blue distance haze, hides the glowing square from below), `ReefLife` (sunbeams, 7 schools of fish), `Kit`, `OldLook`, `Switch`.
- `require(Dev_Reef.Switch)(true / false)` turns the whole design on or off in Edit for a test. Old values are in `OldLook`.
- First coral ledge: old (-12,-113,180), new (-6,-22.5,181). Tested: new players start at 21 m, no script errors. The tutorial steps read as fine for it but were not played through.
- Studio's window stopped drawing, so there are no pictures yet. Next: look at it, fix it, measure speed, send now/new pictures. "Now" pictures are taken.
- After that: the coral models close up, and what shows new players where to go next.

## 25 Dec - Full game overhaul sprint, part 1 (LIVE in the place, saved, NOT published)
Fedor's sprint file gave the go-ahead to build and push inside the game without asking at each step. Publishing, Robux prices and save data stay off limits.
**Backup of every script before the sprint: `ServerStorage.PreSprint_25Dec`** (each copy has a `Path` attribute).

Bugs fixed
- **Save wipe:** a failed load used to count as a new player and overwrite the real save. New `ServerScriptService.SaveStore` retries, refuses to carry on with an empty save, locks a save to one server, and keeps unknown fields. Same key and format (`DeepSong_v1`), plus `lock` and `receipts`.
- **Trading** crashed as soon as a second player was there (since 4 Dec, `TRADE_POS` was gone). Now uses the Trade shop pad.
- Broken numbers (NaN) from a cheater could corrupt pearls in trades and sales. Now cleaned.
- Robux purchases are only confirmed once they are in the save, and can't be granted twice.
- Reef II only grew Lagoon Coral worth 60 pearls. Now Reef Coral of all five colours.
- Golden Coral rose too deep for beginners about 39 times out of 40. Now 60% rise above 40 m. New warning 45 s before.
- Shark could hunt from 30 m. Now only below 104 m, as the zone text says.
- Ruin chests reset their timer when you rejoined. Now saved.
- Camera shake switch didn't affect mining. Settings were forgotten every visit. Both fixed (`SaveSettings`).
- The depth barrier could push new players off the first coral.

Economy
- `ReplicatedStorage.Economy`: every growing reward and cost is in minutes of mining. Titles, wheel, Coral Rush, relics, potions, crafting, goals and the Golden Coral all use it.
- Wheel no longer gives Rare or Epic coral to brand new players.

New
- **Goals window (J)**: daily 15 minutes with a streak, next gear to save for, 10 lifetime goals with steps, event timers. `GoalConfig`, `Goals`, `GoalsUI`.
- **Friend boost** +10 / 12 / 14% on sales (`FriendBoost`).
- Hold the mouse to keep mining; a mining button on touch screens.

Interface (all ReefKit now)
- New: Workbench, Cauldron, Daily wheel, Ferry, Coral Rush, trade invites, Goals, Admin, loading screen, toasts, prompts, level banners, tutorial card, coral target card, leaderboard wall.
- `HUDReef` v4 has separate layouts for computer, tablet and phone. Big windows get shorter on phones (`W.cut`), so everything is about a third bigger there.
- Test a screen size: set the ReplicatedStorage attributes `TestView` (Vector2) and `TestTouch` (true) while playing.

Speed
- Shark and seagulls are drawn on each player's device (`SeaCreatures`). Small parts cast no shadow, the arena's decoration only exists during a battle, and the island is taken away while you're deep (`SceneryClient`).

Checked: static checker clean, save code against a fake database (13 cases), trade code with two stand-in players (15), shop, selling, crafting, wheel, goals, tutorial from first coral to the Gear shop, arena round, 15 windows at computer and phone size by measurement.
**Not checked yet:** nothing in this part has been SEEN. Studio's window was hidden the whole time. Look at every screen first. Also not tested: a real phone, a real two-player trade, saving on live servers, sound.

## 25 Dec - Full game overhaul sprint, part 2 (LIVE in the place, saved as version 368, NOT published)
Studio's window came back on screen a few times, so this part has been checked with real pictures.

Underwater (step 3 of the design list, now ON)
- First pictures showed the first coral drowned in white light. The six lamps there (made for 111 m) are gone; one soft lamp stays.
- New rocks modelled in Blender: five chunky reef stones and one ledge for the first coral (746 stones swapped, 264 to 1,000 triangles each). The old ones looked chipped where they crossed.
- `Underwater_New` rewritten: colour, sunlight, sky light and haze all follow the depth. Edit the `LOOK` table at the top. To try colours while the game runs, set its attribute `Try` to `{"25": {"to": 160, "fog": [60, 180, 215]}}` (Studio only).
- 676 of the 1,700 coral spots are blocked because the new rocks cover them (attribute `Blocked` in `ServerStorage.CoralSpots`).
- Old look: `require(ServerStorage.Dev_Reef.Switch)(false)`, then clear the `Blocked` attributes.

Island
- All 1,270 plants are now single light meshes from Blender, same look: 10.3 million triangles became 0.93 million. The film island uses them too. Old ones: `ServerStorage.PreMeshPlants_25Dec`, `PreMeshProxy_25Dec`.
- New map sign by the spawn: a drawn chart of the real island, five numbered steps for new divers, a "You are here" pin. Old one: `ServerStorage.OldIslandMap_25Dec`.
- Every sign on the island now uses the menus' font (Montserrat). Four older fonts are gone. The shop signs are untouched (still pinned).
- Coral gardens, pearl wall and gear display are only there when you are close enough to see them (`SceneryClient`).
- The last texts that named Finn or Leilani are reworded.

Bugs fixed
- **Harpoons went through people** when they hit goggles, a tank or a held tool. Found with the first real two-player test.
- The first tutorial card cut its text off. All 14 windows, the HUD and the tutorial were then checked with Roblox's own "does the text fit" test at computer, phone and tablet size.
- The zone name no longer appears on top of the tutorial card.
- The Air Lift could hang under a rock or in a cave.
- The two leaderboards by the spawn were empty since they were built.
- Players in the tutorial could be pulled into a battle.

Tests that are new
- **Two real players** (three extra Studio windows): asking, accepting, offering, changing an offer, both ready, cancelling; then a Golden Coral battle from countdown to prizes. All correct. Run it again with `require(ServerStorage.Dev_TwoPlayers.Run:Clone())()` in Edit.
- Tutorial from the first coral to the surface on the new ledge.

Blender files and pictures: `~/Pictures/TheDeepIcons/deep25dec/` (`gen.py` builds every plant and stone). Asset ids: [[Asset IDs]].

Still not checked: a real phone or tablet, saving on live servers, sounds, a controller, the three deepest zones in the new light.

## 25 Dec - Full game overhaul sprint, part 3 (LIVE in the place, saved as version 405, NOT published)
Everything below was looked at in a running test with real pictures, real mouse and real keys, unless it says otherwise.

Bugs fixed
- **"Press E" cards vanished for good after your first respawn.** They sat in a folder Roblox empties at every respawn. Now each card is a `PromptCard` directly in PlayerGui.
- **The pick stayed in the backpack after a respawn**, so clicking a coral did nothing until you pressed 1. It now comes out when you dive, or when you click under water with empty hands. If you put it away yourself it stays away.
- **Reef II's island was half gone** (a trench had been cut through it) and the ferry dropped you in the sea. Rebuilt, see below.
- Five of the six picks looked like the starter pick in your hand, and goggles and bags never showed on the diver.
- Abyssal Helmet I and II were the same item. Now you pick one (`S_Helmet` 1 or 2, saved).
- Standing on the Coral Rush pad without playing paid pearls. Now it pays nothing.
- Buying gear, breeding and trading rebuilt every picture on each click, so they blinked. Pictures stay now, only labels and buttons change (also in the Bag).
- Corals at the Bottom and in the Lagoon washed the picture out with their own light. Dimmed in `CoralSpawner`.
- A 40-stud blue lamp over the reef (`Ocean.MineHere`) bleached divers near the surface. 3 to 0.6.
- The arena no longer flashes the respawn on the way home (`ArenaVeil`).
- **A draw in the arena paid the first diver less than the second.** When the last two knock each other out, both now get the second prize and read "It's a draw".
- "Knocked out" covered the result card. Now it goes first and the card follows. The card also tells everyone what they won, not only the winner.
- Messages covered cards and prices while a window was open. They now drop into the empty middle of the window's header.
- A trade invite stayed on the screen after the trade had opened.
- Right after the film the menu buttons could be empty for a moment. The loading screen now fetches their models and pictures while the title and the film play.
- Your own title no longer floats over your head on your own screen (it covered signs and messages). Everyone else still sees it.

New looks (Blender)
- **Gear on the diver:** `ReplicatedStorage.GearFit` says how every pick, goggle, helmet and bag sits; `ServerScriptService.WornGear` puts it on. Same models as the shop.
- **Island props:** daily wheel (whirls when anyone spins), workbench, cauldron, potion shelf, Coral Book stand, Shipwreck Cove with a wreck you can walk on, Coral Rush stage, ferry and pier, path boards, sail flags and real triangular bunting. District signs now stand on tall posts above the path.
- **Six kinds of reef fish** in thirteen schools. They swim away from the diver (`ReefLife`). The same fish jump off the shore.
- **Reef walls:** sea fans, shelf coral, lettuce coral and sponges replaced 247 flat discs. The shelf coral was modelled twice: the first one looked like loose slates from the front, the final one grows out of one body.
- **The Lagoon (Reef II):** sandy island with palms, a boardwalk between two piers, its own ferry, a pale sand floor with eleven patch reefs, and an uneven reef wall round it. 220 coral places put back on the new ground, none higher than 8 studs under the surface.

Tested in this part
- The whole tutorial with real clicks and keys, from Play to the Gear shop.
- Ferry: E on the boat, Set sail, land on the boardwalk, walk to the pier, E to sail home. Walking up and down both piers.
- Wheel, buying a pick and the helmet, breeding, mining in the Lagoon, Coral Rush alone, arena and the way home.
- **Two players again** (`Dev_TwoPlayers`, now with more checks): trade with changed offers and a cancel, invite card, a Golden Coral battle with two hits and a winner, a second battle that ends in a draw, Coral Rush from the pad to the results. All correct, no script errors.
- Bag: choosing a coral, selling one, the Gear tab, adding to the Coral Book. Breeding from choosing the pair to collecting the new coral.
- Not tested: saving on live servers, sounds, a controller, a real phone or tablet, more than two players.

How to look at the running game: `ServerStorage.Dev_Stage`. Move it to ServerScriptService, then in Edit run `StudioTestService:ExecuteMultiplayerTestAsync(1, {stage = 600})`. `Dev_TestHelp` gives the client a `TestHelp` remote (goto, give, own, pearls, attr, player, solo). Move Dev_Stage back to ServerStorage before saving.

Old versions, all in `ServerStorage`: `OldProps_25Dec` (props, old cay, bunting, wall discs, lagoon floor), `OldGearLooks_25Dec`, `PreSprint_25Dec` (every script from before the sprint).

Blender files and pictures: `~/Pictures/TheDeepIcons/props25dec/` (`kit.py`, `props.py`, `cove.py`, `fish.py`, `wall.py`).

## 25 Dec - Full game overhaul sprint, part 4: the open roadmap steps (LIVE in the place, saved as version 432, NOT published)
Build Plan steps 9 to 14 are done. Scripts from before this part: `ServerStorage.PreBattle_25Dec`.

New
- **[[Battle]]:** an invite with Join and No, a giant clam as the pot, three short games (Coral Rush, Harpoon Hunt, Reef Defence), the pot shared by place. Alone you play for medals.
- **[[Ranked]]:** queue from anywhere, knock-out matches for 2 to 6 divers, five ranks with their own badges, a reward road with 13 steps.
- **[[Coral Pets]]:** Life Potion at the Cauldron, 20 pets on four new creatures (crab, turtle, slug, octopus). They follow on land and under water.
- **[[Breeding & Hybrids]]:** two different corals always give their hybrid, 30 of them on page II of the [[Coral Book]]. A Random partner costs half, and 4 in 10 come to nothing.
- **Sea chart** at the ferry with three ??? reefs ([[Reef & Ocean]]).
- One calendar starts the Golden Coral, the Battle and the Night Tide. The Goals window shows all four timers.
- Admin > Tools: Battle, 100 trophies.

Decisions Claude made (easy to change)
- The **game** fills the pot. Players never stake their own coral.
- Trophies: +30 and -12 with two divers, and you never drop out of a rank. A match that is over in under 45 seconds pays less.
- Pets give small bonuses (+4% to +20% pearls and so on), 1 pet from the start, 2 from level 15, 3 from level 30.
- Hybrids are worth 3 times a coral of their rarity. The full page pays 30 minutes of income.
- The hybrids are **stand-ins** put together from the first reef's corals (`ServerStorage.HybridMaker`), because corals are designed one at a time with Fedor.

Fixed on the way
- Four palms in the arena stood between the camera and the diver at the start of a round. Moved.
- On tablets the menu buttons covered the goal bar, and the event cards covered the level. Both have their own place now, whatever the screen size.
- On phones the red number on Goals was half under the next button.
- Pictures of tall corals were cut off at the bottom of their card.
- The words over the Coral Rush pad showed through the score card.
- "a Epic", "a Uncommon", "a Abyss Pick" in five messages. A loading tip that said "every 15 minutes".

Tested with real clicks and keys, and looked at in pictures
- One player: a whole battle alone, waking a pet, breeding before and after page 1, a random partner that came to nothing (the ones that worked were checked by direct calls), Add to Book, a full page II with its reward.
- The new windows at computer and phone size, the HUD and the battle card at tablet size too. Phone and tablet are simulated.
- Two players (`Dev_TwoPlayers`): trade, Golden Coral, a draw, Coral Rush, a battle with knock-outs, falling, Reset and a diver who leaves in the middle, a ranked match, the reward road. No script errors.
- Prices and rewards in minutes of income, for all five picks ([[Economy & Shop]]).

Not tested: saving on a live server, sounds, a controller, a real phone or tablet, more than two divers, a timed run of the whole of page 1.

Next
1. Fedor publishes and plays it with his friend: saving, sounds, a real phone.
2. The Robux ids for the Store (step 18). The Pearl Pouch and Pearl Chest (1,000 and 10,000 pearls) are far too small for today's prices.
3. Page-1 corals, one at a time (step 20). Pets, hybrids, menus and the pot pick up a new coral model by themselves (hybrids after running `HybridMaker` once).
4. Reef 3: its own corals, page III, and its name on the sea chart.

Blender files: `~/Pictures/TheDeepIcons/pets25dec/` (`pets.py`, `badges.py`).

## 26 Dec - Speed (LIVE in the place, saved as version 441, NOT published)
Fedor said the game felt a little laggy. It was the game as well as his laptop: on the island and in the shallows the graphics card was asked for more than one frame's worth of work. Deep water and the Lagoon were fine.

Measured on Fedor's MacBook Air in Studio, same views, quality Automatic (16.7 ms is the budget for 60 fps; triangles in millions)

| View | Graphics card before | after | Triangles before | after | Shadow triangles before | after |
|---|---|---|---|---|---|---|
| Spawn | 21.3 ms | 17.3 | 2.50 | 2.15 | 3.31 | 1.40 |
| Plaza | 18.6 ms | 11.7 | 1.87 | 1.37 | 3.61 | 1.30 |
| Dock, looking at the island | 27.1 ms (50 fps) | 19.2 (60 fps) | 4.71 | 3.72 | 4.05 | 0.80 |
| Breeding Lab | 19.3 ms | 15.1 | 4.07 | 3.16 | 3.72 | 0.82 |
| Shallows | 17.7 ms | 14.0 | 3.55 | 2.68 | 3.36 | 1.00 |

What changed
- **Lighter coral on the villas, shops, tunnels and the Coral Dome**, palm trunks and two reef stones: 186 meshes with a third to a half of the triangles, same outline and size. Walls, frames and stone are untouched. The shops' solid parts are still the old meshes, now invisible, with a `_look` part on top, so walking into walls feels the same.
- `SceneryClient`: coral, plants and small things cast a shadow only within 120 studs (60 on phones). Walls, roofs and docks always do. The pearl wall and gear wall are drawn from 150 studs, the coral gardens from 240.
- `SceneryClient` also watches the frame rate. Below 48 fps for 6 seconds, those distances shrink (down to 65%), and grow back after a long good spell. Player attribute `Tight`.
- `SeaLook`: foam behind you rests, and far foam is one layer. `IslandFX`: the fountain only turns when you can see it. `PickClient`: looks for a coral 20 times a second, not every frame.

Checked: a flight over the island and down to the Bottom and back (58.5 fps on average, 1 frame in 1,744 over 45 ms), pictures of the shops, dock and shallows, mining, selling, fountain. No script errors. Not checked: a real phone, a live server, and the opening film was not watched again with the lighter meshes.

Good to know: a MacBook Air has no fan. After about 15 minutes of constant tests the same view got a third slower from heat alone, so let it cool before comparing numbers.

Go back: `ServerStorage.PrePerf_26Dec` has every old mesh (attribute `New` = the mesh that replaced it) and the four old scripts. Blender files: `~/Pictures/TheDeepIcons/perf26dec/`.
