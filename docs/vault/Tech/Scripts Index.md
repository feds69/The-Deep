---
tags: [tech]
---
# Scripts Index
Back to [[00 The Deep - Home]]

## Client (StarterPlayerScripts)
| Script | Purpose |
|---|---|
| HUD | Depth gauge, vitals, menu, Store/Backpack/Gear/Settings windows — [[UI & HUD]] |
| ToolSlot | Custom pick slot (replaces Roblox hotbar); hidden in the arena |
| LevelUI | Level card, XP bar, +XP popups, level-up / new-title banners — [[Levels & Titles]] |
| CoralBook | The Coral Book screen (Page 1, stamp-in, info card) — [[Coral Book]] |
| ZoneTitle | Zone name card when entering a Reef 1 zone |
| EventUI | Golden Coral countdown, arena HUD, harpoon/pickaxe input, harpoon FX — [[Golden Coral Event]] |
| IntroCinematic | Join flyover + title — [[Intro & Dive Cutscene]] |
| DiveCutscene | Somersault dive off the pier |
| NPCDialogue | Finn + Leilani — [[NPCs & Dialogue]] |
| CoralFX | Mining hit/break FX, shard fly-in, trident impact |
| SharkAlert | Shark warnings — [[Shark]] |
| Underwater | Depth colour grade, haze, marine snow |
| Music | Playlist + underwater muffling |
| ShoreWaves / IslandFX | Beach foam, fountain + lighthouse animation |
| Toasts / CustomPrompts / RayToggle | Notifications, styled prompts, light rays |

## Character
| TidalSwim | Custom swim controller — [[Swimming]] |

## Tool (StarterPack › Coral Pick)
| PickClient | Aim, highlight, swing, mine requests |
| PickVisuals | Swaps model per equipped pick |
| PickFX | Coral glow pulse + swing trail |

## Server (ServerScriptService)
| CoralMining | Mining, selling, buying, equipping, saving |
| Monetization | Passes + products |
| AdminTools | Owner-only admin actions (server-checked) — [[Admin Panel]] |
| Progression (module) | XP, levels, titles, overhead tag — [[Levels & Titles]] |
| CoralSpawner (module) | Keeps Reef 1 stocked at random spots, conditions, Night Tide, rare alerts — [[Reef & Ocean]] |
| GoldenCoralEvent | 15-min Golden Coral spawn, countdown, arena rounds, weapon damage — [[Golden Coral Event]] |
| GoggleVisuals | Wears equipped goggles on the head |
| SharkAI | Shark behaviour |
| Breath | Air/health |
| Seagulls / NPCLife / IslandAmbience / IslandPrompts | Ambient life, "The Song", placeholder prompts |

## Modules (ReplicatedStorage)
ShopConfig, CoralConfig (old shard tiers), **CoralCatalog** (20 species), **CoralTemplates** (folder, placeholder coral models), UITheme, LevelConfig, PickModels (folder), GoggleModels (folder), ArenaAssets (HarpoonGun tool)

## Workspace
| Arena.ArenaMotion | Drives the arena's moving floors — [[Coral Arena]] |

## ServerStorage (build tools, not running)
BuildLib, OceanGen, CoralKit, CoralKit3, DeepKit (prop templates), WalkSpeedGain (unused)
