---
tags: [system, design, book]
---
# Coral Book

> **Built 27 Nov 2026 (Build Plan step 4).** Script: `StarterPlayerScripts.CoralBook`. Opened by the BOOK menu button (K) or `RS.OpenBook`; `RS.BookStamp:Fire(id)` opens it and stamps a coral in.

## As built
- Navy leather cover with brass corners. The front cover swings open (shrinks toward the spine) onto two cream pages with brass spine stitching.
- **Left page:** "THE FIRST REEF", "Page 1 · N left to find", a coral progress bar with N/20, then 5 rarity rows (pill labels) × 4 portholes.
  - Found: the coral in 3D, rarity glow.
  - Not found: black silhouette + "?".
  - In bag but not added: pulsing coral **ADD** badge (click to add).
- **Right page:** big porthole. Found corals turn slowly in 3D; otherwise a silhouette. Shows name (or ???), rarity pill, GROWS (zone + cave / Night Tide / shark rule), PICK NEEDED, SELLS FOR, and the fact in italics (or "Hint: …" if not found). Status: "✓ In your Book" / **ADD TO BOOK** button / "Not found yet".
- **Rarity dressing (as built):**
  - Common: plain brass.
  - Uncommon: teal band + soft pulsing halo.
  - Rare: blue halo + light sweeping across the glass.
  - Epic: violet ring + halo + sweep + rising specks.
  - Legendary: gold ring + gold halo + brighter sweep + specks + light rising from below.
- **Stamp-in:** slot pops in from 1.9× size, white flash, rarity-coloured ring expands, stamp sound plus a chime for Epic+.
- **Page ribbons** on the right edge: 1 open; 2–4 padlocked ("Complete Page 1 to open the rest of the Book").
- BOOK menu button with a hand-drawn book icon and an N/20 badge (`BookCount`).

## Page II, "Hybrids" (built 25 Dec 2026)
- 30 slots: six hybrids in five rarities. They only come from the Breeding Lab, see [[Breeding & Hybrids]].
- Tabs at the top of the window: The First Reef, Hybrids, Reef 2, Reef 3, Reef 4 (the last three are locked until those reefs have their own corals).
- A slot you don't have yet shows which two corals to breed.
- The page can only be stamped once page 1 is complete. A full page pays 30 minutes of income and 1,000 XP.

## Original design notes
Back to [[00 The Deep - Home]] · Loop: [[Core Loop Workshop]] · Values: [[Reef 1 Balance]]

Pokédex-style book of every coral. Opened from a new **BOOK** button in the left menu (key **K**).

