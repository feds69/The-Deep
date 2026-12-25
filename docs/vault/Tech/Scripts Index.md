---
tags: [tech]
---
# Scripts Index
Back to [[00 The Deep - Home]]

Made by `tools/build_scripts_index.py` from the first comment of each script. Don't edit by hand.

## Server (`ServerScriptService`)
| Script | Kind | What it does |
|---|---|---|
| AdminSkipTutorial | server | Secret admin skip: hold K (client) -> skips the tutorial and puts you on the dock by the dive spot. |
| AdminTools | server | Admin tools: only these accounts can use the admin panel. |
| AirLift | server | Every player's air cylinder gadget. |
| Breath | server | The server decides who is under water and how much air they have left. |
| CoralMining | server | Player data (load, save, bag, gear), mining, selling, the Coral Book and the pearl shop. |
| CoralSpawner | module | Keeps every zone of Reef 1 stocked with coral at random spots. |
| Districts | server | Makes every island district actually do something. |
| DoorPrompts | server | The spots inside buildings and the treasure chest. |
| FriendBoost | server | +10% pearls on every sale while one Roblox friend is in the same server, +12% with two, +14% with three or more. |
| Goals | server | Checks and pays lifetime goals and the daily 15 minutes. |
| GoldenCoralEvent | server | GOLDEN CORAL EVENT Every 15 minutes a golden coral appears somewhere random on the reef floor. |
| IntroSpawn | server | Everyone joins on the Welcome Reef and watches the island rise. |
| IslandAmbience | server | The Song: every 40-70s the fountain pearl glows (sound removed - too loud) |
| LiftExit | server | The glass exit lift at the end of the main dock (left side). |
| Monetization | server | Robux passes and products. |
| Progression | module | Server-side XP + levels. Call Progression.Award(player, amount) from anywhere on the server. |
| RuinRelics | server | The Sunken Ruins (east seabed, ~78 m deep) hide 8 glowing relic chests. |
| SaveSettings | server | Remembers the switches in the Settings window. |
| SaveStore | module | Loads and saves one player's data safely. |
| SharkAI | server | Hostile shark: patrols the trench, hunts nearby swimmers, bites, retreats. |
| ShopPads | server | Shop pads (Dec 4): standing in a shop's glowing box opens that shop. |
| Tutorial | server | IntroSpawn starts it by setting TutorialStep="mine" when the player presses PLAY. |
| WornGear | server | The goggles or helmet on your head and the bag on your back, for everybody to see. |

## Player scripts (`StarterPlayerScripts`)
| Script | Kind | What it does |
|---|---|---|
| AdminSkipClient | client | Hold K for 1 second to skip the tutorial (admins only; the server checks). |
| AdminUI | client | The owner's test panel (Settings > Admin), and the OpenWindow event that opens any menu by name. |
| AirLiftClient | client | The air cylinder gadget every player carries. |
| BreedTradeUI | client | The Breed window (Breeding shop) and the Trade window. |
| CoralBook | client | The 20 corals of the First Reef. |
| CoralFX | client | What a pick hit looks, sounds and feels like. |
| CustomPrompts | client | The card that shows what E (or a tap, or X on a controller) does. |
| DepthBarrierClient | client | Depth barriers: a red sheet at the top of each zone. |
| DistrictUI | client | The Workbench, Cauldron, Daily Wheel and Ferry windows, Coral Rush, trade invites and the sailing fade. |
| DiveCutscene | client | Interactive dive: back 1.5 somersault off the dock into the reef |
| EventUI | client | Golden Coral countdown, Coral Arena HUD, arena combat input and harpoon FX |
| GearDisplayClient | client | Shop gear displays: each item floats and slowly turns in front of its glowing rarity plate. |
| GearShopUI | client | Gear window (E on the Gear pad): picture tabs, a grid of cards, and one big panel for the item you picked. |
| GoalsUI | client | Today's 15 minutes, the next piece of gear to save for, and the lifetime goals. |
| Guide | client | A marker that leads you somewhere. |
| HUDReef | client | Everything on screen while you play. |
| IntroCinematic | client | The island flyover was removed (2 Dec). |
| IslandFX | client | Client-side animation for the fountain pearl, orbit rings and lighthouse lamp |
| IslandLifeClient | client | Waving flags and pennants, fish jumping off the shore, bobbing boats and chimney smoke. |
| IslandPlantsClient | client | Keeps the island plants cheap to draw. |
| IslandRise | client | The opening film. Five shots on one clock, so every moment is easy to move: A calm      the empty sea at sunrise B below     looking straight down: a glow spreads and a dark island shape climbs towards the surface C breach    low  |
| LevelUI | client | The banners for a new level and for a new diver title. |
| LiftRide | client | The exit lift. Press E in the water: you shoot straight up the glass tube, fly out of the top in a real parabola (peak = 2 character heights above the tube top) and land on your feet on the main path. |
| MenusUI | client | The Bag (B), the Robux Store (G) and Settings. |
| Music | client | Island playlist: lo-fi beats, crossfades, ducks + muffles underwater, Settings toggle + Next Track |
| PassedOut | client | When you go down it says why, that you lost nothing, and how to avoid it next time. |
| PearlWallClient | client | Sell shop pearl wall: soft pearl rainbow that drifts slowly, with the odd pearl catching the light. |
| RayToggle | client | Light rays only show while the camera is under water |
| ReefLife | client | Sunbeams in the shallows and small schools of fish. |
| SceneryClient | client | Keeps the scene light without changing the map. |
| SeaCreatures | client | Draws the shark and the seagulls on each player's own device, so they glide smoothly and cost the server nothing. |
| SeaLookClient | client | Starts the sea's look (foam, glowing shallows, sun glints, horizon). |
| SellShopUI | client | Sell window (E on the Sell pad): one row per coral with - / + (hold to go faster, or type a number), Max, Add to Book, and one Sell button for everything you picked. |
| SharkAlert | client | The shark warning, the red edge when it is close, and the bite. |
| ShopPadsClient | client | Shop pads: walk onto a shop's glowing pad, the glow drops to its edge and an E prompt appears. |
| SpawnView | client | When you arrive (after the film, or after passing out) the camera is turned the way you should look: on the island down the boardwalk to the sea, in the tutorial at the first coral. |
| Toasts | client | Short messages. Computers: bottom right, above the level. |
| ToolSlot | client | Themed tool slot (replaces the stock Roblox hotbar) |
| TutorialClient | client | Shows the first-time tutorial. |
| UISoundClient | client | Gives every button in the interface its hover and press sound, including buttons made later. |
| Underwater | client | Underwater look: rich colour grade by depth, distance haze, bloom, marine snow, caustic shimmer |
| Underwater_New | client | Underwater look. Everything follows the depth of the camera: colour, light and how far you can see. |
| WaterFX | client | A splash whenever a diver breaks the surface, going in or coming out. |
| ZoneTitle | client | Shows the name of the part of the reef you swim into, or of the island district you walk into |

