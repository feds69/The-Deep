---
tags: [tech, pipeline]
---
# Blender to Roblox Pipeline
Back to [[00 The Deep - Home]]

Blender file: `~/Pictures/TheDeepIcons/models/TheDeep_props.blend` (collections per asset).

1. **Model** in Blender (1 unit = 1 stud, Z up). Split parts by colour/material — one mesh per colour.
2. **Hero items**: UV unwrap (Smart UV), bake an *Emission* shader (gradient × noise × AO crevices + pointiness highlights) to a 1024 PNG with Cycles.
3. **Export FBX** to `~/Pictures/TheDeepIcons/models/` (−Z forward, Y up, smoothing = Face). Keep each mesh under ~20k tris.
4. **Upload** with Open Cloud `POST /assets/v1/assets` (Model for FBX, Decal for PNG). The folder `~/Pictures/TheDeepIcons` is approved in Studio MCP permissions.
5. Poll `/assets/v1/operations/<id>` for the asset ID. For decals, load the decal in Studio to get the **image** ID.
6. **Insert** with InsertService, set Color/Material/TextureID, weld to the tool Handle, store offsets as `RelCF`.
7. **Icon**: orthographic EEVEE render with transparent background → crop + dark outline (and soft glow for the coral pick) in Blender → upload as Decal → add to `T.Images`.

Notes: FBX imports mirrored on X — rotate 180° around the handle axis if a pick is asymmetric.

**Keep it light:** coral branches, plants and other repeated pieces look the same with a third of the triangles (Blender: Weld, then Decimate 0.33 to 0.45, then stretch back to the old box so size and place don't move). Never decimate walls, frames or round roofs. Swap in Studio with `MeshPart:ApplyMesh`, then set Size and CFrame again.
