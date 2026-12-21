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

if [ ! -s "$dest/LICENSE-KAYKIT.txt" ]; then
	curl -fsSL --retry 3 \
		"https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0/$revision/LICENSE.txt" \
		-o "$dest/LICENSE-KAYKIT.txt"
fi