## Character (`StarterCharacterScripts`)
| Script | Kind | What it does |
|---|---|---|
| TidalSwim | client | TIDAL SWIM v4 — custom water controller. |

## Coral Pick (tool) (`StarterPack`)
| Script | Kind | What it does |
|---|---|---|
| PickClient | client | Aiming and swinging. Hold the mouse (or the pick button on a touch screen) to keep mining. |
| PickFX | server | The swing's trail and flash, so other players see your swing too. |
| PickVisuals | server | The pick in your hand is the same model as in the shop (fitted by GearFit). |

## Shared modules (`ReplicatedStorage`)
| Script | Kind | What it does |
|---|---|---|
| CoralCatalog | module | Every coral species in The Deep. |
| CoralConfig | module | PLACEHOLDER balance: rarities / progression to be decided. |
| DeepUI | module | Small helpers under ReefKit (make an instance, tween it, play a sound) and the list of gear models used as pictures. |
| Economy | module | Rewards and costs that should grow with the player are measured in minutes of mining with their own pick. |
| GearFit | module | Puts the shop's own models (RS.GearModels) on a diver, so what you buy is what everybody sees. |
| GoalConfig | module | The lifetime goals and the daily 15 minutes. |
| LevelConfig | module | Levels, XP curve and the diver titles (a new title every 10 levels) |
| PearlIcon | module | Shared pearl currency look: iridescent coral pearl (slowly shimmering) + heavy gold number font. |
| ReefKit | module | The look of every menu (v3, live since 24 Dec). |
| SeaLook | module | The sea from above. Colour, glowing shallows, foam rolling in round the whole island, sun glints and a clean horizon. |
| ShopConfig | module | Shop catalogue. Prices follow the vault note "Reef 1 Balance" (2-hour Page 1 target). |
| UIAssets | module | The picture sheet with the glow, ring, glass and light-shaft sprites (ReefKit.sprite). |
| UISound | module | One sea-themed sound for each thing the interface does, so you can follow it with your eyes closed. |
| UITheme | module | Icon pictures and the few colours that aren't in ReefKit. |

## Loading screen (`ReplicatedFirst`)
| Script | Kind | What it does |
|---|---|---|
| LoadingScreen | client | Replaces Roblox's loading screen. |

## In the world (`Workspace.Arena`)
| Script | Kind | What it does |
|---|---|---|
| ArenaMotion | server | Drives the battle arena's moving floors. |

## Build tools (not running) (`ServerStorage`)
| Script | Kind | What it does |
|---|---|---|
| BuildLib | module | Old building helpers |
| CoralKit | module | First coral builder |
| CoralKit3 | module | Coral builder used by the Golden Coral |
| IslandKit | module | Small builders for the expanded island districts (edit-time tool, used from the command bar / MCP). |
| OceanGen | module | Old ocean builder |
| WalkSpeedGain | server | @studio: Disabled (Enabled=false in Studio) Gives +1 WalkSpeed for every second a player spends walking. |
