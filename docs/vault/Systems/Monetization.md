---
tags: [system, monetization]
---
# Monetization
Back to [[00 The Deep - Home]] · Server: `ServerScriptService.Monetization` · UI: Store window in [[UI & HUD]]

All IDs are still **0** → buttons show "Coming soon!". Create the real passes/products on Roblox and paste the IDs into `ShopConfig`.

## Game Passes
| Key | Name | Price | Effect |
|---|---|---|---|
| DoublePearls | 2x Pearls | R$199 | PearlMult 2 |
| VIP | VIP Diver | R$299 | swim ×1.25 + gold name tag |
| MegaTank | Mega Air Tank | R$149 | BonusAir +60 |
| SharkRepel | Shark Repellent | R$249 | shark ignores you |

## Developer Products
| Key | Name | Price | Grants |
|---|---|---|---|
| Trident | Abyss Trident | R$399 | trident pick (power 15) |
| Abyssal | Abyssal Helmet | R$349 | +120 s air |
| Pouch | Pearl Pouch | R$49 | 1,000 pearls |
| Chest | Pearl Chest | R$299 | 10,000 pearls |

Passes are checked with `UserOwnsGamePassAsync` on join and on `PromptGamePassPurchaseFinished`; products via `ProcessReceipt`.
