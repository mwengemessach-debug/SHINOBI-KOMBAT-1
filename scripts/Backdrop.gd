extends Node3D
var groups = {}
var rng = RandomNumberGenerator.new()
var petals = []


func piece(pos, size, col, shape = 0, angle = 0.0):
	var key = col + str(shape)
	if not groups.has(key):
		groups[key] = []
	groups[key].append(Transform3D(Basis(Vector3.BACK, angle) * Basis.from_scale(size), pos))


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
		if (
			key.left(6) in ["302332", "452836", "362535"]
			and ResourceLoader.exists("res://assets/Stone.gdshader")
		):
			var stone = ShaderMaterial.new()
			stone.shader = load("res://assets/Stone.gdshader")
			stone.set_shader_parameter("stone", mat.albedo_color)
			mesh.material = stone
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
	light.light_energy = 3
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
	m.shader = preload("res://scripts/Sunset.gdshader")
	sky.material_override = m
	add_child(sky)
	if ResourceLoader.exists("res://assets/ridge.res"):
		var ridge = MeshInstance3D.new()
		ridge.mesh = load("res://assets/ridge.res")
		add_child(ridge)
	else:
		for j in 3:
			for i in range(-14, 15):
				piece(
					Vector3(i * 248, -650, -4200 + j * 960),
					Vector3(1150, rng.randf_range(740, 1480) - j * 130, 980),
					["96505b", "5e3854", "352846"][j],
					1,
					rng.randf_range(-0.26, 0.26)
				)
	for x in [-1220, -675, 675, 1160]:
		var z = -1440 if abs(x) > 900 else -1130
		var y = 230 if abs(x) > 900 else 90
		piece(Vector3(x, y - 415, z), Vector3(235, 800, 245), "311f36")
		piece(Vector3(x, y + 60, z), Vector3(9, 195, 9), "20192c", 2)
		for j in 5:
			var w = 334 + j * 28
			piece(Vector3(x, y - j * 99, z), Vector3(w, 100, w), "201c32", 1)
			piece(Vector3(x, y - j * 99 - 47, z), Vector3(w, 8, w), "b45733", 2)
			for k in range(-4, 5):
				piece(
					Vector3(x + k * 25, y - j * 99 - 70, z + 124),
					Vector3(15, 27, 4),
					"ff7627" if rng.randf() > .33 else "613333"
				)
	for side in [-1, 1]:
		for i in 145:
			piece(
				Vector3(
					side * rng.randf_range(575, 1200),
					rng.randf_range(-200, 20),
					rng.randf_range(-1080, -670)
				),
				Vector3(212, 63, 145),
				["6f1e36", "982d36", "481a35"][i % 3],
				3
			)
		var x = side * 330
		piece(Vector3(x, 0, -826), Vector3(62, 765, 62), "881c19", 2)
		for y in [-150, -35, 240, 330]:
			piece(Vector3(x, y, -826), Vector3(75, 26, 75), "24172a", 2)
		piece(Vector3(side * 485, 382, -826), Vector3(218, 38, 98), "20172a", 0, side * 0.17)
		piece(Vector3(side * 555, 55, -130), Vector3(52, 506, 55), "451728")
		for y in [-155, -105, 188, 239]:
			piece(Vector3(side * 555, y, -130), Vector3(64, 14, 68), "ae6235")
		piece(Vector3(side * 495, 243, -130), Vector3(198, 18, 42), "31182a")
		piece(Vector3(side * 450, 207, -130), Vector3(4, 74, 4), "392235")
		lantern(side * 450, 155, -130)
		lantern(side * 330, -83, -253)
	piece(Vector3(0, 350, -826), Vector3(1090, 48, 108), "ae2517")
	piece(Vector3(0, 365, -826), Vector3(820, 40, 126), "211828")
	piece(Vector3(0, 248, -826), Vector3(920, 26, 58), "951d17")
	piece(Vector3(0, 291, -826), Vector3(59, 96, 32), "ab6136")
	piece(Vector3(0, 291, -804), Vector3(46, 83, 15), "21182a")
	for i in range(-10, 11):
		piece(Vector3(i * 84, -127, -285), Vector3(16, 110, 16), "391932")
		piece(Vector3(i * 84, -68, -285), Vector3(24, 18, 24), "ca7030", 1)
	for y in [-88, -142]:
		piece(Vector3(0, y, -285), Vector3(1780, 13, 22), "822531")
	piece(Vector3(0, -207, 0), Vector3(2000, 45, 2000), "100f1a")
	for j in range(-5, 13):
		for i in range(-6, 7):
			piece(
				Vector3(i * 172 + j % 2 * 86, -186, j * 72),
				Vector3(170, 12, 70),
				["302332", "452836", "362535"][rng.randi_range(0, 2)]
			)
	for z in [-180, 180]:
		piece(Vector3(0, -179, z), Vector3(1600, 2, 5), "bf733a")
	bake()
	var leaf = BoxMesh.new()
	leaf.size = Vector3(8, 2, 5)
	var pink = StandardMaterial3D.new()
	pink.albedo_color = Color("ff9588")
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
