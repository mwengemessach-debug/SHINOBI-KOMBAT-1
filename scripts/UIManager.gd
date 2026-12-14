extends Node2D


func add_button(s, x, y, callback, w = 160):
	var b = Button.new()
	b.text = s
	b.position = Vector2(x, y)
	b.size = Vector2(w, 76)
	b.pressed.connect(callback)
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	return b
