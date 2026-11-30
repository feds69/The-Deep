---
tags: [planning, balance, economy]
---
# Reef 1 Balance (Page 1 progression)
Back to [[00 The Deep - Home]] · Loop: [[Core Loop Workshop]] · Shop: [[Economy & Shop]]

**Goal:** an average player fills Page 1 of the Coral Book and reaches the bottom of Reef 1 in about **2 hours**. Upgrades are priced from how fast players actually earn pearls, so every gear step arrives just when the player needs it to go deeper.

## Assumptions behind the maths
| Thing | Value | Why |
|---|---|---|
| Effective dive speed | 8 studs/s | Raw swim is 15 and dash is 34, but real routes wind around |
| Swing cooldown | 0.42 s | Current game value |
| Swim between corals | 4 s | |
| Air kept spare | 5 s | |
| Surface refill | 6 s | |
| Bag size | 25 → 130 | See bag progression below; the maths used 40 as the average |
| Sell trip (swim back, sell to Finn, return) | 45 s | |
| Player efficiency | 60% | Exploring, the shark, mistakes, events, chatting |

Real players will vary. These are targets for the *average* player; tune after playtests.

## Zones and gear gates
| Zone | Depth (m) | Air needed | Goggles that cover it | Pick needed |
|---|---|---|---|---|
| Shallows | 0–40 | 40 s | Snorkel Mask (base 40 s) | Coral Pick (power 1) |
| Twilight Walls | 40–100 | 55 s | Clear Goggles (+15) | Shell Pick (2) |
| Deep Trench | 100–180 | 75 s | **Reef Visor (+35, was +30)** | Pearl Pick (3) |
| Glow Caves | 180–240 | 90 s | Glow Goggles (+50) | Abyss Pick (5) |
| **The Bottom** (last 3 Page-1 corals) | 240 | 90 s | Glow Goggles | **Song Pick (8)** = fully upgraded |

Air needed = dive down and back + about 25 s of mining + 5 s spare. The goggles' air values from the existing shop already fit this almost exactly. Only the Reef Visor needs +5.

Corals have a **minimum pick power**: you can't damage them below it. That makes the pick a real gate, not just a speed boost.

