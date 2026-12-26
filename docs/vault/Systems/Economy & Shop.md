---
tags: [system, economy]
---
# Economy & Shop
Back to [[00 The Deep - Home]] · Config: `ReplicatedStorage.ShopConfig` (gear), `CoralCatalog` (coral), `Economy` (rewards and costs that grow with the player) · First plan: [[Reef 1 Balance]]

Currency: **pearls** (leaderstats). You earn them by selling coral at the **Sell shop**, and from goals, events and matches. Checked against the game on 25 Dec 2026.

## What coral sells for
| | Common | Uncommon | Rare | Epic | Legendary |
|---|---|---|---|---|---|
| Coral of the Book | 800 | 5,000 | 75,000 | 1.15M | 5M |
| Hybrid (x3) | 2,400 | 15,000 | 225,000 | 3.45M | 15M |

## Pickaxes (Gear shop)
| ID | Name | Power | Price | Breaks |
|---|---|---|---|---|
| coral | Coral Pick | 1 | free | Common |
| shell | Shell Pick | 10 | 5,000 | Uncommon |
| pearl | Pearl Pick | 100 | 100,000 | Rare |
| abyss | Abyss Pick | 250 | 3M | Epic |
| song | Song Pick | 500 | 40M | Legendary |
| trident | Abyss Trident | 1,000 | Robux only | everything |

## Goggles (Gear shop)
| ID | Name | Air | Price |
|---|---|---|---|
| basic | Snorkel Mask | +0 (40 s) | free |
| clear | Clear Goggles | +15 | 7,500 |
| reef | Reef Visor | +35 | 150,000 |
| glow | Glow Goggles | +50 | 4M |
| abyssal | Abyssal Helmet I or II | +120 | 80M or Robux |

## Bags (Gear shop)
The biggest bag you own is used automatically.
| ID | Name | Holds | Price |
|---|---|---|---|
| pouch | Mesh Pouch | 25 | free |
| net | Net Bag | 40 | 5,000 |
| satchel | Diver's Satchel | 60 | 60,000 |
| brass | Brass-Clasp Pack | 90 | 800,000 |
| hauler | Deep Hauler | 130 | 10M |

Crafting and a Pebble Turtle ([[Coral Pets]]) add more room.

## Rewards in minutes
Rewards and costs that should grow with the player are counted in **minutes of mining with their own pick** (`Economy.PerMin`): 2,500 / 11,500 / 157,500 / 1.82M / 5M pearls a minute for the Coral, Shell, Pearl, Abyss and Song Pick. Change a number there and events, titles, the wheel, potions, crafting, goals, battles and ranked all follow.

| Reward | Minutes |
|---|---|
| Golden Coral alone / arena win | 8 / 6 |
| Battle | 2 to 18, by place and number of divers, see [[Battle]] |
| Ranked match | 3 for the winner, 1.5 for the others |
| Reward road, all 13 steps | 97, plus coral and potions |
| Daily wheel | 3, 10 or 25 |
| 15 minutes of play in a day | 3, and 1 more for every day in a row, up to 9 |
| Full page II of the Book | 30 |

## Selling
- Sell shop: choose how many of each, or sell everything. The game asks before it sells all.
- Bag: **Sell 1** or **Sell all** of one coral, near the Sell shop.
- **Add to Coral Book** uses up one coral for good. Works anywhere.

Things that cost Robux can't be bought with pearls. See [[Monetization]].
