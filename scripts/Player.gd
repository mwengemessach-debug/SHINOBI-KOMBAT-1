extends Node2D
var style = -1
var hp = 100
var energy = 100.0
var cd = 0.0
var stun = 0.0
var vy = 0.0
var face = 1
var reach = 0
var used = false
var tint = Color.ORANGE
var chain = 0
var window = 0.0
var meter = 0
var guarding = false
var rig = preload("res://scripts/Rig.gd").new()


func _ready():
	if (
		ResourceLoader.exists("res://assets/Rogue.glb")
		and ResourceLoader.exists("res://assets/Rogue_Hooded.glb")
	):
		rig.free()
		rig = preload("res://scripts/AnimatedRig.gd").new()
		rig.style = style
	add_child(rig)
	rig.build(tint)


func _process(_dt):
	rig.pose(self)
