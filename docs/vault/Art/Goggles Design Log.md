---
tags: [art, goggles]
---
# Goggles Design Log
Back to [[00 The Deep - Home]] · Stats: [[Economy & Shop]]

Designed one by one, like the picks.
- [x] Snorkel Mask (basic) — see below
- [ ] Clear Goggles (+15 s)
- [ ] Reef Visor (+30 s)
- [ ] Glow Goggles (+50 s)
- [ ] Abyssal Helmet (Robux, +120 s)

## How goggles are shown
Models live in `ReplicatedStorage.GoggleModels/<goggleId>`; each part stores its offset from the head centre in `RelCF` (built for a 1.2-stud head, `RefHead` attribute). `ServerScriptService.GoggleVisuals` welds the equipped pair to the character's Head and scales it to fit that avatar's head. Icons are `T.Images.goggles_<id>`.

## ✅ Snorkel Mask (starter)
- Navy silicone skirt, coral frame, tinted glass lens, navy head strap with a coral keeper clip.
- J-shaped navy snorkel up the side of the head with an orange top and mouthpiece.
- Plain colours (no texture) to read as a cheap starter mask; matches the UI palette.
- Model asset 70594369549122 · icon image 88713238010430.
