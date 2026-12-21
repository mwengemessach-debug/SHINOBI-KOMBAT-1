extends Node3D
const PANORAMAS: Array = [
	preload("res://assets/environments/ninomaru_teien.jpg"),
	preload("res://assets/environments/snowy_forest.jpg"),
	preload("res://assets/environments/autumn_forest_02.jpg"),
]
const STAGE_NAMES: Array = ["NINOMARU GARDEN", "SNOWY FOREST SHRINE", "AUTUMN CEDAR PASS"]
const FLOOR_TINTS: Array = [Color("ffffff"), Color("b8d4e8"), Color("dba06e")]
const SUN_COLORS: Array = [Color("ffd7a5"), Color("bbd7ff"), Color("ffad6b")]
const AMBIENT_COLORS: Array = [Color("c8ad93"), Color("7e98b7"), Color("a96e5c")]
var groups = {}
var rng = RandomNumberGenerator.new()
var petal_batch: MultiMesh
var petal_positions := PackedVector3Array()
var petal_angles := PackedFloat32Array()
var lantern_lights: Array = []
var stage_layers: Array = [null, null, null]
var sky_plane: MeshInstance3D
var sky_material: ShaderMaterial
var floor_material: ShaderMaterial
var stage_index := 0


func piece(pos, size, col, shape = 0, angle = 0.0):
	var key = col + str(shape)
	if not groups.has(key):
		groups[key] = []
	groups[key].append(Transform3D(Basis(Vector3.BACK, angle) * Basis.from_scale(size), pos))


func surface(flooring, tint):
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://scripts/Patina.gdshader")
	var path = (
		"res://assets/" + ("monastery_stone_floor" if flooring else "japanese_cedar_planks") + "_"
	)
	mat.set_shader_parameter("pigment", load(path + "diff_1k.jpg"))
	mat.set_shader_parameter("relief", load(path + "nor_gl_1k.jpg"))
	mat.set_shader_parameter("wear", load(path + "rough_1k.jpg"))
	mat.set_shader_parameter("deck", flooring)
	mat.set_shader_parameter("stain", tint)
	return mat


func bake(target: Node = null):
	var destination: Node = self if target == null else target
	for key in groups:
		var mesh
		match int(key.right(1)):
			0:
				mesh = BoxMesh.new()
			1, 2:
				mesh = CylinderMesh.new()
				mesh.top_radius = 0.008 if key.ends_with("1") else 0.5
				mesh.radial_segments = 9
				mesh.height = 1
			3:
				mesh = SphereMesh.new()
				mesh.radial_segments = 9
				mesh.rings = 5
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(key.left(6))
		if key.begins_with("ff"):
			mat.emission_enabled = true
			mat.emission = mat.albedo_color
			mat.emission_energy_multiplier = 1.6
		mesh.material = mat
		var batch = MultiMeshInstance3D.new()
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		if key.left(6) in ["451728", "31182a", "391932", "822531", "351918"]:
			mesh.material = surface(
				false, Color("9c4930") if key.begins_with("82") else Color("5b3026")
			)
		elif key.left(6) in ["ae6235", "ca7030"]:
			mat.metallic = 0.65
			mat.roughness = 0.35
		mm.mesh = mesh
		mm.instance_count = groups[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, groups[key][i])
		batch.multimesh = mm
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		destination.add_child(batch)
	groups.clear()


func lantern(x, y, z):
	piece(Vector3(x, y, z), Vector3(36, 55, 36), "ff6817", 3)
	for k in [-1, 1]:
		piece(Vector3(x, y + 25 * k, z), Vector3(28, 8, 28), "311728", 2)
	piece(Vector3(x, y - 42, z), Vector3(5, 30, 5), "af2224")
	var light = OmniLight3D.new()
	light.position = Vector3(x, y, z + 24)
	light.light_color = Color("ff681a")
	light.omni_range = 245
	light.light_energy = 1.45
	add_child(light)
	lantern_lights.append(light)


