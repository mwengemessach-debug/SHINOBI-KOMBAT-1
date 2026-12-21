extends Node3D
const Lore = preload("res://scripts/Schools.gd")
var style = 0
var parts = []
var mats = {}
var torso = Node3D.new()
var sword = Node3D.new()
var scarf = []
var phase = 0.0
var prev = 0.0
var run = 0.0
var axe = false
var ink = Color("171829")
var gold = Color("dfab58")
var cloth
var edge
var steel = Color("56627a")


func part(parent, at, dims, color, roundness = 0, tilt = 0.0, glow = false):
	var node = MeshInstance3D.new()
	var mesh
	if roundness == 1:
		mesh = SphereMesh.new()
		mesh.radial_segments = 14
		mesh.rings = 8
	elif roundness > 1:
		mesh = CylinderMesh.new()
		mesh.radial_segments = 10
		mesh.height = 1
		mesh.top_radius = 0.01 if roundness == 3 else 0.5
		mesh.bottom_radius = 0.44
	else:
		mesh = BoxMesh.new()
	var key = str(color) + str(glow)
	if not mats.has(key):
		var m = StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.42
		m.metallic = 0.33 if color == steel or color == gold else 0.06
		if glow:
			m.emission_enabled = true
			m.emission = color
			m.emission_energy_multiplier = 1.8
		mats[key] = m
	mesh.material = mats[key]
	node.mesh = mesh
	parent.add_child(node)
	node.position = at
	node.scale = dims
	node.rotation.z = tilt
	return node


func build(tint):
	axe = style in [1, 4, 8]
	cloth = Color(Lore.DYES[style]) if style >= 0 else tint
	edge = Color(Lore.LIGHT[style]) if style >= 0 else tint
	if style == 5:
		steel = Color("95b9ce")
	add_child(torso)
	add_child(sword)
	part(torso, Vector3(0, 37, 0), Vector3(54, 92, 48), ink, 1)
	part(torso, Vector3(3, 66, 0), Vector3(67, 49, 67), cloth, 1)
	for i in 5:
		part(
			torso,
			Vector3(0, 15 + i * 11, 0),
			Vector3(49 + i * 3, 12, 50 + i * 3),
			steel if i % 3 == 0 else ink,
			2
		)
		part(
			torso,
			Vector3(0, 12 + i * 11, 0),
			Vector3(50 + i * 3, 2, 51 + i * 3),
			gold if i == 0 else cloth,
			2
		)
	part(torso, Vector3(0, 51, 31), Vector3(10, 86, 5), cloth, 0, -0.52)
	part(torso, Vector3(0, 4, 0), Vector3(62, 13, 61), cloth, 2)
	part(torso, Vector3(11, 3, 31), Vector3(13, 13, 4), gold, 0, 0.78)
	for side in [-1, 1]:
		for i in 4:
			part(
				torso,
				Vector3(side * (26 + 3 * i), -4 - i * 10, 0),
				Vector3(15, 13, 52),
				cloth if i == 3 else ink,
				0,
				side * 0.21
			)
	part(torso, Vector3(6, 92, 0), Vector3(36, 37, 34), ink, 2)
	part(torso, Vector3(9, 112, 0), Vector3(42, 52, 42), ink, 1)
	part(torso, Vector3(15, 109, 0), Vector3(35, 39, 34), steel, 1)
	part(torso, Vector3(26, 116, 8), Vector3(21, 12, 28), ink, 1)
	part(torso, Vector3(28, 116, 15), Vector3(17, 3, 6), edge, 1, -0.18, true)
	for i in 3:
		part(torso, Vector3(30 - i, 108 - i * 5, 8), Vector3(12, 3, 23), ink, 0, -0.15)
	part(torso, Vector3(5, 126, 0), Vector3(51, 29, 50), cloth, 1)
	part(torso, Vector3(10, 124, 0), Vector3(53, 6, 52), gold, 2)
	for i in 4:
		part(torso, Vector3(-12 - i * 2, 117 - i * 6, 0), Vector3(18, 9, 45), ink, 0, -0.2)
	if axe:
		for side in [-1, 1]:
			part(torso, Vector3(16, 149, side * 14), Vector3(14, 58, 12), gold, 3, -0.55).rotation.x = (
				side * 0.39
			)
	else:
		for i in 6:
			part(
				torso,
				Vector3(-14 + i * 6, 139, 0),
				Vector3(15, 30 + i % 3 * 8, 17),
				Color(Lore.HAIR[style]),
				3,
				0.95 - i * 0.09
			)
	part(torso, Vector3(5, 89, 0), Vector3(52, 16, 51), cloth, 2)
	for i in 8:
		scarf.append(part(torso, Vector3(-24 - i * 14, 89, -8), Vector3(19, 13 - i, 4), cloth))
	for i in 4:
		var row = []
		for k in 2:
			var joint = Node3D.new()
			add_child(joint)
			row.append(joint)
			var w = (32 if i < 2 else 25) - (4 if k == 1 else 0)
			part(joint, Vector3(0, 0.5, 0), Vector3(w, 1.1, w), ink, 1)
			part(joint, Vector3(0, 0.52, 0), Vector3(w, 0.62, w), steel if k else cloth, 2)
			for t in [0.24, 0.72]:
				part(joint, Vector3(0, t, 0), Vector3(w + 2, 0.064, w + 2), gold, 2)
			part(joint, Vector3.ZERO, Vector3(w + 3, 0.42, w + 3), ink, 1)
		row.append(
			part(self, Vector3.ZERO, Vector3(42, 21, 24) if i < 2 else Vector3(22, 22, 22), ink, 1)
		)
		parts.append(row)
	part(sword, Vector3(0, 39, 0), Vector3(9, 182 if axe else 78, 9), ink, 2)
	for i in 7:
		part(sword, Vector3(0, -23 + i * 8, 0), Vector3(10, 3, 10), gold, 2)
	if axe:
		part(sword, Vector3(0, 117, 0), Vector3(17, 108, 15), gold, 3)
		for side in [-1, 1]:
			for i in 15:
				var u = (i - 7) / 7.0
				var outer = 58 - 21 * u * u
				var inner = minf(outer - 3, 35 * pow(absf(u), 0.6))
				var height = 113 + u * 54
				part(
					sword,
					Vector3(side * (outer + inner) / 2, height, 0),
					Vector3(outer - inner, 9, 10),
					steel if absf(u) > 0.23 else gold
				)
				part(
					sword,
					Vector3(side * outer, height, 0),
					Vector3(5, 11, 8),
					edge,
					0,
					side * u * 0.66,
					true
				)
		part(sword, Vector3(0, 113, 0), Vector3(31, 31, 21), ink, 1)
		part(sword, Vector3(0, 113, 0), Vector3(16, 16, 24), edge, 1, 0, true)
	else:
		part(sword, Vector3(0, 26, 0), Vector3(39, 6, 23), gold, 2)
		part(sword, Vector3(0, 95, 0), Vector3(12, 135, 6), steel)
		part(sword, Vector3(5, 95, 0), Vector3(4, 135, 4), edge, 0, 0, true)
		part(sword, Vector3(-1, 169, 0), Vector3(12, 30, 5), Color.WHITE, 3, 0.15, true)


