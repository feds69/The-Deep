---
tags: [planning, design, core-loop]
---
# Core Loop Workshop
Back to [[00 The Deep - Home]] · Plan: [[Game Design v1]] · Build order: [[Build Plan]] (**paused** until this is settled) · **Status: DECIDED. Build Plan rewritten**

## The problem (Fedor, 27 Nov 2026)
> The game should be easy to get into and then to "finish". But once you finish the basics, there should be so much to unlock that people keep playing because they want to be the best. We're trying to figure out the core loop: what's your goal? To mine, to improve? We want to make it more nuanced.

A new plan from Fedor is coming and will be added below.

---

## Claude's proposal: 4 loops stacked on top of each other

### 1. The dive (30 s – 2 min)
Dive → find coral → mine → **surface before your air runs out**.
- Tension comes from air, the shark and a full bag. That makes every dive a small risk and reward: *"one more coral or go up?"*

### 2. The session (10 – 30 min)
Fill your bag → sell / craft / breed → upgrade gear → **reach somewhere you couldn't before**.
- Every upgrade must **visibly open something new**: a deeper zone, a locked cave, a new coral in the book. Not just a bigger number.
- Events (Golden Coral, battles) break up the session every ~10 minutes.

### 3. The story: what you "finish" (2 – 4 hours)
**Goal: find the source of The Song at the bottom of The Deep.** The lore already exists: the fountain pearl hums.
- Each zone ends in a **gate** (a sealed cave, a pressure door, a guardian) that needs gear plus a collection of corals to open.
  - Example: Shallows → Twilight → Trench → Glow Caves → **The Song's Heart**.
- Reaching the bottom gives a short ending cutscene, the title **"Song Finder"**, and unlocks the endgame.
- This gives new players a clear answer to "what's the goal?". The tutorial can just point down.

### 4. The endgame: be the best (forever)
After the story, the goal changes from *"get to the bottom"* to *"be a Legend of the Deep"*:
- **Collect:** complete the Coral Book, hunt **Prism** (shiny) corals, breed **Mythics** that can only be bred.
- **Compete:** ranked battles, ranked road, 5 leaderboards.
- **Prestige ("Resurface"):** reset your depth gear for a permanent bonus, a prestige badge and new coral colours. Each prestige makes the run faster and flashier.
- **Show off:** mining VFX by rarity, titles, pets, ranked badge, prestige stars. Everything you earn is visible to other players.
- **New reefs** by boat keep adding fresh content after the story.

### The goal in one line each
- **New player:** "Dive deeper and find The Song."
- **After the story:** "Become a Legend of the Deep: rarest corals, best rank, top of the boards."

### Design rules this gives us
1. A new player should know what to do within 30 seconds, without reading.
2. Every upgrade unlocks a *place* or a *thing*, not just stats.
3. Air is the timer that makes each dive tense.
4. Status must be visible: if you're good, other players can tell.
5. Endgame systems (breeding, ranked, prestige) unlock **after** the story, so new players aren't overwhelmed.

### Questions for Fedor + friend
- Do you like a story with an ending, or should it be endless from the start?
- How long should "finishing" take: 1 hour, 3 hours, 10 hours?
- Prestige: yes or no? If yes, what resets?
- Does breeding/crafting come before the ending (part of progress) or after (endgame only)?

---

## (Superseded) Step 1 coral proposal: the final Page 1 layout is in [[Coral Book]]
## Paused: Step 1 coral proposal (from 27 Nov, not yet approved)
| Rarity | Corals | Where |
|---|---|---|
| Common | Pebble Brain, Sand Finger, Puffball Tubes, Ripple Fan | Shallows |
| Uncommon | Pink Lace, Butter Staghorn, Mint Bubble, Sunplate | Shallows → Twilight |
| Rare | Plum Feather, Ember Fan, Tidepipe Organ, Blue Antler | Twilight |
| Epic | Moonshell Plate, Velvet Crown, Stormglass Spire | Deep Trench |
| Legendary | Abyss Bloom, Starlit Crown, Kraken Spire | Glow Caves |
| Golden | Golden Staghorn, Golden Crown | Any depth, very rare + event |

Extra categories suggested: **Prism** (shiny version of any coral, ~1/200) and **Mythic** (bred only).

---

## Fedor's new plan: DECIDED (27 Nov 2026)
> The main play is: go in, mine, upgrade, so you can get deeper, unlock more, mine more, upgrade. While doing that there's a **book**, because the whole point of the game is breeding and creating new corals. A core 15–20 corals you find are the **first 2-hour hook**, all in the **first reef**. You need to reach the very bottom of the first reef, fully upgraded, to find all of them. Once you've unlocked all 20 on the **first page of the book**, you've unlocked the whole game. That's the main hook. In between, you can play matches, and golden corals help you upgrade.

### What this means (Claude's summary)
**Phase 1: The First Reef (~2 hours, the "story")**
- Loop: **mine → sell → upgrade pick/goggles → go deeper → find new corals → repeat.**
- The goal is clear and on screen: **fill Page 1 of the Coral Book** (15–20 corals). Empty slots show silhouettes and a hint about where to look.
- The corals are spread from the shallows to the bottom of Reef 1. The last few only appear at the very bottom, so you have to be fully upgraded.
- Optional along the way: **matches** (Golden Coral arena / battles). **Golden corals** are a shortcut for upgrading (cash in for lots of pearls, or a special upgrade material).

**Completing Page 1 → "you're in the game"**
- A big moment: cutscene, title, reward.
- **Unlocks:** breeding (the heart of the game), more book pages, crafting/potions/pets, new reefs by boat, ranked.
- Main game from here on: **breed and create new corals** to fill more pages, plus compete and show off.

### Why it works
- New players get one simple goal ("find all the corals"), and the book shows their progress.
- Breeding stays hidden until players understand the basics, so the hard part comes when they're ready.
- Finishing Page 1 feels like completing the game, but it actually opens the real game.

### Decisions round 2 (27 Nov 2026)
1. **Page 1 = 20 corals.**
2. **Mine each coral once.** When you have a coral, you choose: **sell it** for pearls, or **add it to the Book**. Adding uses up that coral and fills its slot permanently.
3. **Inventory has a max size**, upgraded with pearls through **bag progression** (see [[Reef 1 Balance]]).
4. **Coral Book in the UI**, Pokédex style, with a satisfying **opening sound** (in the spirit of opening a chest, but our own sound).
5. **Every rarity has its own glow in the Book**, the rarer the nicer, and each species has its own small touches.
6. **Golden coral's exact role: decide later**, in the polish phase after the starter game is playable.
7. **Finishing Page 1** unlocks the rest of the Book. You can see the endless further corals, but they're **locked** for now (refine later).
8. **Matches are open from the start.**

### Still to decide (superseded by round 2 above)
- Exactly **15 or 20** corals on Page 1?
- Do you have to collect each coral **once**, or mine a certain amount?
- What exactly do **golden corals** do for upgrades (pearls, a special material, or both)?
- What is the **big reward** for completing Page 1?
- Are matches open from minute 1, or after a few corals?

### Balance
Page 1 progression maths: [[Reef 1 Balance]] (2-hour target, gear gates, prices, event rewards).

### Effect on the Build Plan
Phase A gets reordered around this:
1. Page-1 corals spread across Reef 1's depth.
2. The Coral Book.
3. Upgrade gates so the deepest corals need full gear.
4. The Page 1 completion unlock.

Breeding moves to *after* the unlock. The Build Plan will be rewritten once the "still to decide" questions are answered.
