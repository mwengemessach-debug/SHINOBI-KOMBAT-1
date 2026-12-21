extends Node2D


func add_button(s, x, y, callback, w = 160):
	var b = Button.new()
	b.text = s
	var panel = StyleBoxFlat.new()
	panel.bg_color = Color("101729ee")
	panel.border_color = Color("dfaf65")
	panel.set_border_width_all(2)
	panel.set_corner_radius_all(12)
	b.add_theme_stylebox_override("normal", panel)
	var lit = panel.duplicate()
	lit.bg_color = Color("853a23")
	b.add_theme_stylebox_override("hover", lit)
	b.add_theme_stylebox_override("pressed", lit)
	b.add_theme_font_size_override("font_size", 19)
	b.position = Vector2(x, y)
	b.size = Vector2(w, 76)
	b.pressed.connect(callback)
	b.focus_mode = Control.FOCUS_NONE
	add_child(b)
	return b


func add_label(s: String, x: float, y: float, size: int, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = s
	label.position = Vector2(x, y)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label
