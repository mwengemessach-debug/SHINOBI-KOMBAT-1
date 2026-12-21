extends Node3D

const MODEL_ROOT := "res://assets/characters/"
const MODEL_NAMES: Array = ["Barbarian", "Knight", "Mage", "Rogue", "Rogue_Hooded"]
const MODEL_BY_STYLE: Array = ["Knight", "Barbarian", "Knight", "Barbarian", "Rogue_Hooded", "Mage", "Barbarian", "Rogue"]
const WEAPONS_BY_STYLE: Array = [
	["1h_sword"], ["2h_axe"], ["2h_sword"], ["2h_axe"],
	["knife", "knife_offhand"], ["2h_staff"], ["2h_axe"], ["knife", "knife_offhand"],
]
const HEADGEAR_BY_STYLE: Array = ["", "barbarian_hat", "knight_helmet", "", "", "mage_hat", "barbarian_hat", ""]
const CAPE_BY_STYLE: Array = ["knight_cape", "barbarian_cape", "knight_cape", "barbarian_cape", "rogue_cape", "mage_cape", "barbarian_cape", "rogue_cape"]
const WEAPON_PARTS: Array = [
	"1h_axe_offhand", "1h_axe", "2h_axe", "1h_sword_offhand", "1h_sword", "2h_sword",
	"1h_wand", "2h_staff", "knife_offhand", "1h_crossbow", "2h_crossbow", "knife",
	"throwable", "barbarian_round_shield", "badge_shield", "rectangle_shield", "round_shield",
	"spike_shield", "spellbook", "spellbook_open", "mug",
]
const HEADGEAR_PARTS: Array = ["barbarian_hat", "knight_helmet", "mage_hat"]
const CAPE_PARTS: Array = ["barbarian_cape", "knight_cape", "mage_cape", "rogue_cape"]
const AXE_STYLES: Array = [1, 3, 6]
const LOOP_CLIPS: Array = ["Running_A", "Unarmed_Idle", "Jump_Idle", "Blocking"]
const SUITS: Array = ["ff7214", "21162e", "d9e3ee", "ab183b", "1ca56a", "e2faff", "912429", "333896"]
const TRIMS: Array = ["1743aa", "d31a32", "33416b", "642270", "123944", "50aee7", "282132", "59e1ff"]
const HAIR: Array = ["382035", "130f1e", "eeeeff", "dc173b", "103132", "bbdefd", "240f24", "26346a"]

static var _model_cache: Dictionary = {}
static var _material_cache: Dictionary = {}

var animator: AnimationPlayer
var skeleton: Skeleton3D
var model_root: Node3D
var head_id := -1
var style := 0
var previous_x := 0.0
var previous_cd := 0.0
var current := ""
var speed := 0.0
var initialized := false
var tint := Color.WHITE


static func warm_models() -> void:
	for model_name in MODEL_NAMES:
		var path := MODEL_ROOT + String(model_name) + ".glb"
		if ResourceLoader.has_cached(path):
			continue
		if ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			ResourceLoader.load_threaded_request(path, "PackedScene", true)


static func _packed_model(model_name: String) -> PackedScene:
	if not _model_cache.has(model_name):
		var path := MODEL_ROOT + model_name + ".glb"
		var status := ResourceLoader.load_threaded_get_status(path)
		var resource: Resource
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			resource = ResourceLoader.load_threaded_get(path)
		else:
			resource = load(path)
		if resource is PackedScene:
			_model_cache[model_name] = resource
	return _model_cache.get(model_name) as PackedScene


func build(color: Color) -> void:
	tint = color
	style = clampi(style, 0, MODEL_BY_STYLE.size() - 1)
	_rebuild_model()


func set_style(new_style: int, color: Color) -> void:
	var next_style := clampi(new_style, 0, MODEL_BY_STYLE.size() - 1)
	var previous_model := String(MODEL_BY_STYLE[clampi(style, 0, MODEL_BY_STYLE.size() - 1)])
	tint = color
	if model_root != null and style == next_style:
		return
	style = next_style
	if model_root == null or previous_model != String(MODEL_BY_STYLE[style]):
		_rebuild_model()
	else:
		_apply_style()
		current = ""
		previous_cd = 0.0
		initialized = false


func _rebuild_model() -> void:
	if is_instance_valid(model_root):
		remove_child(model_root)
		model_root.queue_free()
	var packed := _packed_model(String(MODEL_BY_STYLE[style]))
	if packed == null:
		push_error("Missing KayKit model for fighter style %d" % style)
		return
	model_root = packed.instantiate()
	add_child(model_root)
	model_root.scale = Vector3(155.0 if style == 6 else 127.0, 205.0 if style == 6 else 188.0, 130.0)
	var skeletons := model_root.find_children("*", "Skeleton3D", true, false)
	var players := model_root.find_children("*", "AnimationPlayer", true, false)
	if skeletons.is_empty() or players.is_empty():
		push_error("KayKit model is missing its humanoid rig or animations")
		return
	skeleton = skeletons[0] as Skeleton3D
	head_id = skeleton.find_bone("head")
	animator = players[0] as AnimationPlayer
	process_priority = 10
	for clip in LOOP_CLIPS:
		if animator.has_animation(clip):
			animator.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_apply_style()
	current = ""
	previous_cd = 0.0
	initialized = false


