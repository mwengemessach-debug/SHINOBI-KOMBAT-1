extends Node3D
var animator: AnimationPlayer
var previous_x = 0.0
var previous_cd = 0.0
var current = ""
var speed = 0.0
var initialized = false

var style = 0
var skeleton
var head_id = -1
const SUITS = ["ff7214", "21162e", "d9e3ee", "ab183b", "1ca56a", "e2faff", "912429", "333896"]
const TRIMS = ["1743aa", "d31a32", "33416b", "642270", "123944", "50aee7", "282132", "59e1ff"]
const HAIR = ["382035", "130f1e", "eeeeff", "dc173b", "103132", "bbdefd", "240f24", "26346a"]


func build(color):
	var model = (
		load("res://assets/" + ("Rogue_Hooded" if style in [4, 5, 7] else "Rogue") + ".glb")
		. instantiate()
	)
	add_child(model)
	model.scale = Vector3(155 if style == 6 else 127, 205 if style == 6 else 188, 130)
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	head_id = skeleton.find_bone("head")
	process_priority = 10
	animator = model.find_children("*", "AnimationPlayer", true, false)[0]
	for clip in ["Running_A", "Unarmed_Idle", "Jump_Idle", "Blocking"]:
		animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		var part = mesh.name.to_lower()
		if (
			("cape" in part and style in [0, 2, 6])
			or "knife" in part
			or "crossbow" in part
			or "throwable" in part
		):
			mesh.hide()
			continue
		for index in mesh.mesh.get_surface_count():
			var base = mesh.mesh.surface_get_material(index)
			if not base is StandardMaterial3D:
				continue
			var material = ShaderMaterial.new()
			material.shader = preload("res://scripts/Cloth.gdshader")
			material.set_shader_parameter("atlas", base.albedo_texture)
			material.set_shader_parameter("jacket", Color(SUITS[style]) if style >= 0 else color)
			material.set_shader_parameter(
				"trim", Color(TRIMS[style]) if style >= 0 else color.darkened(0.4)
			)
			material.set_shader_parameter("hair", Color(HAIR[style]))
			material.set_shader_parameter("style", style)
			material.set_shader_parameter(
				"section",
				0 if "head" in part else 2 if "cape" in part else 3 if "leg" in part else 1
			)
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


func _process(_dt):
	if head_id >= 0:
		skeleton.set_bone_pose_scale(head_id, Vector3(0.74, 0.61, 0.74))
