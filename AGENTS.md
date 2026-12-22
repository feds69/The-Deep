# AGENTS.md: rules for AI coding agents working on The Deep

Applies to **every** agent: Claude Code, Codex, Cursor, Copilot, Gemini and others. Read this file and `README.md` first.

## 0. The one thing to understand
The game runs in **Roblox Studio** (place `91352914814452`). The `src/` folder is a **mirror** of the place's scripts.
- Editing a file here **does not change the game** until it's synced into Studio (see §4).
- Changes made in Studio must be **exported back** here, or the repo goes stale.
- The world (terrain, models, coral templates, sounds, image assets) exists **only in the place file**.

## 1. What agents CAN do
- Edit any script under `src/` and keep `scripts.manifest.json` in sync (add, remove or rename entries).
- Add new scripts, following the naming convention:
  - `.server.luau` = Script
  - `.client.luau` = LocalScript
  - `.luau` = ModuleScript
  - Folder path = Studio path
- Tune numbers in config modules (`CoralCatalog`, `ShopConfig`, `LevelConfig`) when asked. Document the change in the matching vault note.
- Update docs in `docs/vault/`. Keep Obsidian `[[wiki links]]` working.
- Run tools in `tools/` (Python/Blender) to rebuild image atlases.
- Open a branch + pull request for anything bigger than a small fix (see §5).

## 2. What agents CANNOT do (hard rules from Fedor)
1. **Lighting is open (30 Nov 2026).** Fedor lifted the old "never touch Lighting" rule. Lighting, Atmosphere, Sky and post-effects can be changed when a task calls for it.
2. **No AI-looking UI or models.**
   - Avoid: generic gradients, emoji icons, flat bright rectangle buttons, "simulator" aesthetics, corporate dashboards.
   - Follow the **Living Reef** style: glass, cyan bioluminescence, sonar pulses, dim underwater backgrounds. Palette and rules: `docs/vault/Art/Living Reef UI.md`.
3. **No copyrighted designs or assets.** Only original designs, or public-domain/CC0 images with credits added to `assets/`.
4. **Banned decor:** seaweed, fire torches, flower bushes, lanterns.
5. **Currency is pearls.** Never rename it.
6. The **Store is Robux-only**. Pearl gear is sold by the NPC **Leilani**. Finn buys coral.
7. **Don't delete** `archive/ui_v1/` or `ServerStorage.UI_v1_Backup` (the rollback copy of the old UI).
8. **Don't change** DataStore keys or names (`DeepSong_v1`, the save format in `CoralMining`) without a migration. Players' saves must never be wiped.
9. **Never commit secrets** (API keys, cookies, `.ROBLOSECURITY`, Open Cloud keys).
10. **Never** publish the place, spend Robux, or change game passes/prices in Robux without Fedor saying so.
11. Corals, picks and goggles are **designed one at a time**. Don't bulk-generate replacement art.
12. Build **functional first**; art passes come later.

## 3. How to work (every task)
1. **Say the plan first.** Before your first edit or tool call, tell Fedor in one or two sentences what you're about to do, then start. This is Fedor's rule.
   - It's a heads-up, not a question: don't wait for a yes unless "When to ask" below says to.
   - Post one more short line when you start a major new part, change the plan, or launch something slow.
2. Read only what you need: the relevant `docs/vault` note plus the scripts you'll edit.
3. Keep server authority:
   - Clients **request** through `ReplicatedStorage.Remotes`.
   - The server **validates** everything: pearls, bag space, pick power, distance to NPCs.
   - Never trust the client for currency or items.
4. Style:
   - Luau, tabs.
   - Short top-of-file comment saying what the script does.
   - Use `task.wait`/`task.spawn`/`task.delay` (not `wait`/`spawn`).
   - Use `:WaitForChild` for things created at runtime.
5. Test in Studio Play (solo). Check the Output window has no new errors.
6. Update the docs:
   - the system note in `docs/vault/Systems/`
   - `docs/vault/Tech/Scripts Index.md`
   - `Asset IDs.md` if you add assets
   - tick the step in `Game/Build Plan.md`
7. Finish with a 2–3 line summary: what changed, how to test, what's next.
8. **Visual work** (signs, models, UI, concept images, web pages): make visuals look better. When the task itself is visual, a plain first version isn't finished. New gameplay features are still functional first (§2.12), and the other style rules in §2 still apply.
9. **Written docs** (vault notes, specs, audits, balance tables) keep every point. Don't aim for a length, and don't drop details to save space: Fedor uses them as the full record. The chat summary in step 7 stays short.

### When to ask, and when to carry on
- **Carry on** with everything the task needs. Report small side effects in the summary instead of stopping for them.
- Warnings in old notes, earlier plans or from other agents are things to **check**, not reasons to stop. The rules in this file are still rules.
- **Always stop and wait for Fedor** when:
  - a rule in §2 needs his OK (publishing, Robux, prices, save data)
  - he asked to see a design first, or hasn't picked an option yet
  - a PR is ready to merge
  - a step could do serious harm he may not know about, such as deleting work or player data

## 4. Syncing code between this repo and Studio
**Option A: Rojo (recommended for code editors).** Install [Rojo](https://rojo.space) 7.x and the Rojo Studio plugin, then run `rojo serve` and connect from Studio.
- `default.project.json` maps `src/` into the place with `$ignoreUnknownInstances: true`, so models and other non-script content in the place are left alone.
- Don't let Rojo sync `Workspace` or `ServerStorage` wholesale. The project file only maps the script folders.

**Option B: Studio MCP (Claude with the Roblox Studio connector).** The agent edits scripts directly in Studio, then **exports** them back here:
- Use the same paths as `scripts.manifest.json`.
- Overwrite the matching files, and add or remove files for new or deleted scripts.
- Commit with a message saying it's a Studio export.

**Option C: by hand.** Copy and paste the file contents into the script with the same path in Studio.

Whichever you use, the repo and the place must match after your task.

## 5. Git workflow
- `main` = matches the saved Studio place.
- Branch per task: `feat/<thing>`, `fix/<thing>`, `ui/<thing>`. Open a PR, describe how it was tested, and get a human OK before merging.
- Commit messages: imperative and specific ("Add page paging to Coral Book").
- Don't force-push `main`. Don't rewrite history.

## 6. How to change these rules
- These rules come from Fedor (owner). Only a human on the team changes them.
- To propose a change, an agent opens a PR that edits `AGENTS.md` **and** `docs/vault/Game/Decisions & Preferences.md`, with the reason. A human must approve it.
- When Fedor states a new preference in chat, the agent adds it to both files in the same PR as the work.

## 7. Useful facts
- Studio admin panel: the HUD admin tab. Actions: pearls, air, golden, golden_solo, nighttide (`AdminTools`).
- `require()` from the Studio command bar creates a separate module instance. Test gameplay through remotes, not by requiring server modules.
- DataStores are off in Studio (expected `StudioAccessToApisNotAllowed` warnings).
- Coral photo atlases are 5×5 grids of 204px tiles, in Book order. Rebuild them with `tools/build_coral_atlases.py`, upload, and put the new IDs in `UIAssets.luau`.
