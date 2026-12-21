#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$root"

revision=672074b73ba276876a19e8816ecdc5241817ab47
base="https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/$revision/addons/kaykit_character_pack_adventures/Characters/gltf"
dest="assets/characters"
mkdir -p "$dest"

for name in Barbarian Knight Mage Rogue Rogue_Hooded; do
	if [ ! -s "$dest/$name.glb" ]; then
		curl -fsSL --retry 3 "$base/$name.glb" -o "$dest/$name.glb"
	fi
done

# Godot's GLTF importer can resolve these named sidecar sheets directly,
# avoiding an uncompressed fallback for the embedded GLB images.
for pair in "Barbarian barbarian" "Knight knight" "Mage mage" "Rogue rogue" "Rogue_Hooded rogue"; do
	read -r model texture <<< "$pair"
	out="$dest/${model}_${texture}_texture.png"
	if [ ! -s "$out" ]; then
		curl -fsSL --retry 3 "$base/${texture}_texture.png" -o "$out"
	fi
done

if [ ! -s "$dest/LICENSE-KAYKIT.txt" ]; then
	curl -fsSL --retry 3 \
		"https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/$revision/LICENSE.txt" \
		-o "$dest/LICENSE-KAYKIT.txt"
fi
