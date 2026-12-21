## Characters

The five base GLB characters in `assets/characters/` are KayKit Adventurers 1.0 by Kay Lousberg, CC0 1.0. Each GLB embeds its texture atlas and 76 shared humanoid clips. Godot sidecar copies use the imported names `<Model>_<texture>_texture.png` so Android imports avoid an uncompressed fallback. The models are customized in-game with per-fighter materials, silhouettes and weapon choices. The license file is retained beside them.

- Source pack and license: https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/tree/672074b73ba276876a19e8816ecdc5241817ab47
- Models: Barbarian, Knight, Mage, Rogue, Rogue_Hooded
- Local fetch: `bash fetch-models.sh`

These assets are stylized, rigged game models rather than photoreal scans. The game adds realistic lighting and textured stages while keeping model and draw-call budgets appropriate for Android.

## Environments

`tools/valley.sh` prepares the generated cedar-valley arena, three 1536x768 tonemapped panoramas derived from Poly Haven HDRIs (Ninomaru Teien, Snowy Forest, Autumn Forest 02), and 1K PBR materials. Poly Haven assets are CC0. The source panorama is a project-created background; environment panoramas are stored with the project and never fetched during play.

- https://polyhaven.com/a/ninomaru_teien
- https://polyhaven.com/a/snowy_forest
- https://polyhaven.com/a/autumn_forest_02
- PBR materials: https://polyhaven.com/a/monastery_stone_floor and https://polyhaven.com/a/japanese_cedar_planks

Environment maps are stored at 1K; use one active panorama at a time and keep stage geometry batched to avoid transition-time spikes.
