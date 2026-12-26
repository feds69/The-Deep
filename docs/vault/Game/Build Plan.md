---
tags: [planning, build-plan]
---
# Build Plan (v2, 27 Nov 2026)
Back to [[00 The Deep - Home]] · Loop: [[Core Loop Workshop]] · Numbers: [[Reef 1 Balance]] · Book: [[Coral Book]] · Long-term ideas: [[Game Design v1]] · Rules: [[Decisions & Preferences]]

**How it works:** Fedor says **"next"** and Claude does the first unticked step.

## Claude's protocol for every step (saves usage)
0. **Before starting, post a short plan to Fedor of what the step will do** (his rule, 27 Nov), then build.
1. Read **only** this note, the step's "Read" notes, and [[Decisions & Preferences]]. Don't re-explore Studio or re-read scripts the vault already describes. Open a script only when editing it.
2. If the step has **Ask first** questions, ask them in one go before building.
3. Build **functional first**: placeholder models. Art comes in Phase F.
4. Playtest in Studio (solo), check the console, save the place.
5. Update the vault:
   - tick the step here and write the date
   - update or create the system note
   - update [[Scripts Index]] and [[Asset IDs]]
   - add anything learned to "Notes for later steps"
6. Finish with a short summary and the next step.

Studio: place 91352914814452. Use `list_roblox_studios` for the current studio id. Blender file: `~/Pictures/TheDeepIcons/models/TheDeep_props.blend`.

---

## Phase A: Starter playable game (Reef 1 + Page 1, ~2 h of play)

### ✅ 1. Coral catalogue + rarity VFX  *(done 27 Nov 2026)*
- `CoralCatalog` config: the **20 Page-1 species**. Each has:
  - rarity, zone and depth band
  - minimum pick power, HP
  - sell value (Common 3 / Uncommon 8 / Rare 20 / Epic 60 / Legendary 200)
  - XP, book hint, any special spawn condition
- Mining reads the catalogue. Corals below your pick power can't be damaged ("Need a stronger pick").
- Per-rarity **mining VFX** in the same colours as the Book glows.
- Placeholder models from the CoralKit shapes and palettes.
- **Ask first:** approve the 20 names (proposal in [[Core Loop Workshop]], fit to 5/5/5/2/3 by zone).
- Read: [[Mining]], [[Reef 1 Balance]], [[Coral Book]]

### ✅ 2. Spawner + Reef 1 zones + The Bottom  *(done 27 Nov 2026)*
- Replace the 165 fixed corals with a spawner: random spots per zone, rarity weighted by depth, respawn timers, caps per zone.
- Special conditions: inside caves, at night, near the shark's patrol.
- Build **The Bottom** area at about 240 m for the last 3 Legendaries.
- Zone name shown when you enter.
- Read: [[Reef & Ocean]], [[Reef 1 Balance]], [[Shark]]

### ✅ 3. Coral bag + bag progression + new prices  *(done 27 Nov 2026)*
- Corals become items (one per coral) instead of shards. Bag sizes 25 → 40 → 60 → 90 → 130, bought with pearls.
- "Bag full" handling.
- Bag window: **SELL** or **ADD TO BOOK** for each coral. Finn buys by rarity.
- New pick, goggle and bag prices from [[Reef 1 Balance]]; Reef Visor +35 air.
- Migrate old saves (convert old shards into pearls).
- Read: [[Economy & Shop]], [[Saving & Data]], [[UI & HUD]], [[Reef 1 Balance]]

### ✅ 4. Coral Book UI  *(done 27 Nov 2026)*
- BOOK menu button (K), opening animation and sound, Page 1 with silhouettes and hints.
- Rarity portholes and glows; info card per coral; stamp-in animation when adding.
- Locked further pages visible.
- Read: [[Coral Book]], [[UI & HUD]]

### ✅ 5. Page 1 complete moment  *(done 30 Nov 2026)*
- Cutscene/celebration, XP reward that lifts you to Level 20 "Coral Cracker", rest of the Book revealed (locked).
- Saves a `Page1Done` flag that later systems (breeding etc.) check.