## Opening
- The book animates open: cover lifts, pages flutter, brass clasp springs.
- **Opening sound** (our own, in the spirit of a Fortnite chest): a leather creak → brass clasp *click* → soft bubbly whoosh → rising glassy chime. Plays when the book opens, with a louder variant when a new slot is filled.
- Placeholder sound first (built from Roblox's audio library); a custom one can replace it later.

**Plain coral** (Shallow / Twilight / Trench / Cave / Abyss Coral) is not in the Book. Only the 20 special species are.

## Page 1 layout (decided 27 Nov 2026)
The Book is in **rarity order**, 4 corals per rarity. Each row starts with a **Reef Coral**: the basic coral of that rarity, the same shape in that rarity's colour, and able to grow at **any depth**. **Rarity sets the pick you need.**
| # | Rarity (pick needed) | 1 · Reef Coral | 2 | 3 | 4 |
|---|---|---|---|---|---|
| 1–4 | **Common** (Coral Pick, power 1) | Reef Coral · anywhere | Pebble Brain · Shallows | Sand Finger · Shallows | Puffball Tubes · Shallows |
| 5–8 | **Uncommon** (Shell Pick, 2) | Reef Coral · anywhere | Pink Lace · Shallows drop-off | Butter Staghorn · Twilight | Mint Bubble · Twilight |
| 9–12 | **Rare** (Pearl Pick, 3) | Reef Coral · anywhere | Plum Feather · Twilight **caves** | Ember Fan · Twilight, **Night Tide** | Tidepipe Organ · Trench |
| 13–16 | **Epic** (Abyss Pick, 5) | Reef Coral · anywhere | Velvet Crown · Trench, **shark zone** | Glowvein Lattice · Glow **caves** | Wisp Tubes · Glow Caves |
| 17–20 | **Legendary** (Song Pick, 8) | Reef Coral · anywhere (very rare) | Abyss Bloom · Bottom | Starlit Crown · Bottom | Kraken Spire · Bottom |

- HP by rarity: Common 4 · Uncommon 10 · Rare 24 · Epic 45 · Legendary 80.
- Reef Coral colours: Common coral-pink · Uncommon green · Rare blue · Epic violet · Legendary gold.
- Some corals sit higher up than their pick (e.g. Pink Lace in the Shallows needs a Shell Pick), so players come back to earlier zones after upgrading.
- **Saved for later pages:** Ripple Fan, Sunplate, Blue Antler, Moonshell Plate, Stormglass Spire.

## Pages
- **Page 1, "The First Reef"**: 20 slots in 5 rarity rows (see the layout above).
- Empty slots show a **dark silhouette and a hint** ("Grows inside the Twilight caves", "Only where the shark hunts").
- Completing Page 1 unlocks the further pages. They're **visible but locked** (padlock over the page, corals shown as "???"). Refined later.
- Completion counter: "Page 1 · 12 / 20". Progress also shows on the HUD.

## Adding a coral
- In the Bag, each coral has **SELL** or **ADD TO BOOK** (only if that slot is empty).
- Adding plays a stamp-in animation: the coral flies into its slot, the porthole lights up in its rarity glow, the chime plays, and a "New coral!" toast appears.
- The server checks that you own the coral and the slot is empty, then saves.

## Rarity looks (the rarer, the nicer)
Each slot is a brass **porthole** (our existing UI style). Rarity changes the frame, the light and the motion. No generic sunbursts or sticker effects (see [[Art Direction]]).
| Rarity | Frame | Glow | Motion |
|---|---|---|---|
| Common | Plain brass | Faint cream rim light | None |
| Uncommon | Brass + teal enamel band | Soft sea-green glow | Slow breathing pulse |
| Rare | Polished brass, rivets | Blue glow | Caustic light ripples across the glass |
| Epic | Dark brass + violet enamel | Purple glow | Ripples + a few drifting glow motes |
| Legendary | Gold-trimmed, engraved | Warm gold-coral glow | Shimmer sweep across the glass + motes + slow light beams from below |
| Golden | Solid gold | Liquid-gold glow | Glints run around the rim |
| Prism (shiny, later) | Pearl-white | Rainbow, slowly shifting | Colour cycle |
| Mythic (bred, later) | Black iron | Deep void glow | Inward-drifting particles |

## Each coral's own touch
- Its own **icon** (rendered from its model), with a background tinted to its colours.
- An **info card** when selected: name, rarity, zone and depth, what it sells for, a one-line fact in a real voice (no generic text), and when you first found it.
- Legendary and Golden cards show the coral slowly turning in 3D.

## In the world
Mining VFX follow the same rarity colours, so players recognise a rare coral before they open the book. See Build Plan step 1.

## Page 1 complete (built 30 Nov)
- Adding the 20th coral → the server checks all 20 are present → sets `Page1Done` (saved) and awards XP up to Level 20 "Coral Cracker" (at least 2,500 XP).
- Then the Book opens and plays the celebration (gold burst, wax seal, "Page I Charted"), and everyone on the server gets an announcement.
- Pages II–V then read "More of the ocean is coming soon."
- Old saves that already hold all 20 get it on join. Test it with Admin → "COMPLETE PAGE 1 (TEST)".
