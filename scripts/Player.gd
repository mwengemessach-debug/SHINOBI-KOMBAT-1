extends Node2D
var duration = 0.4
var action = 0
var pending = false
var frozen = 0.0
var style = -1
var hp = 100
var energy = 100.0
var cd = 0.0
var stun = 0.0
var vy = 0.0
var vx = 0.0
var landing = 0.0
var face = 1
var reach = 0
var used = false
var tint = Color.ORANGE
var chain = 0
var window = 0.0
var meter = 0
var guarding = false
var rig
const AnimatedRig = preload("res://scripts/AnimatedRig.gd")


func _ready():
	rig = AnimatedRig.new()
	rig.style = style
	add_child(rig)
	rig.build(tint)


## Reuses the fighter node between waves so model parsing and GPU uploads do
## not repeat during progression.
func reset_for_round(x: float, identity: int, color: Color, facing := 1) -> void:
	style = identity
	tint = color
	if is_instance_valid(rig):
		rig.set_style(identity, color)
	duration = 0.4
	action = 0
	pending = false
	frozen = 0.0
	hp = 100
	energy = 100.0
	cd = 0.0
	stun = 0.0
	vy = 0.0
	vx = 0.0
	landing = 0.0
	face = facing
	reach = 0
	used = false
	chain = 0
	window = 0.0
	meter = 0
	guarding = false
	position = Vector2(x, 540.0)
	if is_instance_valid(rig):
		rig.previous_cd = 0.0
		rig.current = ""
	queue_redraw()


func _process(_dt):
	rig.pose(self)
	var shadow = get_node_or_null("Contact")
	if shadow == null:
		shadow = MeshInstance3D.new()
		shadow.name = "Contact"
		shadow.mesh = PlaneMesh.new()
		var mat = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var gradient = GradientTexture2D.new()
		gradient.gradient = Gradient.new()
		gradient.gradient.colors = PackedColorArray(
			[Color(0.015, 0.01, 0.045, 0.88), Color(0, 0, 0, 0)]
		)
		gradient.fill = GradientTexture2D.FILL_RADIAL
		gradient.fill_from = Vector2(0.5, 0.5)
		gradient.fill_to = Vector2(1, 0.5)
		mat.albedo_texture = gradient
		shadow.material_override = mat
		add_child(shadow)
	shadow.position = Vector3(rig.position.x, -178, 0)
	shadow.scale = Vector3(116, 1, 64) * clampf(position.y / 540, 0.45, 1)