### ✅ 6. Event rewards rescale  *(done 30 Nov 2026)*
- Golden Coral cash-in and arena prizes become "minutes of your income" (table in [[Reef 1 Balance]]).
- Matches stay open from the start.
- Read: [[Golden Coral Event]]

### ✅ 7. Tutorial + first-time tips  *(~1)*
- Show, don't tell: a ghost diver and arrows walk through dive → mine → surface → sell or add to Book → upgrade.
- One-time tips the first time you open the Bag, the Book or the Gear Shop, meet a locked coral, or fill your bag.

### ☐ 8. Starter playtest + balance pass  *(~0.75)*
- Timed run against the 2-hour target, tune prices and values, fix bugs.
- Fedor and his friend do a 2-player test of the arena.

**→ Milestone A: STARTER GAME PLAYABLE.** Then the polish/refine session decides Golden coral's role.

---

## Phase B: Battles
### ✅ 9. Event scheduler + battle lobby + pot *(done 25 Dec 2026, see [[Battle]])*
- In each 20-min window, Golden Coral and Battle happen once each at random times, at least 5 minutes apart.
- YES/NO prompt, pot zoom-out view, real pot listed at the top.
### ✅ 10. 3 battle games + pot payout *(done 25 Dec 2026, see [[Battle]])*
- Coral Rush, Harpoon Hunt and Reef Defence (two teams). One diver alone plays them for medals.
### ✅ 11. Ranked + ranked road *(done 25 Dec 2026, see [[Ranked]])*
- Level 10. Driftwood, Reef, Pearl, Abyss, Leviathan.

## Phase C: After Page 1 (the "real game")
### ✅ 12. Breeding + Book page II *(done 25 Dec 2026, see [[Breeding & Hybrids]])*
- 30 hybrids from two different corals, a Random partner. Pages for Reef 2 to 4 wait for corals of those reefs.
### ✅ 13. Crafting + potions → coral pets *(done 25 Dec 2026, see [[Coral Pets]])*
### ✅ 14. Boat + Reef 2 + ??? map + trading hub  *(done 25 Dec 2026, see [[Reef & Ocean]])*

## Phase D: Retention
### ✅ 15. Daily spin wheel + 15-min streak  *(wheel 30 Nov, streak and goals 25 Dec 2026)*
### ✅ 16. Friend boost (+10/12/14%)  *(done 25 Dec 2026)*
### ✅ 17. Five leaderboards  *(done 30 Nov, spawn boards filled 25 Dec 2026)*

## Phase E: Monetisation + launch prep
### ☐ 18. Skins, pets, passes, packs + real Robux IDs *(~1)*
### ☐ 19. Full balance + multiplayer test *(~1)*

## Phase F: Art passes (one by one, Fedor's references)
- ☐ 20. Page-1 coral models (5 at a time)
- ☐ 21. Remaining picks + goggles + bags
- ☐ 22. Book art polish + custom book sound
- ✅ 23. Pets, Reef 2, boat *(done 25 Dec 2026)*
- ☐ 24. Final VFX/UI polish + AI-tell audit

**Total ≈ 21 builds. Starter game (Phase A) ≈ 6.5 builds.**

---

