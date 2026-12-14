extends Node3D
var arm
var scarf
var cloth = StandardMaterial3D.new()


func part(p, s, mat):
	var box = MeshInstance3D.new()
	box.mesh = BoxMesh.new()
	box.position = p
	box.scale = s
	box.material_override = mat
	add_child(box)
	return box


func build(color):
	cloth.albedo_color = color
	var ink = StandardMaterial3D.new()
	ink.albedo_color = Color("191932")
	var glow = StandardMaterial3D.new()
	glow.albedo_color = Color.WHITE
	for side in [-1, 1]:
		part(Vector3(side * 20, 42, 0), Vector3(23, 86, 29), ink).rotation.z = side * 0.33
		part(Vector3(side * 34 + 4, 7, 0), Vector3(34, 14, 36), ink)
	part(Vector3(0, 111, 0), Vector3(54, 63, 38), cloth)
	part(Vector3(0, 89, 0), Vector3(59, 14, 42), ink)
	part(Vector3(5, 165, 0), Vector3(50, 48, 43), ink)
	part(Vector3(5, 177, 0), Vector3(53, 9, 46), cloth)
	part(Vector3(20, 166, 23), Vector3(17, 5, 4), glow).rotation.z = 0.14
	part(Vector3(20, 166, -23), Vector3(17, 5, 4), glow).rotation.z = 0.14
	for i in 5:
		part(Vector3(i * 10 - 19, 190 + i % 2 * 7, 0), Vector3(12, 28, 36), ink).rotation.z = 0.56
	scarf = part(Vector3(-55, 148, -12), Vector3(103, 13, 9), cloth)
	arm = part(Vector3(20, 126, 0), Vector3(60, 19, 55), ink)
	part(Vector3(-30, 116, -12), Vector3(26, 57, 25), ink).rotation.z = -0.45


func pose(f):
	position = Vector3(f.position.x - 640, 360 - f.position.y, 0)
	rotation.y = 0.0 if f.face == 1 else PI
	rotation.z = f.face * 0.19 if f.stun > 0 else 0.0
	arm.scale.x = max(60, f.reach) if f.cd > 0.13 else 60
	arm.position.x = arm.scale.x / 2 - 10
	scarf.rotation.z = -0.18 + sin(Time.get_ticks_msec() * 0.009) * 0.09
	cloth.albedo_color = Color.WHITE if f.stun > 0 else f.tint
