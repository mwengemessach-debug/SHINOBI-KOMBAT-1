#!/bin/sh
set -eu
mkdir -p assets
for name in Rogue Rogue_Hooded; do
 curl -fsSL --retry 3 "https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/672074b73ba276876a19e8816ecdc5241817ab47/addons/kaykit_character_pack_adventures/Characters/gltf/$name.glb" -o "assets/$name.glb"
done