## Notes for later steps
- Currency stays **pearls**. Trading is postponed (placeholder spot only, step 14).
- Golden coral's role is decided in the polish phase, after Milestone A.
- (25 Dec) The Golden Coral, the Battle and the Night Tide are started by `EventCalendar`, not by their own loops.
- (Step 1) Reef corals are now species clones placed at the OLD reef spots. Step 2's spawner should replace them. Species `condition` (cave / night / shark) is stored but not enforced yet; step 2 enforces it.
- (Step 1) Mining still gives the old zone shards (via `Tier` = zone index, capped at 4) until step 3 changes drops to coral items.
- (Step 1) Place saved as version 86. Team Create is in use (someone else saved versions 64–85), so check the version history before overwriting.
- (27 Nov) Added **plain filler coral**: 85% of every zone (50% at The Bottom), not in the Book. `CoralCatalog.SpeciesChance` + `CoralCatalog.forZone(zoneId)` exist for the step 2 spawner. New species values: 8/20/50/150/500. Place v87.
- (Step 2) Corals now spawn at runtime from `ServerStorage.CoralSpots` (1,772 spots: floor, walls, 149 cave spots, 192 shark spots). The reef folder is empty in Edit mode. Night condition = **Night Tide** (4 min every 15 min, `workspace.NightTide`), because Lighting is Fedor's and there's no day/night cycle. If Fedor adds real night later, hook it to ClockTime. The Bottom = a pit carved under The Song at (-4, -238…-262, 236). Place v90.
- (27 Nov, after step 2) **Page 1 re-laid out by rarity**: 4 per rarity, each row led by a Reef Coral that can grow at any depth (zone `Any`). Rarity sets minPower 1/2/3/5/8. Layout in [[Coral Book]]. Done in-game 27 Nov (place v94).
- (Step 3) Shards are gone. Bag = `Inventory` IntValues by species id; Book = `Book` folder BoolValues (Step 4 just needs to read `player.Book` and call `CoralAction("book")`). `BookCount` attribute exists. The old-save shard→pearl migration hasn't been tested live yet.
- (Step 4) Book = `StarterPlayerScripts.CoralBook` (own ScreenGui). Open: `RS.OpenBook:Fire()` (toggle) or key K. `RS.BookStamp:Fire(id)` opens it and stamps a slot (the bag's ADD TO BOOK does this). Locked page tabs read `Page1Done` (step 5 sets it). Opening sound is a placeholder built from existing SFX. Place v95.
- Vault writes: commit each note from a FRESH staged path (re-using a path can send a stale copy), then check file sizes on the Mac.
- Forge credits refill 17 Dec; the custom book sound could come from Forge then.
- (27 Nov) **UI redesign inserted before step 5:** [[Living Reef UI]] board made; once Fedor approves, the in-game UI is rebuilt piece by piece (Book gets ◀ ▶ paging with individual locked corals). The old UI is backed up in `ServerStorage.UI_v1_Backup`; see [[UI v1 (archived)]].
- (30 Nov) Steps 5–6 done. What was built:
  - Page-complete: `CoralMining.checkPage1` sets the saved `Page1Done` flag (`data.page1`) and awards XP up to Level 20 (at least 2,500 XP). It fires `Remotes.PageComplete` (Book celebration with a wax seal) and posts a Notify announcement to everyone.
  - Admin "COMPLETE PAGE 1 (TEST)" button.
  - Event rewards now pay in "minutes of income" by pick tier: Golden cash-in 8 min, win 6, 2nd 3.5, 3rd 2, taking part 1, each KO 1.
  - Golden Coral and Night Tide now stay ≥5 min apart, via workspace attributes NightNextAt/NightEndedAt/GoldenActive/GoldenEndedAt.
- (30 Nov) Step 7 tutorial done (`ServerScriptService.Tutorial` + `TutorialClient`). Six steps on a parchment note:
  1. Leilani's welcome
  2. dive off the pier
  3. mine a guaranteed Reef Coral spawned by the pier, with a glowing marker
  4. ADD TO BOOK
  5. sell plain coral to Finn
  6. the Shell Pick (180 pearls) goal
- Runs once per player and is saved as `data.tut`. Veterans skip it automatically, and it can always be skipped. Admin: "RESTART TUTORIAL".
- (25 Dec) Steps 9 to 14 done in one go. What each one became: [[Battle]], [[Ranked]], [[Breeding & Hybrids]], [[Coral Pets]] and the sea chart in [[Reef & Ocean]]. Open: step 8 (a timed run with real players), 18 (Robux ids), 19 (more than two players, live saving) and the art steps 20 to 22 and 24.