func limb(i, a, b, c):
	for k in 2:
		var node = parts[i][k]
		var d = (b - a) if k == 0 else (c - b)
		node.position = a if k == 0 else b
		node.basis = (
			Basis(Quaternion(Vector3.UP, d.normalized()))
			* Basis.from_scale(Vector3(1, maxf(1, d.length()), 1))
		)
	parts[i][2].position = c + (Vector3(9, 0, 0) if i < 2 else Vector3.ZERO)


func pose(f):
	var dt = get_process_delta_time()
	position = Vector3(f.position.x - 640, 360 - f.position.y, 0)
	basis = Basis.from_scale(
		Vector3(f.face * (1.15 if axe else 1.0), 1.05 if style == 6 else 1.0, 1)
	)
	run = lerpf(run, 1.0 if absf(f.position.x - prev) > 0.2 else 0.0, 1 - exp(-dt * 16))
	prev = f.position.x
	phase += dt * (4 + run * 8)
	var u = clampf(1 - f.cd / maxf(0.01, f.duration), 0, 1)
	var swing = sin(u * PI)
	var wind = sin(minf(u * 2, 1) * PI)
	var cut = smoothstep(0.16, 0.47, u) * (1 - smoothstep(0.64, 1.0, u))
	var hip = Vector3(-6, 141 + sin(phase) * 3 - run * 10 - 12 * swing, 0)
	torso.position = hip
	torso.rotation.z = 0.28 if f.stun > 0 else -0.08 - run * 0.22 - swing * 0.22
	for i in 8:
		scarf[i].position.y = 88 + i * sin(phase - i * .4) - i * 1.3
	for i in 2:
		var s = 1 if i else -1
		var foot = Vector3(
			s * (49 + sin(phase) * run * 52),
			10 + maxf(0, s * cos(phase)) * run * 40 + absf(f.vy) * 0.042,
			s * 12
		)
		limb(
			i,
			hip + Vector3(s * 11, 0, s * 10),
			hip.lerp(foot, 0.5) + Vector3(21 + 13 * swing, 0, 0),
			foot
		)
	var hand = hip + Vector3(61 + 45 * cut - 35 * wind, 40 + 79 * wind - 14 * cut, 37)
	if f.guarding:
		hand = hip + Vector3(58, 85, 36)
	sword.position = hand
	sword.rotation.z = -0.55 + wind * 1.23 - cut * 1.17 if not f.guarding else 0.18
	var other = (
		hand + sword.transform.basis.y * (-35) if axe else hip + Vector3(40 - 65 * swing, 61, -30)
	)
	limb(2, hip + Vector3(12, 72, -23), hip + Vector3(7, 24, -37), other)
	limb(3, hip + Vector3(-5, 71, 27), hip + Vector3(8 + cut * 44, 22 + wind * 46, 41), hand)
