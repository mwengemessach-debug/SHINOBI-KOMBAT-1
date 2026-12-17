set -euo pipefail
project=$PWD
b=$(mktemp -d)
cp tools/{bake.gd,curves.cpp} "$b"
mkdir -p assets
cd "$b"
# Native extensions run in a separate temporary authoring project, not on phones.
curl -fsSL --retry 2 https://github.com/TokisanGames/Terrain3D/releases/download/v1.0.2-stable/Terrain3D_v1.0.2-stable.zip -o t.zip
curl -fsSL --retry 2 https://github.com/Zylann/godot_voxel/releases/download/v1.4.1x/GodotVoxelExtension.zip -o v.zip
unzip -qo t.zip; unzip -qo v.zip
find . -name '*.gdextension'
echo 'config_version=5' > project.godot
mkdir -p .godot
find . -name '*.gdextension' |sed 's|^./|res://|' >.godot/extension_list.cfg
timeout 55 godot --headless --script bake.gd
cp ridge.res "$project/assets/"
curl -fsSL --retry 2 https://github.com/guillaumeblanc/ozz-animation/archive/refs/tags/0.17.0.tar.gz | tar xz --wildcards '*/include/*'
curl -fsSL https://raw.githubusercontent.com/effekseer/Effekseer/b5700082b49bc5f919610880dafddc90211a9a4e/Dev/Cpp/Effekseer/Effekseer/Parameter/Effekseer.Easing.h | sed -n '/float getEaseOutCubic(float t) const/,/^\s*}/p' | sed 's/) const/)/' >ease.h
g++ -std=c++17 -Iozz-animation-0.17.0/include curves.cpp -o curves
./curves > "$project/assets/Pulse.gd"
curl -fsSL https://raw.githubusercontent.com/RodZill4/material-maker/8ab66fa760e241a125cfcacf54a204778d349f51/addons/material_maker/nodes/noise_white.mmg -o noise.json
python3 - "$project" <<'PY'
import sys,json,pathlib
root=pathlib.Path(sys.argv[1]);code='\n'.join(json.load(open('noise.json'))['shader_model']['global'])
(root/'assets/Stone.gdshader').write_text((root/'tools/stone.txt').read_text().replace('// MM_NODE',code))
PY