func _ready():
	rng.seed = 884
	var deck = StaticBody3D.new()
	var collider = CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = Vector3(1650, 20, 660)
	deck.position.y = -190
	deck.add_child(collider)
	add_child(deck)
	sky_plane = MeshInstance3D.new()
	sky_plane.mesh = QuadMesh.new()
	sky_plane.scale = Vector3(9800, 6500, 1)
	sky_plane.position.z = -6000
	sky_material = ShaderMaterial.new()
	sky_material.shader = preload("res://scripts/Valley.gdshader")
	sky_material.set_shader_parameter("panorama", load("res://assets/valley.jpg"))
	sky_plane.material_override = sky_material
	add_child(sky_plane)
	# The WorldEnvironment panorama is the 3D sky; keep the legacy quad only
	# for the manual safe-2D fallback.
	sky_plane.visible = false
	for side in [-1, 1]:
		piece(Vector3(side * 555, 55, -130), Vector3(52, 506, 55), "451728")
		for y in [-155, -105, 188, 239]:
			piece(Vector3(side * 555, y, -130), Vector3(64, 14, 68), "ae6235")
		piece(Vector3(side * 495, 243, -130), Vector3(198, 18, 42), "31182a")
		piece(Vector3(side * 450, 207, -130), Vector3(4, 74, 4), "392235")
		lantern(side * 450, 155, -130)
		lantern(side * 330, -83, -253)
		for h in [-157, 226]:
			for k in range(5):
				piece(Vector3(side * 555, h + k * 4, -130), Vector3(61, 2, 63), "ae6235")
		for i in range(9):
			piece(
				Vector3(side * 450, 135 + i * 5, -130),
				Vector3(39 - abs(4 - i) * 2, 1.3, 39 - abs(4 - i) * 2),
				"351918",
				2
			)
		for k in [-1, 1]:
			piece(Vector3(side * 555 + k * 17, 65, -100), Vector3(2, 310, 4), "ae6235")
		for k in range(9):
			piece(Vector3(side * 555, 60 + 14 * k, -99), Vector3(10, 10, 4), "ae6235", 0, 0.785)
	for i in range(-10, 11):
		piece(Vector3(i * 84, -127, -285), Vector3(16, 110, 16), "391932")
		piece(Vector3(i * 84, -68, -285), Vector3(24, 18, 24), "ca7030", 1)
	for y in [-88, -142]:
		piece(Vector3(0, y, -285), Vector3(1780, 13, 22), "822531")
	piece(Vector3(0, -207, 0), Vector3(2000, 45, 2000), "100f1a")
	var plane = MeshInstance3D.new()
	plane.mesh = PlaneMesh.new()
	plane.mesh.size = Vector2(2100, 1300)
	plane.position = Vector3(0, -180, 335)
	floor_material = surface(true, Color.WHITE)
	plane.material_override = floor_material
	add_child(plane)
	for x in range(-840, 840, 84):
		for side in [-1, 1]:
			piece(Vector3(x + 42, -117, -285), Vector3(5, 76, 7), "351918", 0, side * .94)
	for z in [-181, -175, 176, 182]:
		piece(Vector3(0, -179, z), Vector3(1600, 1, 2), "ae6235")
	bake()
	stage_layers[1] = _build_stage_layer(1)
	stage_layers[2] = _build_stage_layer(2)
	set_stage(0)
	var leaf = BoxMesh.new()
	leaf.size = Vector3(5, 1, 3)
	var pink = StandardMaterial3D.new()
	pink.albedo_color = Color("dd763d")
	leaf.material = pink
	petal_batch = MultiMesh.new()
	petal_batch.transform_format = MultiMesh.TRANSFORM_3D
	petal_batch.mesh = leaf
	petal_batch.instance_count = 32
	var petal_node := MultiMeshInstance3D.new()
	petal_node.multimesh = petal_batch
	petal_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(petal_node)
	for i in petal_batch.instance_count:
		var p := Vector3(rng.randf_range(-750, 750), rng.randf_range(-180, 480), rng.randf_range(-550, 65))
		var angle := rng.randf_range(-PI, PI)
		petal_positions.append(p)
		petal_angles.append(angle)
		petal_batch.set_instance_transform(i, _petal_transform(p, angle))


