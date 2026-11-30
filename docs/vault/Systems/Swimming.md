---
tags: [system]
---
# Swimming
Back to [[00 The Deep - Home]] · Script: `StarterPlayer.StarterCharacterScripts.TidalSwim` (v4)

## How it works
- Humanoid is put in the **Physics** state while underwater.
- Movement: `LinearVelocity` (world, vector) + `AlignOrientation` on an attachment in the HumanoidRootPart.
- Facing is horizontal (yaw-limited turning); pitch capped at ±60°.
- Surface spring holds the body at `SURFACE_Y = -0.9`. Space at the surface = leap out.
- Leaves swim mode on a leap or when standing on shallow floor (`EXIT_DEPTH = 2.4`).
- Animation in `Stepped` with smoothed joint transforms: front crawl, treading, dash barrel roll.

## Tuning
| Constant | Value |
|---|---|
| SPEED | 15 |
| DASH_SPEED | 34 |
| ACCEL / DECEL | 3.0 / 1.8 |
| SwimSpeedMult | VIP pass ×1.25 |

## Input (important)
The game uses Roblox's **new Input Action System** — there is no PlayerModule. The swim script reads:
1. `CharacterContext.MoveAction` (Vector2, y = forward) and `JumpAction`
2. fallback: legacy controls `GetMoveVector()`
3. fallback: `Humanoid.MoveDirection`

This was the cause of the "I float and WASD does nothing" bug. Verified: holding forward moves ~18 studs in 1.5 s.

Test hooks: attributes `TestMove`, `TestVert`; debug `DbgMove`; state attribute `Swimming`.
