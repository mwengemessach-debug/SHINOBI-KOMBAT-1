set -eu
mkdir -p assets
curl --retry 3 -fsSL https://github.com/mwengemessach-debug/SHINOBI-KOMBAT-1/releases/download/v7-test-18/valley.jpg -o assets/valley.jpg
for set in monastery_stone_floor japanese_cedar_planks; do
 for channel in diff nor_gl rough; do
  name=${set}_${channel}_1k.jpg
  curl -fsSL --retry 3 https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/$set/$name -o assets/$name
 done
done
