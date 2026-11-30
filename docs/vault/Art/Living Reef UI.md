---
tags: [ui, design]
---
# Living Reef UI (v2 design system)
Back to [[00 The Deep - Home]] · old look: [[UI v1 (archived)]]

**Design board:** https://claude.ai/artifact/6DM8St6eNn4zE8qpvQBoT8 (status: waiting for Fedor's OK)

**Idea:** advanced underwater equipment built by divers to study bioluminescent coral. Curved glass, cyan glow, sonar pulses, rising specks, dim backgrounds. Mood refs: Abzû, Ori, Avatar: The Way of Water, Sea of Thieves (Sunken Kingdom), Subnautica PDA.
**Avoid:** simulator look, bright rectangle buttons, generic inventories, dashboards, heavy industrial.

## Palette
- Deep Water #041B2D · #0B2F4A · #155E75
- Bioluminescent #4DEAFF · #62DDFD · #9EF5FF
- Rare coral #FF73B5 · #FF5D8F · #FF93C2
- Exotic (Epic) #C389FF · #A95CFF · #D7B4FF
- Ancient (Legendary) #FFB649 · #FFD680 · #FFF1B4
- Type: Josefin Sans (titles, uppercase), Nunito (body), Jura (numbers).

## Rules
- Rarity = **light**, not colour blocks: Common faint rim → Legendary double ring + rising light.
- Glass panels with a pebble shape (one small corner). One glow button per screen; the rest are ghost buttons.
- Dock orbs on the left: STORE / BAG / BOOK / SETTINGS.
- Open = sonar ring from the orb + panel surfaces 24px. Close = sinks, no ripple.
- Notifications rise from the bottom-left as glass bubbles; plain coral gets no toast.

## Coral Book v2
- ◀ ▶ page buttons with "PAGE 1 / 5". Every page can be opened.
- Pages 2+ show **each coral individually** as a locked silhouette with a lock glyph, instead of a locked page. This needs placeholder future species.
- Right page = PDA-style entry: spinning 3D coral in a glowing orb, GROWS / PICK / VALUE, lore line.

## Rebuild order (after approval)
1. UITheme v2 · 2. HUD · 3. Coral Book with paging · 4. Bag + shops · 5. Notifications + transitions
New assets needed: glow sprite, caustics, bubbles, sonar ring, coral-fringe 9-slice, icon set.

## Built (27 Nov, place v98): Coral Book v2
- Fedor's feedback on the first board: "too AI". He wants the inspo look (real glow, realistic) and **real coral photos**: grey while locked, full colour once unlocked.
- `StarterPlayerScripts.CoralBook` rewritten: glass panels over a light-shaft backdrop, rising specks, camera blur while open, ◀ ▶ pages (keys ←/→ or Q/E), 5 pages.
  - Page 1: 20 real coral photos. Locked = grey photo + "?". ADD chip when it's in the bag. Unlocking fades the photo into colour, with sonar rings and specks.
  - Rarity glow: Uncommon+ breathe; Legendary also gets a turning ring.
  - Pages 2–5: each uncharted coral shown individually as a dark grey photo ("UNCHARTED", "Complete Page 1…").
- Images live in `ReplicatedStorage.UIAssets`: BookColour 105411939040644, BookGrey 76679613716980, BookFuture 77510374182695, UI sprites 108474943149359 (5×5 atlases of 204px tiles in Book order).
- Photos are **public-domain** Wikimedia Commons images (credits in `Pictures/TheDeepIcons/coral_photos/credits.json`). Epic/Legendary ones are colour-graded to the rarity palette.
- ForgeGUI is out of credits until 17 Dec, so no AI images. Upload route used: file → Blender PUT to a ForgeGUI signed upload → register → publish to Roblox (no credits).
- Next: HUD, bag and shops in the same style.

## Built (30 Nov, place v105): HUD v3
- New `StarterPlayerScripts.HUDReef` draws:
  - pearls and bag capsules (bag turns pink and shakes when full)
  - level ring with title and XP bar
  - depth readout on a sonar arc, with the zone name and a sweep on zone change
  - glass menu dock: STORE (G), BAG (B), BOOK (K, with N/20 chip), SETTINGS
  - curved air and health gauges (air turns pink and flashes under 25%)
- `HUD` still builds the windows (bag, shops, settings). It now hides its own v2 widgets. LevelUI's card is hidden; its XP popups and banners are kept.
- Icons: `UIAssets.Icons` = 110578335633124 (`assets/hud_icons.png`, built by `tools/build_hud_icons.py`).
- Still old style: the tool slot (bottom-centre), the windows (bag/shops/settings), toasts and the Golden Coral event UI. They're next.

## 30 Nov: Coral Book v3 = "sea-worn pirate log"
- Fedor wanted the Book crusty and under-the-sea, with a pirate vibe, not an advanced log. Built:
  - a barnacled leather cover with verdigris brass corners
  - a torn, water-stained parchment spread with a faded compass rose
  - each coral photo in a barnacled brass porthole
  - a red wax seal on every coral you've found
  - fonts: Fondamento for titles, Merriweather for text, Special Elite for data
- The photos still go from grey to colour when you add a coral. The celebration when Page 1 is completed stamps a giant wax seal: "Page I Charted".
- Textures: `UIAssets.BookPaper` 125327311424521 and `UIAssets.BookCover` 72654642600506. Built by `tools/build_pirate_book.py`.
- **The glass "Living Reef" Book (v2) is kept** in `ServerStorage.UI_v2_Backup.CoralBook` (disabled) and in `archive/ui_v2/` in the repo. To go back, swap it in.
- The rest of the HUD stays Living Reef glass for now. Decide later whether the HUD should go pirate too.
