# Coral villas (Blender → Roblox)
7 villas modelled in Blender (one mesh per material, split under 18k tris), exported FBX 1 unit = 1 stud, uploaded via Open Cloud.
Loaded into ServerStorage.VillaKit and coloured by material name (Blender linear colour × 0.78 → sRGB), front faces +Z.

| Villa | Asset ID | Placed at |
|---|---|---|
| 1 | 87443950871481 | Harbour Town (-222,-78) |
| 2 | 137579212866902 | Breeding Lab (192,30), faces west |
| 3 | 136267063771953 | Harbour Town (-152,-78) |
| 4 | 97791625111506 | Crafting Workshop (-172,-228), faces east |
| 5 | 136439882862412 | Trading Plaza (0,-266) |
| 6 | 98159157052214 | Harbour Town (-222,-8) |
| 7 | 126909965332295 | Harbour Town (-150,-6) |

Replaced buildings are kept in ServerStorage.OldBuildings_Backup (7 huts, 2 stalls, LabHouse, Workshop, 8 trade tents).

## v2 (doors + stairs) — 1 Dec
Asset IDs: 1=113129947975779 2=111104039199293 3=90650842534995 4=140626135531616 5=85014773055801 6=134830980456020 7=122832206709837.
Open doorway + step, inner staircase to floor 1 through a stairwell, walkable ground floor. Visual meshes don't collide; exact invisible
collision boxes are built from villa_collision.json (Blender coords; Roblox local = (-x, z, y) from the plinth bottom).
Ground floors: Lab = desk + 4 tanks, Workshop = workbench + cauldron/brew + anvil, Trading Hall = Trading Ledger,
Harbour Town = Fishmonger / Rope & Rigging / Harbour Office / Captain's House counters ("coming soon" prompts).

## v3 (1 Dec) — taller ground floor (13), full-length open stairwell, rails
Asset IDs: 1=127082651685682 2=116778861600610 3=136164954565875 4=123611971232310 5=127103051352885 6=108843624112264 7=130510279282608
Collision: villa_collision_v3.json. Placed models carry attribute V3. v2 kit + placed v2 villas kept in ServerStorage.OldBuildings_Backup.