func _apply_style() -> void:
	var allowed_weapons: Array = WEAPONS_BY_STYLE[style]
	for mesh in model_root.find_children("*", "MeshInstance3D", true, false):
		var part := String(mesh.name).to_lower()
		if part in WEAPON_PARTS:
			mesh.visible = part in allowed_weapons
			continue
		elif part in HEADGEAR_PARTS:
			mesh.visible = part == String(HEADGEAR_BY_STYLE[style])
		elif part in CAPE_PARTS:
			mesh.visible = part == String(CAPE_BY_STYLE[style])
		if mesh.mesh == null:
			continue
		for surface in mesh.mesh.get_surface_count():
			var base = mesh.mesh.surface_get_material(surface)
			if not base is StandardMaterial3D:
				continue
			if base.albedo_texture == null:
				var metal := base.duplicate() as StandardMaterial3D
				metal.roughness = minf(metal.roughness, 0.5)
				mesh.set_surface_override_material(surface, metal)
				continue
			var section := 0 if "head" in part else 2 if "cape" in part else 3 if "leg" in part else 1
			var texture_key := str(base.albedo_texture.get_instance_id()) if base.albedo_texture != null else "plain"
			var key := "%s:%d:%d" % [texture_key, style, section]
			var material: ShaderMaterial = _material_cache.get(key)
			if material == null:
				material = ShaderMaterial.new()
				material.shader = preload("res://scripts/Cloth.gdshader")
				material.set_shader_parameter("atlas", base.albedo_texture)
				material.set_shader_parameter("jacket", Color(SUITS[style]) if style >= 0 else tint)
				material.set_shader_parameter("trim", Color(TRIMS[style]) if style >= 0 else tint.darkened(0.35))
				material.set_shader_parameter("hair", Color(HAIR[style]))
				material.set_shader_parameter("style", style)
				material.set_shader_parameter("section", section)
				_material_cache[key] = material
			mesh.set_surface_override_material(surface, material)


func _attack_clip(action: int) -> String:
	var heavy_weapon := style in AXE_STYLES
	if style == 5 and action >= 7:
		return "Spellcast_Long" if action == 7 else "Spellcast_Shoot"
	match action:
		5:
			return "2H_Melee_Attack_Slice" if heavy_weapon else "1H_Melee_Attack_Slice_Horizontal"
		6:
			return "2H_Melee_Attack_Chop" if heavy_weapon else "1H_Melee_Attack_Chop"
		7:
			return "2H_Melee_Attack_Spin" if heavy_weapon else "1H_Melee_Attack_Stab"
		8:
			return "2H_Melee_Attack_Stab" if heavy_weapon else "Dualwield_Melee_Attack_Slice"
		_:
			return "2H_Melee_Attack_Spinning" if heavy_weapon else "2H_Melee_Attack_Slice"


func pose(f) -> void:
	if animator == null:
		return
	if head_id >= 0:
		# Slightly reduce the stock low-poly head scale for more human fighter proportions.
		skeleton.set_bone_pose_scale(head_id, Vector3(0.78, 0.76, 0.78))
	var dt := maxf(get_process_delta_time(), 0.001)
	var target := Vector3(f.position.x - 640.0, 360.0 - f.position.y, 0.0)
	var yaw: float = float(f.face) * 1.22
	if not initialized:
		position = target
		rotation.y = yaw
		previous_x = f.position.x
		initialized = true
	position = position.lerp(target, 1.0 - exp(-52.0 * dt))
	rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-24.0 * dt))
	speed = lerpf(speed, minf(430.0, absf(f.position.x - previous_x) / dt), 1.0 - exp(-19.0 * dt))
	previous_x = f.position.x
	var clip := "Unarmed_Idle"
	var rate := 1.0
	var restart := false
	if f.hp <= 0:
		clip = "Death_A"
	elif f.stun > 0:
		clip = "Hit_A"
		rate = 1.5
	elif f.cd > 0:
		clip = _attack_clip(int(f.action))
		restart = f.cd > previous_cd
		var length := animator.get_animation(clip).length if animator.has_animation(clip) else 0.5
		rate = clampf(length / maxf(0.14, float(f.duration)), 0.55, 2.0)
	elif f.guarding:
		clip = "Blocking"
	elif f.landing > 0.0:
		clip = "Jump_Land"
	elif f.position.y < 539:
		clip = "Jump_Idle"
	elif speed > 60:
		clip = "Running_A"
		rate = clampf(speed / 250.0, 0.7, 1.55)
	if not animator.has_animation(clip):
		clip = "Unarmed_Idle"
	previous_cd = f.cd
	if current != clip or restart:
		current = clip
		animator.play(clip, 0.055 if f.cd > 0 or f.stun > 0 else 0.13)
		if restart:
			animator.seek(0.0, true)
	animator.speed_scale = rate
