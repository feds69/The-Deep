---
tags: [system, pets]
---
# Coral Pets
Back to [[00 The Deep - Home]] · Potions: Crafting Workshop, Cauldron · Corals: [[Coral Book]]

Built 25 Dec 2026 (Build Plan step 13). Server: `ServerScriptService.Pets` · Numbers: `ReplicatedStorage.PetConfig` · Models: `ReplicatedStorage.PetModels`, put together by `PetKit` · Following: `StarterPlayerScripts.PetFollow` · Window: Bag > **Pets** (`MenusUI`)

## How it goes
1. Brew a **Life Potion** at the Cauldron: 12 Common and 4 Uncommon Reef Coral and 6 minutes of income. It waits in your Bag.
2. Bag > Pets: pick one of your corals and press **Bring to life**. That uses the coral and one potion.
3. The coral now rides on the back of a sea creature that follows you, on land and in the water. Other players see it too.

## The four creatures
| Coral | Pet | Helps with | Common | Uncommon | Rare | Epic | Legendary |
|---|---|---|---|---|---|---|---|
| Reef Coral | Reef Crab | pearls from selling | +4% | +7% | +10% | +14% | +20% |
| Pebble Brick | Pebble Turtle | bag space | +3 | +6 | +10 | +15 | +25 |
| Sand Bubble | Bubble Slug | seconds of air | +5 | +10 | +15 | +25 | +40 |
| Puffball Tubes | Puffball Octopus | XP | +5% | +10% | +15% | +25% | +40% |

- 20 pets: every coral of page 1 of the Book can become one.
- You can take **1 pet, 2 from level 15 and 3 from level 30**.
- Only pets that are with you help you.

Saved: `S_Life` (potions), `S_Pets` (all of them, "id,id"), `S_PetsOn` (the ones with you).

## Models
Made in Blender (`~/Pictures/TheDeepIcons/pets25dec/pets.py`), asset 129020701718005. Legs, flippers and arms are single parts that `PetFollow` moves. Each model has `MountAt`, `MountHeight` and `MountTilt`: where the coral sits. A new coral model shows up on the pet by itself.

The pets are drawn on each player's own screen (`workspace.CurrentCamera.Pets`), so they cost the server nothing.
