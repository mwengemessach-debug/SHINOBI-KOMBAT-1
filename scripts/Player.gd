extends Node2D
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
var rig = preload("res://scripts/Rig.gd").new()


func _ready():
	add_child(rig)
	rig.build(tint)


func _process(_dt):
	rig.pose(self)
