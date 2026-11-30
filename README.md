# The Deep

A Roblox game about free-diving a living coral reef. You dive off a tropical island, mine corals with a pick, carry them up in a bag, then either **sell** them for pearls or **add them to your Coral Book** (a Pokédex for corals). Pearls buy better picks, goggles and bags, which let you reach deeper zones and rarer corals.

- **Roblox place:** `91352914814452` · **Universe:** `10777195076` · **Owner (user):** `211117589`
- **Team:** Fedor (owner, design, lighting) and his friend (co-dev). Code is written with AI coding agents.
- **Read [`AGENTS.md`](AGENTS.md) before changing anything.** It has the rules every agent must follow.

---

## 1. How to play (the core loop)

```
Dive ─► mine coral ─► surface (air runs out!) ─► sell to Finn  ──► pearls ─► better gear ─► dive deeper
                                               └► add to Book ──► XP, titles, Page completion
```

1. **Spawn on the Island hub.** NPCs: **Finn** buys plain coral (pearls), **Leilani** sells pearl gear (picks, goggles, bags).
2. **Dive** off the dock (a short dive cutscene plays). Swimming is custom (`TidalSwim`) and must feel smooth.
3. **Air** drains underwater (`Breath`). Goggles add air. Surface to refill.
4. **Mine coral** with your pick. Each coral has HP and a minimum **pick power**. A pick that's too weak shows "needs <pick>".
5. Broken coral goes into your **bag** (limited by bag size). Most coral is **plain filler**, sold for pearls. About 15% of spawns are **Book species**.
6. **Book species** can be sold or **added to the Coral Book**. Page 1, "The First Reef", has 20 species (4 per rarity). Finishing Page 1 is the game's ~2-hour first hook.
7. **Events:** *Night Tide* (4 min every 15 min, special night corals glow) and the **Golden Coral Event / Coral Arena** (a harpoon match). They're scheduled at least 5 min apart.
8. **Progression:** XP from mining and the Book → levels → a diver title every 10 levels (`LevelConfig`).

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
- Pearl gear (Leilani): picks Shell 180 / Pearl 750 / Abyss 2000 / Song 4500; goggles Clear 120 / Reef Visor 500 (+35 air) / Glow 1400; bags Pouch 25 (free) / Net 40 (150) / Satchel 60 (600) / Brass 90 (1800) / Hauler 130 (4000). Source of truth: `ShopConfig`.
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
tools/                   offline tools (Blender coral renderer, atlas builders)
scripts.manifest.json    every script: its Studio path, class, enabled state, attributes
default.project.json     Rojo project (optional live sync, see AGENTS.md)
AGENTS.md                rules and workflow for AI coding agents
```

**File naming** (the Rojo convention):
- `X.server.luau` = `Script`
- `X.client.luau` = `LocalScript`
- `X.luau` = `ModuleScript`

A folder's path matches the instance's path in Studio. For example, `src/StarterPlayer/StarterPlayerScripts/HUD.client.luau` is `StarterPlayer.StarterPlayerScripts.HUD`.

### What is *not* in this repo
The world (terrain, island, reef, NPC models, coral templates, sounds, UI images) lives in the **Roblox place file**, which is the source of truth for everything that isn't code. Image asset IDs are listed in `src/ReplicatedStorage/UIAssets.luau` and `docs/vault/Tech/Asset IDs.md`.

---

## 3. Key systems: where to look

| System | Main files | Doc |
|---|---|---|
| Coral species, rarities, zones | `ReplicatedStorage/CoralCatalog.luau` | `docs/vault/Game/Coral Book.md`, `Reef 1 Balance.md` |
| Coral spawning, respawn, Night Tide | `ServerScriptService/CoralSpawner.luau` | `Systems/Mining.md` |
| Mining, bag, selling, Book adds, saving | `ServerScriptService/CoralMining.server.luau` | `Systems/Mining.md`, `Saving & Data.md` |
| Shops / prices | `ReplicatedStorage/ShopConfig.luau` | `Systems/Economy & Shop.md` |
| XP / levels / titles | `ReplicatedStorage/LevelConfig.luau`, `ServerScriptService/Progression.luau` | `Systems/Levels & Titles.md` |
| HUD, bag window, shops UI | `StarterPlayerScripts/HUD.client.luau` | `Systems/UI & HUD.md` |
| Coral Book (v2, photo pages) | `StarterPlayerScripts/CoralBook.client.luau`, `ReplicatedStorage/UIAssets.luau` | `Art/Living Reef UI.md` |
| Swimming | `StarterCharacterScripts/TidalSwim.client.luau` | `Systems/Swimming.md` |
| Air | `ServerScriptService/Breath.server.luau` | `Systems/Air & Health.md` |
| Golden Coral event + arena | `GoldenCoralEvent.server.luau`, `EventUI.client.luau`, `Workspace/Arena` | `Systems/Golden Coral Event.md`, `World/Coral Arena.md` |
| Shark | `SharkAI.server.luau`, `SharkAlert.client.luau` | `Systems/Shark.md` |
| NPC dialogue | `NPCDialogue.client.luau`, `NPCLife.server.luau` | `Systems/NPCs & Dialogue.md` |
| Admin panel | `AdminTools.server.luau` (+ HUD admin tab) | `Systems/Admin Panel.md` |

Remotes live in `ReplicatedStorage.Remotes` (created in Studio). Client-only BindableEvents (`OpenBook`, `BookStamp`, `OpenWindow`, `LocalToast`, `Notify`) live in `ReplicatedStorage`.

---

## 4. Current status (30 Nov 2026)
- Phase A steps 1–4 are done: catalogue, spawner and zones, bag and prices, Coral Book.
- **UI redesign in progress:** HUD = "Living Reef" glass (HUDReef). Coral Book = sea-worn pirate log (v3, 30 Nov; glass v2 kept in archive/ui_v2). Next: tool slot, bag/shop/settings windows, notifications.
  - The Coral Book v2 is done: real coral photos, grey until unlocked, 5 pages.
  - Next: HUD, then Bag and shops, then notifications.
- Build steps 1–7 done (catalogue, spawner, bag, Book, Page 1 moment, event rewards, tutorial). Next: step 8 playtest + balance (`docs/vault/Game/Build Plan.md`).

See `docs/vault/00 The Deep - Home.md` for the full wiki index.

### Tutorial
`ServerScriptService/Tutorial.server.luau` (steps, saved as `TutorialDone`) + `StarterPlayerScripts/TutorialClient.client.luau` (parchment note + world marker). Remote: `Remotes.Tutorial` ("next"/"skip").
