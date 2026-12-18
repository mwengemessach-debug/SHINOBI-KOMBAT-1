extends Node3D
var groups = {}
var rng = RandomNumberGenerator.new()
var petals = []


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


func bake():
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
		add_child(batch)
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


func _ready():
	rng.seed = 884
	var deck = StaticBody3D.new()
	var collider = CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = Vector3(1650, 20, 660)
	deck.position.y = -190
	deck.add_child(collider)
	add_child(deck)
	var sky = MeshInstance3D.new()
	sky.mesh = QuadMesh.new()
	sky.scale = Vector3(9800, 6500, 1)
	sky.position.z = -6000
	var m = ShaderMaterial.new()
	m.shader = preload("res://scripts/Valley.gdshader")
	m.set_shader_parameter("panorama", load("res://assets/valley.jpg"))
	sky.material_override = m
	add_child(sky)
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
	plane.material_override = surface(true, Color.WHITE)
	add_child(plane)
	for x in range(-840, 840, 84):
		for side in [-1, 1]:
			piece(Vector3(x + 42, -117, -285), Vector3(5, 76, 7), "351918", 0, side * .94)
	for z in [-181, -175, 176, 182]:
		piece(Vector3(0, -179, z), Vector3(1600, 1, 2), "ae6235")
	bake()
	var leaf = BoxMesh.new()
	leaf.size = Vector3(5, 1, 3)
	var pink = StandardMaterial3D.new()
	pink.albedo_color = Color("dd763d")
	leaf.material = pink
	for i in 48:
		var p = MeshInstance3D.new()
		p.mesh = leaf
		p.position = Vector3(
			rng.randf_range(-750, 750), rng.randf_range(-180, 480), rng.randf_range(-550, 65)
		)
		add_child(p)
		petals.append(p)


func _process(dt):
	for p in petals:
		p.position += Vector3(42 + 27 * sin(p.position.y * .04), -48, 0) * dt
		p.rotate_x(dt * 3)
		p.rotate_z(dt * 1.4)
		if p.position.y < -180:
			p.position.y = 510
		if p.position.x > 780:
			p.position.x = -780
