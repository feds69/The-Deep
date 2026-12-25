---
tags: [system, admin]
---
# Admin Panel
Back to [[00 The Deep - Home]] · UI in [[UI & HUD]] · Server: `ServerScriptService.AdminTools`

**Who can use it:** UserId 211117589 (Fedor) and the game's creator. To add someone, put their UserId in the `ADMINS` table at the top of `AdminTools`.

**Where:** Settings → **ADMIN PANEL** button (only visible when the server gives you the `IsAdmin` attribute).

## Tabs
- **Pickaxes** — every pick, including Robux-only ones (marked ROBUX). EQUIP gives it to you and equips it.
- **Goggles** — every pair, including the Abyssal Helmet.
- **Tools** — Give 10,000 pearls · Refill air + health · **Spawn Golden Coral** (normal rules, needs 2+ divers in the ring) · **Golden Coral (solo arena test)** — lets 1 player into the arena for a 60 s test round · **Start Night Tide** — Ember Fans appear in Twilight for 4 minutes.

**Added 25 Dec:** **Battle** (asks everybody to join one now) and **100 trophies** (for the reward road). Both in Tools.

## Security
The UI is only a shortcut: every action goes through `Remotes.AdminEquip` / `Remotes.AdminAction`, and the server checks your UserId before doing anything. Exploiters can't use it even if they open the window.

Items equipped this way are added to your owned gear and saved like normal.
