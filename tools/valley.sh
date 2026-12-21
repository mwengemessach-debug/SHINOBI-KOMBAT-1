#!/usr/bin/env bash
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
mkdir -p assets assets/environments
if [ ! -s assets/valley.jpg ]; then
	curl --retry 3 -fsSL https://github.com/mwengemessach-debug/SHINOBI-KOMBAT-1/releases/download/v7-test-18/valley.jpg -o assets/valley.jpg
fi
for set in monastery_stone_floor japanese_cedar_planks; do
	for channel in diff nor_gl rough; do
		name=${set}_${channel}_1k.jpg
		if [ ! -s "assets/$name" ]; then
			curl -fsSL --retry 3 "https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/$set/$name" -o "assets/$name"
		fi
	done
done

# CC0 equirectangular HDRIs provide distinct environments; store small LDR
# panoramas in the game so runtime has no network dependency.
for id in ninomaru_teien snowy_forest autumn_forest_02; do
	out="assets/environments/${id}.jpg"
	if [ ! -s "$out" ]; then
		tmp="$(mktemp --suffix=.jpg)"
		trap 'rm -f "$tmp"' EXIT
		curl -fsSL --retry 3 "https://dl.polyhaven.org/file/ph-assets/HDRIs/extra/Tonemapped%20JPG/${id}.jpg" -o "$tmp"
		convert "$tmp" -resize 1536x768^ -gravity center -extent 1536x768 -strip -quality 88 "$out"
		rm -f "$tmp"
		trap - EXIT
	fi
done
