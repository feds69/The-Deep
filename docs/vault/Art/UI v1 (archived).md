---
tags: [ui, archived]
---
# UI v1 (archived)
Back to [[00 The Deep - Home]] · replaced by [[Living Reef UI]] (27 Nov)

Kept in case we prefer the old look. **To restore:** in Studio, `ServerStorage.UI_v1_Backup` holds disabled copies of UITheme, HUD, CoralBook, LevelUI, ToolSlot, EventUI, Toasts, CustomPrompts, NPCDialogue, ZoneTitle and IntroCinematic. Each copy has a `From` attribute saying where it lived. Move them back and enable them.

## The v1 note as it was (27 Nov)
Back to [[00 The Deep - Home]] · `StarterPlayerScripts.HUD`, theme `ReplicatedStorage.UITheme`, `ToolSlot`

## Look ("dive gear")
- Navy panels, coral accents, **brass portholes** behind every item, **enamel nameplates** with brass trim for window titles.
- Fonts: FredokaOne (titles), Montserrat Bold (body).
- Helpers in UITheme: `T.card`, `T.button`, `T.icon`, `T.porthole`, `T.nameplate`, `T.bar`, `T.badge`, `T.Images` (icon IDs).

## HUD
- Depth gauge (top centre) with zone chip (Shallows / Twilight / Trench / Glow Caves / The Bottom), pearls (top left), **bag counter** next to pearls ("12/25": gold when nearly full, red when full, shakes when you hit coral with a full bag, click to open the bag), air + health bars (bottom left), left menu: STORE (G), BAG (B), **BOOK (K)** with N/20 badge, SETTINGS.
- Hidden during the intro.
- **Tool slot** (bottom centre): brass porthole with the equipped pick's icon, key 1 to equip; replaces the Roblox hotbar.

## Windows
- **Store** (Robux): Passes / OP Items.
- **Backpack**: Gear / **Coral** / Pets. The Coral tab opens by default. Each coral card shows its 3D model, rarity, value and count, with **ADD TO BOOK + SELL** for a new Book coral, or **SELL / SELL ALL** otherwise. Book corals are listed first (rarest first), then plain coral. A "SELL ALL PLAIN CORAL" button sits at the bottom of the window.
- **Gear Shop** (opened by Leilani): Pickaxes / Goggles / **Bags**: BUY / LOCKED / EQUIP / EQUIPPED (bags show OWNED / IN USE).
- **Settings**: Music, SFX, Camera Shake, Low Graphics, Next Track.
- `ReplicatedStorage.OpenWindow` BindableEvent opens a window by name.

Icon IDs: [[Asset IDs]].


Fix (27 Nov): the pearl counter could freeze mid-count (its tween value was garbage-collected). It now uses one persistent counter.
