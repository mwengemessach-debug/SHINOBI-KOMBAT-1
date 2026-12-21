# Character customization

The roster uses the five rigged KayKit Adventurers GLBs under CC0. Models are assigned by weapon silhouette and recolored through `scripts/Cloth.gdshader`; the imported rigs share a skeleton and 76 clips. The original GLBs are preserved in `assets/characters/` so future contributors can replace or remodel them.

## Edit a fighter

1. Choose the closest base model in `scripts/AnimatedRig.gd` and keep the `hand.r`/`handslot.r` bone names intact.
2. Add or reshape armor, hair, masks and weapon meshes in Blender. Keep the finished fighter under 20k triangles and its texture atlas at 1K or smaller for Android.
3. Export a GLB with its armature and animations. Verify it imports in Godot and still contains `Skeleton3D`, `AnimationPlayer`, `head`, `hand.r` and `handslot.r`.
4. Add the asset's exact source and license to `asset_list.md`; never add copyrighted characters or unlicensed model files.

Current 3D model routing: Shigure (katana), Homura (great axe), Raiden (greatsword), Yuki (frost greatsword), Tetsu (great axe), Akari (twin blades), Kuroba (crow blade), Shiranui (paper staff), Onibi (lantern axe). Palette, accessory and animation choices stay data-driven by `style` in scripts/AnimatedRig.gd and scripts/Schools.gd.
