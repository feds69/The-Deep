# The Deep

A Roblox game about free-diving a living coral reef. You dive off a tropical island, mine corals with a pick, carry them up in a bag, then either **sell** them for pearls or **add them to your Coral Book** (a Pokédex for corals). Pearls buy better picks, goggles and bags, which let you reach deeper zones and rarer corals.

- **Roblox place:** `91352914814452` · **Universe:** `10777195076` · **Owner (user):** `211117589`
- **Team:** Fedor (owner, design, lighting) and his friend (co-dev). Code is written with AI coding agents.
- **Read [`AGENTS.md`](AGENTS.md) before changing anything.** It has the rules every agent must follow.

---

## 1. How to play (the core loop)

```
Dive ─► mine coral ─► surface (air runs out!) ─► sell at the Sell shop ─► pearls ─► better gear ─► dive deeper
                                               └► add to the Coral Book ─► discoveries ─► page 1 ─► hybrids and Reef II
```

1. **Spawn on the island.** Four shops open from glowing pads (press E): **Sell**, **Gear**, **Trade**, **Breed**. There are no shopkeepers.
2. **Dive** off the dock. Swimming is custom (`TidalSwim`) and must feel smooth. New players start in the water at their first coral and get a 6-step tutorial.
3. **Air** drains under water (`Breath`, 40 s to start with). Goggles add air **and** open deeper zones (`DepthBarrierClient`). The Air Lift (F) pulls you up.
4. **Mine coral** by holding the mouse, or the pick button on a phone. Each rarity needs its own pick; a weaker one bounces off.
5. Coral goes into your **bag** (25 to 130). Every coral is one of 20 Book species.
6. **Sell it, or add it to the Coral Book.** Page 1, "The First Reef", has 20 species. Finishing it opens page II: 30 **hybrids** that only come from breeding two different corals. With level 25 it also opens the ferry to Reef II. The sea chart at the ferry shows three more reefs as ???.
7. **Goals (J):** a daily 15 minutes with a streak, the next gear to save for, 12 lifetime goals and event timers.
8. **Events:** once in about 20 minutes each, started by `EventCalendar`: the **Golden Coral** with its harpoon arena, a **Battle** (everybody is asked to join, three short games for a pot of coral, also playable alone) and the *Night Tide*. *Coral Rush* starts whenever two divers stand on its pad.
9. **Ranked** (level 10): knock-out matches for 2 to 6 divers, trophies, five ranks and a reward road.
10. **Coral pets:** a Life Potion from the cauldron wakes a coral up. A sea creature then carries it along and helps you: pearls, bag space, air or XP.
11. **More on the island:** workbench, cauldron (potions), daily wheel, trading, breeding, leaderboards. Friends in the same server give +10 to 14% pearls.
12. **Progression:** XP → levels → a diver title every 10 levels (`LevelConfig`).

### Zones (depth in studs below the surface)
| Zone | Depth | Notes |
|---|---|---|
| Shallows | 0–40 | starter corals |
| Twilight Walls | 40–100 | caves, Night Tide corals |
| Deep Trench | 100–180 | shark patrol |
| Glow Caves | 180–238 | bioluminescent caves |
| The Bottom | 238+ | pit under "The Song", last Legendaries |

### Rarity
Common → Uncommon → Rare → Epic → Legendary, plus event-only Golden. Rarer coral needs a stronger pick, has more HP, is worth more, and **glows more** (light, not flat colour, shows rarity).

### Economy
- Currency is **pearls** (never "shells").
- Prices and stats live in `ShopConfig`, coral values in `CoralCatalog`. Picks 5K / 100K / 3M / 40M, goggles 7.5K / 150K / 4M, bags 5K / 60K / 800K / 10M, Abyssal Helmet 80M (or Robux).
- **Every reward that should grow with the player** (events, titles, wheel, relics, potions, goals) is measured in minutes of mining in `ReplicatedStorage/Economy.luau`. Change it there, nowhere else.
- The on-screen **Store** is **Robux only** (game passes and OP items, `Monetization`).

---

## 2. Repository layout

```
src/                     ← live game scripts, mirrored 1:1 from the Studio place
  ReplicatedStorage/     shared config modules (catalogue, shop, levels, UI theme/assets)
  ServerScriptService/   server systems (mining, spawner, events, shark, admin, saving…)
  ServerStorage/         server-only libraries (coral model kits, build helpers, ocean gen)
  StarterPlayer/         client UI, swimming, FX, cutscenes
  StarterPack/Coral Pick the pick tool's scripts
  Workspace/             scripts that live inside world models (NPC Animate, arena motion)
archive/ui_v1/           the old UI (brass/navy), kept in case we roll back. NOT live.
assets/                  source images for uploaded Roblox assets (coral photo atlases, UI sprites) + photo credits
docs/vault/              the design wiki (Obsidian vault): plan, decisions, every system explained
tools/                   offline tools (Blender coral renderer, atlas builders, scripts index)
scripts.manifest.json    every script: its Studio path, class, enabled state, attributes
default.project.json     Rojo project (optional live sync, see AGENTS.md)
AGENTS.md                rules and workflow for AI coding agents
```

**File naming** (the Rojo convention):
- `X.server.luau` = `Script`
- `X.client.luau` = `LocalScript`
- `X.luau` = `ModuleScript`