## Coral stats by zone
| Zone | Coral HP | Swings (with that zone's pick) | Avg sell value | Corals / min | **Pearls / min** |
|---|---|---|---|---|---|
| Shallows | 4 | 4 | 4 | 4.1 | **~16** |
| Twilight | 10 | 5 | 15 | 3.1 | **~46** |
| Trench | 24 | 8 | 50 | 2.1 | **~105** |
| Glow Caves | 45 | 9 | 150 | 1.6 | **~240** |
| Bottom | 80 | 10 (Song Pick) | ~350 | ~1.2 | ~400 (post-story farming) |

Within a zone, rarity changes the value. Rough guide:
- Common = 0.5× the zone average
- Uncommon = 1×
- Rare = 2×
- Epic = 4×
- Legendary = 10×

Deeper zones have more of the rarer corals.

## Plain coral vs Book species (decided 27 Nov 2026)
Most coral in every zone is **plain filler coral**: muted colours, no glow, **not in the Book**. It's mined and sold for pearls, so it's where most income comes from. The 20 Book species are the special finds.

**Mix per zone:** 85% plain / 15% Book species (The Bottom: 50/50). Within the species, Commons are the most likely and Legendaries the least.

| Plain coral | Zone | Sells for | HP | XP hit / break |
|---|---|---|---|---|
| Shallow Coral | Shallows | 3 | 4 | 1 / 12 |
| Twilight Coral | Twilight | 12 | 10 | 2 / 30 |
| Trench Coral | Trench | 38 | 24 | 4 / 60 |
| Cave Coral | Glow Caves | 125 | 45 | 8 / 120 |
| Abyss Coral | The Bottom | 200 | 80 | 10 / 160 |

| Book species rarity | Sells for |
|---|---|
| Common | 8 |
| Uncommon | 20 |
| Rare | 50 |
| Epic | 150 |
| Legendary | 500 |
| Golden | role decided in the polish phase |

Zone averages, (85% × plain) + (15% × species): Shallows ~4, Twilight ~15, Trench ~48, Glow Caves ~128. That's the same income as before, so the 2-hour timeline still holds.

**Book vs sell:** adding a species to the Book uses it up. Selling the extra copies is a nice bonus.

**Finding all 20:** at the expected mining rates a player meets about 12 species corals in the Shallows, 14 in Twilight, 11 in the Trench and 5 in the Glow Caves. That's enough to find each zone's species with some luck involved. The condition species (cave, night, shark) are the hardest. Check this in the step 8 playtest.

## Bag progression (decided: pearls upgrade the bag)
| Bag | Holds | Price | Natural time to buy |
|---|---|---|---|
| Mesh Pouch | 25 | starter | — |
| Net Bag | 40 | 150 | Late Shallows |
| Diver's Satchel | 60 | 600 | Twilight |
| Brass-Clasp Pack | 90 | 1,800 | Trench |
| Deep Hauler | 130 | 4,000 | Glow Caves / after Page 1 |
| (more after Page 1) | | | |

Bigger bags mean fewer trips to Finn, about +10–25% pearls per minute. That roughly pays back their cost within the zone you buy them in, so the 2-hour target stays about the same (~2 h 5 m). Bags are optional: a skilled player can skip one and save the pearls.

**Bag full:** coral can't be picked up. The bag icon shakes and a "Bag full: sell at Finn" toast appears.

## Upgrade prices (new)
| Step | Unlocks | Pick | Goggles | Total | Time in previous zone |
|---|---|---|---|---|---|
| 1 | Twilight | Shell Pick **180** | Clear Goggles **120** | 300 | ~20 min (16/min) |
| 2 | Trench | Pearl Pick **750** | Reef Visor **500** | 1,250 | ~30 min (46/min) |
| 3 | Glow Caves | Abyss Pick **2,000** | Glow Goggles **1,400** | 3,400 | ~35 min (105/min) |
| 4 | The Bottom | Song Pick **4,500** | — | 4,500 | ~20 min (240/min) |

The old prices were 60 / 250 / 900 / 3000 and 80 / 320 / 1200, much too cheap for the new pace.

## The 2-hour timeline (average player)
| Time | What's happening | Page 1 corals found |
|---|---|---|
| 0–20 min | Shallows, buy Shell Pick + Clear Goggles | 5 |
| 20–50 min | Twilight, buy Pearl Pick + Reef Visor | +5 = 10 |
| 50–85 min | Trench, buy Abyss Pick + Glow Goggles | +5 = 15 |
| 85–105 min | Glow Caves, save for the Song Pick | +2 = 17 |
| 105–120 min | The Bottom: last 3 corals → **Page 1 complete** | +3 = **20** |

**Events speed this up.** Golden Coral and battle each run once every 20 minutes, so about 6 of each in 2 hours. A player who grabs 1–2 golden corals and wins a match finishes in roughly **1 h 40 m**. That's the intended reward for joining in.

## Event rewards (scaled so they never break progression)
Flat rewards would be huge early and pointless late, so event rewards are worth **minutes of your own income**, based on the deepest zone you've unlocked:
| Reward | Worth | Shallows | Twilight | Trench | Glow / Bottom |
|---|---|---|---|---|---|
| Golden coral cash-in | 8 min | 130 | 370 | 840 | 1,900 |
| Battle / arena win | 6 min | 100 | 280 | 630 | 1,450 |
| Each KO | 1 min | 16 | 46 | 105 | 240 |

The current arena prize (a flat +500 pearls) would cover more than an entire Shallows upgrade, so it changes to this table.

## Levels along the way (existing XP system)
| Point | Level |
|---|---|
| End of Shallows | ~5 |
| End of Twilight | **~10 → "Reef Snorkeler"** |
| End of Trench | ~14 |
| End of Page 1 | ~18 |

Proposal: completing Page 1 gives a big XP reward that lifts you to **Level 20 → "Coral Cracker"**, so the title appears at the same moment the full game unlocks.

## Checks after building
- [ ] Time a real run (Fedor or friend, not rushing) and compare with the timeline.
- [ ] If a zone takes more than 1.5× its target, lower that upgrade's price or raise coral values there.
- [ ] Check nobody can skip a gate (minimum pick power, air).
