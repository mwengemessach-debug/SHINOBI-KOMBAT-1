extends Node3D
var ring = MeshInstance3D.new()
var age = 0.0
var keys = []
var strength = 1.0


func fire(target, direction, damage, blocked):
	position = Vector3(target.position.x - 640 - direction * 32, 515 - target.position.y, 78)
	strength = 0.45 if blocked else clampf(damage / 16.0, 0.6, 1.5)
	if ResourceLoader.exists("res://assets/Pulse.gd"):
		keys = load("res://assets/Pulse.gd").KEYS
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("77edff" if blocked else "ffcb55")
	ring.mesh = TorusMesh.new()
	ring.mesh.outer_radius = 1
	ring.mesh.inner_radius = 0.97
	ring.mesh.ring_segments = 6
	ring.rotation.x = PI / 2
	ring.material_override = mat
	add_child(ring)
	var spark = CPUParticles3D.new()
	spark.mesh = BoxMesh.new()
	spark.mesh.size = Vector3(4, 14, 3)
	spark.mesh.material = mat
	spark.amount = 23
	spark.one_shot = true
	spark.explosiveness = 1
	spark.lifetime = 0.38
	spark.spread = 180
	spark.gravity = Vector3.DOWN * 490
	spark.initial_velocity_min = 165
	spark.initial_velocity_max = 480 * strength
	spark.angular_velocity_max = 360
	add_child(spark)
	spark.emitting = true
	if damage >= 13 and not blocked:
		for i in 6:
			var body = RigidBody3D.new()
			var shard = MeshInstance3D.new()
			shard.mesh = BoxMesh.new()
			shard.mesh.size = Vector3(9, 6, 7)
			var shape = CollisionShape3D.new()
			shape.shape = BoxShape3D.new()
			shape.shape.size = shard.mesh.size
			body.add_child(shape)
			body.add_child(shard)
			body.position = Vector3(i * 12 - 30, -110, 0)
			body.linear_velocity = Vector3(
				randf_range(-160, 160), randf_range(150, 330), randf_range(-110, 110)
			)
			body.angular_velocity = Vector3(7, 12, i)
			add_child(body)


func _process(dt):
	age += dt
	var t = minf(age / 0.42, 1)
	var key = keys[int(t * 36)] if keys.size() == 37 else Vector3(105 * t, 105 * t, 1 - t)
	ring.scale = Vector3.ONE * maxf(0.01, key.x * strength)
	ring.material_override.albedo_color.a = key.z
	if age > 0.94:
		queue_free()