A folder's path matches the instance's path in Studio. For example, `src/StarterPlayer/StarterPlayerScripts/HUDReef.client.luau` is `StarterPlayer.StarterPlayerScripts.HUDReef`.

### What is *not* in this repo
The world (terrain, island, reef, NPC models, coral templates, sounds, UI images) lives in the **Roblox place file**, which is the source of truth for everything that isn't code. Image asset IDs are listed in `src/ReplicatedStorage/UIAssets.luau` and `docs/vault/Tech/Asset IDs.md`.

---

## 3. Key systems: where to look

| System | Main files | Doc |
|---|---|---|
| Coral species, rarities, zones | `ReplicatedStorage/CoralCatalog.luau` | `docs/vault/Game/Coral Book.md`, `Reef 1 Balance.md` |
| Coral spawning, respawn, Night Tide | `ServerScriptService/CoralSpawner.luau` | `Systems/Mining.md` |
| Mining, bag, selling, Book adds | `ServerScriptService/CoralMining.server.luau` | `Systems/Mining.md` |
| Saving | `ServerScriptService/SaveStore.luau`, used by `CoralMining` | `Systems/Saving & Data.md` |
| Shops / prices | `ReplicatedStorage/ShopConfig.luau` | `Systems/Economy & Shop.md` |
| XP / levels / titles | `ReplicatedStorage/LevelConfig.luau`, `ServerScriptService/Progression.luau` | `Systems/Levels & Titles.md` |
| Look of every menu, phone and tablet scaling | `ReplicatedStorage/ReefKit.luau` | `Systems/UI & HUD.md` |
| HUD | `StarterPlayerScripts/HUDReef.client.luau` | `Systems/UI & HUD.md` |
| Windows | `MenusUI`, `GearShopUI`, `SellShopUI`, `CoralBook`, `BreedTradeUI`, `DistrictUI`, `GoalsUI`, `AdminUI` | `Systems/UI & HUD.md` |
| Reward scale | `ReplicatedStorage/Economy.luau` | `Systems/Economy & Shop.md` |
| Goals, daily streak | `GoalConfig.luau`, `Goals.server.luau` | `Tech/Scripts Index.md` |
| Coral Book | `StarterPlayerScripts/CoralBook.client.luau` | `Game/Coral Book.md` |
| Speed on phones | `StarterPlayerScripts/SceneryClient.client.luau`, `IslandPlantsClient` | `Tech/Scripts Index.md` |
| Swimming | `StarterCharacterScripts/TidalSwim.client.luau` | `Systems/Swimming.md` |
| Air | `ServerScriptService/Breath.server.luau` | `Systems/Air & Health.md` |
| When events happen | `EventCalendar.server.luau` | `Systems/Battle.md` |
| Rules of the arena (every mode) | `ArenaKit.luau`, `EventUI.client.luau`, `Workspace/Arena` | `World/Coral Arena.md` |
| Golden Coral event | `GoldenCoralEvent.server.luau` | `Systems/Golden Coral Event.md` |
| Battle and its pot | `Battle.server.luau`, `BattleConfig.luau`, `BattleUI.client.luau` | `Systems/Battle.md` |
| Ranked, trophies, reward road | `Ranked.server.luau`, `RankConfig.luau`, `RankedUI.client.luau` | `Systems/Ranked.md` |
| Coral pets | `Pets.server.luau`, `PetConfig.luau`, `PetKit.luau`, `PetFollow.client.luau` | `Systems/Coral Pets.md` |
| Breeding, hybrids, potions, crafting, trading, wheel, ferry | `Districts.server.luau`, `BreedTradeUI`, `DistrictUI` | `Systems/Breeding & Hybrids.md` |
| Tests with one or two players | `ServerStorage/Dev_Stage`, `Dev_TestHelp`, `Dev_TwoPlayers` | `Tech/Known Issues.md` |
| Shark (and how it's drawn) | `SharkAI.server.luau`, `SeaCreatures.client.luau`, `SharkAlert.client.luau` | `Systems/Shark.md` |
| Admin panel | `AdminTools.server.luau`, `AdminUI.client.luau` | `Systems/Admin Panel.md` |

Remotes live in `ReplicatedStorage.Remotes` (created in Studio). Client-only BindableEvents (`OpenBook`, `BookStamp`, `OpenWindow`, `LocalToast`, `Notify`) live in `ReplicatedStorage`.

---

## 4. Current status (25 Dec 2026)
- Reef I is playable from the opening film to the Book's last page. Trading, breeding with 30 hybrids, crafting, potions, coral pets, the wheel, goals, the Golden Coral arena, Battles, Ranked, Coral Rush and Reef II all work.
- Every menu uses one look (`ReefKit`), with layouts for computers, tablets and phones.
- Not published yet. Still to do: a test on real phones, saving on a live server, more than two real players at once, the Robux ids (all 0), final models for corals, hybrids and picks.
- The running log is `docs/vault/Game/Build Program (Dec).md`.

See `docs/vault/00 The Deep - Home.md` for the full wiki index.

### Tutorial
`ServerScriptService/Tutorial.server.luau` (steps, saved as `TutorialDone`) + `StarterPlayerScripts/TutorialClient.client.luau` (card with a picture + world marker). Remote: `Remotes.Tutorial` ("next"/"skip").
