---
tags: [art, pickaxe]
---
# Pickaxe Design Log
Back to [[00 The Deep - Home]] · Mechanics: [[Mining]] · Prices: [[Economy & Shop]]

How picks are shown: models live in `ReplicatedStorage.PickModels/<pickId>`; each part stores its offset from the tool Handle in the `RelCF` attribute. `Coral Pick.PickVisuals` swaps the model when the player's `Pick` attribute changes. Icons are `T.Images.pick_<id>`.

## ✅ Coral Pick (starter, power 1)
- Reference: yellow porous coral pickaxe with blue coral tips, spiral, branches, knob.
- Built in Blender: swept crescent head, voxel-remeshed so it's one surface, round pores, blue spiral wrapping the handle, stubby branches, lumpy knob.
- Baked texture (dark pores, light edges, orange→gold, navy→cyan).
- FX: soft pulsing cyan light, drifting motes, tip glints, swing trail.
- 2 meshes × 15k tris.

## ✅ Abyss Trident (Robux, power 15)
- Original design (not Aquaman's): brushed gold, leaf-shaped centre spear, swept outer prongs with barbs, swept fins, gold rings, deep-blue enamel grip, spiked butt, pearl set in the head. ~5.5 studs.
- No aura. Power shown through hits: gold/cyan shockwave ring, gold sparks, deep thud, camera kick on break.
- Gold uses Metal material + baked brushed texture.
- **v2 (18 Nov):** shaft made 1.6× longer (gold now ~6.8 studs). Model asset 94516848697806.

## ✅ Shell Pick (power 2)
- Original design (no reference): a conch shell lashed to driftwood.
- Head: conch spire on one side as the pick point (helical growth ridges, crown knobs), flared shell lip on the other side as the blade, pink inner lip + aperture.
- Handle: driftwood with baked grain, twine-wrapped grip and lashing over the shell, small shell pommel.
- Baked textures: shell (cream→peach with brown growth bands, dark crevices) and wood.
- No glow FX — it's a plain early-game tool.
- Model asset 115045610375004.
## ⏳ Pearl Pick (power 3)
## ⏳ Abyss Pick (power 5)
## ⏳ Song Pick (power 8)
