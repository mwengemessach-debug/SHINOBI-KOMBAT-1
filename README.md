# Shinobi Storm — 3D Legends

The 3D edition of Shinobi Storm (package com.shinobistorm.game, version 5.0): a mobile-first, side-on 3D arena fighter in Godot 4.4.1 carrying the upgraded v4.0 cast — six legend portraits, weapons, arts and the six-chapter story. Fighters move on a 2.5D lane while the camera, rigged characters, stages, impacts and lighting are 3D. It takes broad genre cues from cinematic fighters and anime; the fighters, names and story are original.

## Run Locally

1. Install Godot 4.4.1. ImageMagick (`convert`) is only needed if regenerating the panorama assets.
2. From the project root, run `bash fetch-models.sh`, `bash tools/bake.sh` and `bash tools/valley.sh`.
3. Import `project.godot` in Godot and press F5.

The roster is the original Shinobi Storm cast: six legends (Shigure, Homura, Raiden, Yuki, Tetsu, Akari) with distinct 3D silhouettes, weapons, palette/gear customization and animated attacks, plus the Ashen Hand bosses Kuroba, Shiranui and Onibi as story rivals. KayKit Adventurers provides five CC0 rigged base models and 76 shared clips; the project customizes them in-game. Poly Haven CC0 panoramas and PBR textures provide three rotating stages. `asset_list.md` records the sources and licenses.

## Controls

Keyboard: A/D move, W jump, S guard, J light, K heavy, L long strike, U assist, F fatal, B break during stun. Double-tap A or D to dash. Touch uses the on-screen pad and buttons. Story is six Emberfall chapters with dialogue; win three rival duels and the chapter boss to free the next legend, with progress saved between sessions. Duel is first to two rounds; Waves add a stronger rival every fifth fight; Trials have fixed objectives.

## Performance

The Android renderer uses OpenGL Compatibility. Combat uses a 2.5D lane with gravity, directional hit momentum, launches, arena-wall rebound and landing animations; hit fragments use 3D rigid bodies. Models are cached, static stage props are batched with MultiMesh, environment assets are local (no network loading during a match), and Wave progression reuses fighter nodes and prebuilt stages. CI import, headless launch and gameplay checks run on pushes. Run `godot --headless --path . --script res://tools/wave_transition_test.gd` for the 15-wave and physics regression checks. Real-device frame-time validation is still required before making a no-lag guarantee.

## Collaboration

Public repository: https://github.com/mwengemessach-debug/shinobi-storm

Use feature branches and keep commits focused. CI builds a debug-signed Android APK and gameplay screenshots. Never commit release keystores, passwords, local `.godot` caches or personal tokens. Model assets and licenses are tracked for reproducible checkouts.