func _build_stage_layer(index: int) -> Node3D:
	var layer := Node3D.new()
	add_child(layer)
	groups.clear()
	if index == 1:
		# Snow-covered pine silhouettes sit behind the playable lane.
		for x in [-760, -520, 520, 760]:
			var z := -385.0 if absf(x) > 600 else -470.0
			piece(Vector3(x, -15, z), Vector3(23, 170, 23), "53483e", 2)
			for tier in 4:
				var width := 132.0 - tier * 24.0
				var y := 42.0 + tier * 47.0
				piece(Vector3(x, y, z), Vector3(width, 88, width), "31515b", 1)
				piece(Vector3(x, y + 27, z), Vector3(width * 0.68, 29, width * 0.68), "d9e8ef", 3)
		for x in range(-840, 841, 140):
			piece(Vector3(x, -164, -330), Vector3(116, 34, 62), "d9e8ef", 3)
	else:
		# Autumn canopies and old trunks frame the firelit pass.
		for x in [-800, -610, 610, 800]:
			var z := -370.0 if absf(x) > 700 else -455.0
			piece(Vector3(x, 8, z), Vector3(24, 200, 24), "422820", 2)
			for offset in [-65, 0, 65]:
				piece(Vector3(x + offset * 0.35, 124 + absf(offset) * 0.28, z), Vector3(116, 93, 103), "8d3d2e", 3)
				piece(Vector3(x + offset * 0.4, 175 + absf(offset) * 0.18, z - 4), Vector3(77, 58, 75), "c66a32", 3)
	bake(layer)
	layer.visible = false
	return layer


## Changes only cached resources and visibility; stage transitions never
## rebuild the backdrop or download assets during a fight.
func set_stage(index: int, panorama: PanoramaSkyMaterial = null) -> Dictionary:
	stage_index = posmod(index, PANORAMAS.size())
	var texture: Texture2D = PANORAMAS[stage_index]
	if panorama != null:
		panorama.panorama = texture
	if sky_material != null:
		sky_material.set_shader_parameter("panorama", texture)
	if floor_material != null:
		floor_material.set_shader_parameter("stain", FLOOR_TINTS[stage_index])
	for i in range(1, stage_layers.size()):
		if stage_layers[i] != null:
			stage_layers[i].visible = i == stage_index
	for light in lantern_lights:
		light.light_color = Color("ff681a") if stage_index != 1 else Color("9acaff")
		light.light_energy = 1.25 if stage_index == 1 else 1.45
	return {
		"name": STAGE_NAMES[stage_index],
		"sun": SUN_COLORS[stage_index],
		"ambient": AMBIENT_COLORS[stage_index],
		"energy": 1.55 if stage_index == 1 else 1.75,
		"ambient_energy": 0.56 if stage_index == 1 else 0.5,
	}


func _process(dt):
	for i in petal_positions.size():
		var p: Vector3 = petal_positions[i]
		p += Vector3(42.0 + 27.0 * sin(p.y * 0.04), -48.0, 0.0) * dt
		if p.y < -180.0:
			p.y = 510.0
		if p.x > 780.0:
			p.x = -780.0
		petal_positions[i] = p
		petal_angles[i] += dt * 1.4
		petal_batch.set_instance_transform(i, _petal_transform(p, petal_angles[i]))


func _petal_transform(pos: Vector3, angle: float) -> Transform3D:
	var basis := Basis(Vector3.RIGHT, angle) * Basis(Vector3.FORWARD, angle * 0.72)
	return Transform3D(basis, pos)
