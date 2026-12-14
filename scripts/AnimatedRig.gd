extends Node3D
var animator: AnimationPlayer
var previous_x = 0.0
var previous_cd = 0.0
var current = ""
var speed = 0.0
var initialized = false


func build(color):
	var model = (
		load(
			(
				"res://assets/"
				+ ("Rogue_Hooded" if color.r > 0.9 and color.g < 0.3 else "Rogue")
				+ ".glb"
			)
		)
		. instantiate()
	)
	add_child(model)
	model.scale = Vector3.ONE * 127
	animator = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip in ["Running_A", "Unarmed_Idle", "Jump_Idle", "Blocking"]:
		animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		var part = mesh.name.to_lower()
		if "knife" in part or "crossbow" in part or "throwable" in part:
			mesh.hide()
			continue
		for index in mesh.mesh.get_surface_count():
			var base = mesh.mesh.surface_get_material(index)
			if not base is StandardMaterial3D:
				continue
			var material = base.duplicate()
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
			if "body" in part or "cape" in part or "arm" in part:
				material.emission_enabled = true
				material.emission = color
				material.emission_energy_multiplier = 0.42 if "cape" in part else 0.19
				material.albedo_color = Color.WHITE.lerp(color, 0.48)
			mesh.set_surface_override_material(index, material)


func pose(f):
	var dt = maxf(get_process_delta_time(), 0.001)
	var target = Vector3(f.position.x - 640, 360 - f.position.y, 0)
	var yaw = f.face * 1.22
	if not initialized:
		position = target
		rotation.y = yaw
		previous_x = f.position.x
		initialized = true
	position = position.lerp(target, 1 - exp(-52 * dt))
	rotation.y = lerp_angle(rotation.y, yaw, 1 - exp(-24 * dt))
	speed = lerpf(speed, minf(430, absf(f.position.x - previous_x) / dt), 1 - exp(-19 * dt))
	previous_x = f.position.x
	var clip = "Unarmed_Idle"
	var rate = 1.0
	var restart = false
	if f.hp <= 0:
		clip = "Death_A"
	elif f.stun > 0:
		clip = "Hit_A"
		rate = 2.0
	elif f.cd > 0:
		clip = (
			{
				125: "Unarmed_Melee_Attack_Punch_A",
				162: "Unarmed_Melee_Attack_Kick",
				340: "Spellcast_Shoot",
				220: "Spellcast_Long"
			}
			. get(f.reach, "Unarmed_Melee_Attack_Punch_B")
		)
		restart = f.cd > previous_cd
		rate = (
			animator.get_animation(clip).length
			/ {125: 0.29, 162: 0.51, 340: 0.7, 220: 1.1}.get(f.reach, 0.4)
		)
	elif f.guarding:
		clip = "Blocking"
	elif f.position.y < 539:
		clip = "Jump_Idle"
	elif speed > 60:
		clip = "Running_A"
		rate = clampf(speed / 250, 0.7, 1.55)
	previous_cd = f.cd
	if current != clip or restart:
		current = clip
		animator.play(clip, 0.055 if f.cd > 0 or f.stun > 0 else 0.13)
		if restart:
			animator.seek(0, true)
	animator.speed_scale = rate
