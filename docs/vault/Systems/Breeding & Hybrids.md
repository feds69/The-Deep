---
tags: [system, breeding, book]
---
# Breeding & Hybrids
Back to [[00 The Deep - Home]] · Book: [[Coral Book]] · Numbers: [[Reef 1 Balance]]

Breeding has been in the game since 30 Nov. Hybrids and page II of the Book were added on 25 Dec 2026 (Build Plan step 12). Server: `ServerScriptService.Districts` (`breed`, `breed_collect`) · Window: `BreedTradeUI` · List of hybrids: `ReplicatedStorage.CoralCatalog` (`C.Pairs`, `C.Hybrids`)

## Breeding
Put in two corals of the **same rarity**, wait for the tank, collect.
| Rarity | Time |
|---|---|
| Common | 30 s |
| Uncommon | 1 min |
| Rare | 2 min |
| Epic | 4 min |
| Legendary | 8 min |

- **Two of the same coral:** 75% a coral of that rarity, 25% one rarity higher. More often one that is still missing from your Book.
- **Two different corals:** always their **hybrid**, once page 1 of the Book is complete. Before that they work like two of the same.
- **Random partner** ("Randomise" in [[Game Design v1]]): put in only one coral. It costs half, but 4 times out of 10 nothing grows. If it works, the partner is picked at random.
- Hybrids can't be bred again.

## The six hybrids
Every pair of the four corals of the first reef has its own, in all five rarities: 30 in total.
| Hybrid | Parents |
|---|---|
| Antler Stone | Reef Coral + Pebble Brick |
| Bubble Antler | Reef Coral + Sand Bubble |
| Horn Pipes | Reef Coral + Puffball Tubes |
| Dune Stone | Pebble Brick + Sand Bubble |
| Chimney Coral | Pebble Brick + Puffball Tubes |
| Foam Pipes | Sand Bubble + Puffball Tubes |

- A hybrid sells for **3 times** a coral of its rarity (its two parents together sell for 2).
- They only come from the tank. They never grow in the sea.

## Page II of the Book
- Opens when page 1 is complete. 30 slots.
- Full page: 30 minutes of income and 1,000 XP, once (`S_Page2`).
- The counter on the Book button switches to x/30 when page 1 is done.

## Models
`ServerStorage.HybridMaker` builds all 30 from the corals of the first reef, so they change when those change: run `require(game.ServerStorage.HybridMaker:Clone())()` after a new coral design. At most 63 parts each. They are **stand-ins** until Fedor designs his own.

Saved: `S_BreedUntil`, `S_BreedRarity`, `S_BreedPair`, `S_BreedLuck`, `S_Bred`, `S_Page2`.
