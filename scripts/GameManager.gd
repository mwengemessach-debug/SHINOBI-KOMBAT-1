extends Node2D
const AI = preload("res://scripts/EnemyAI.gd")
const Assist = preload("res://scripts/Kameo.gd")
var ui = preload("res://scenes/CharacterSelect.tscn").instantiate()
var a
var b
var mode = ""
var level = 1
var running = false
var wait = 0.0
var helper
var held = {}
# The pad and keyboard share actions, but release independently.
var pad = preload("res://scripts/Pad.gd").new()
var roster = ["REN", "KAGERŌ", "JINRAI", "BENIKA", "KAZE", "YUKI", "ONI", "SORA"]
var pick = 0
var score = [0, 0]
var clock = 99.0
var assist = 0
var outcome = ""
var rival = 1
var last_tap = {}

var safe_view = false
var switcher = Button.new()
var cam = Camera3D.new()


func _process(dt):
	var center = 0.0
	var zoom = 0.0
	if running:
		center = (a.position.x + b.position.x) * 0.5 - 640
		zoom = clamp(300 - abs(a.position.x - b.position.x) * 0.5, 0, 200)
	cam.position.x = lerpf(cam.position.x, center * 0.23, 1 - exp(-4 * dt))
	cam.position.z = lerpf(cam.position.z, 1600 - zoom, 1 - exp(-4 * dt))


func _ready():
	cam.fov = 25.36
	cam.position = Vector3(0, 200, 1600)
	cam.rotation.x = -0.12435
	cam.near = 5
	cam.far = 10000
	add_child(cam)
	cam.make_current()
	switcher.position = Vector2(1020, 102)
	switcher.size = Vector2(220, 62)
	switcher.text = "USE SAFE 2D"
	switcher.z_index = 9
	switcher.process_mode = Node.PROCESS_MODE_ALWAYS
	switcher.focus_mode = Control.FOCUS_NONE
	switcher.pressed.connect(toggle_view)
	add_child(switcher)
	if OS.has_feature("android"):
		toggle_view()
	var light = DirectionalLight3D.new()
	light.rotation = Vector3(-0.45, -0.45, 0)
	light.light_energy = 1.5
	add_child(light)
	var world = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color.WHITE
	world.environment.ambient_light_energy = 0.5
	add_child(world)
	add_child(preload("res://scenes/Stage_Leaf.tscn").instantiate())
	ui.z_index = 3
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	pad.game = self
	pad.z_index = 2
	pad.hide()
	add_child(pad)
	menu()


func clear_ui():
	for node in ui.get_children():
		node.hide()
		node.queue_free()
	pad.reset()
	pad.hide()
	held.clear()


func menu():
	get_tree().paused = false
	switcher.show()
	running = false
	clear_ui()
	for node in [a, b, helper]:
		if is_instance_valid(node):
			node.queue_free()
	level = 1
	outcome = ""
	ui.add_button("U  /  " + Assist.NAMES[assist], 868, 265, cycle, 300)
	for i in 8:
		ui.add_button(
			("◆ " if i == pick else "") + roster[i],
			120 + i % 4 * 175,
			265 + floor(i / 4.0) * 86,
			select.bind(i)
		)
	for i in 3:
		var m = ["DUEL", "WAVE", "PRACTICE"][i]
		ui.add_button(m, 120 + i * 235, 494, start.bind(m), 215)
	queue_redraw()


func cycle():
	assist = (assist + 1) % 6
	menu()


func select(i):
	pick = i
	menu()


func fighter(x, c, identity = -1):
	var f = preload("res://scenes/Fight.tscn").instantiate()
	f.position = Vector2(x, 540)
	f.style = identity
	f.tint = c
	add_child(f)
	return f


func start(m, stage_number = 1, wins = 0, losses = 0):
	menu()
	clear_ui()
	level = stage_number
	score = [wins, losses]
	clock = 99.0
	last_tap.clear()
	rival = (
		(1 + (int(level / 5.0) - 1) % 3) if m == "WAVE" and level % 5 == 0 else (pick + level) % 8
	)
	mode = m
	a = fighter(390, Color(preload("res://scripts/AnimatedRig.gd").SUITS[pick]), pick)
	b = fighter(890, Color("ff345d"), rival)
	b.face = -1
	if mode == "WAVE" and level % 5 == 0:
		b.hp = 150
	wait = 0
	running = true
	resume_match()


func resume_match():
	clear_ui()
	get_tree().paused = false
	switcher.hide()
	pad.show()
	ui.add_button("Ⅱ", 605, 84, pause_match, 70).size.y = 55


func pause_match():
	clear_ui()
	get_tree().paused = true
	switcher.show()
	ui.add_button("RESUME", 485, 215, resume_match, 310)
	ui.add_button(
		"RESET" if mode == "PRACTICE" else "RESTART MATCH", 485, 305, start.bind(mode, level), 310
	)
	ui.add_button("MAIN MENU", 485, 395, menu, 310)


func _notification(what):
	if (
		what == NOTIFICATION_APPLICATION_FOCUS_OUT
		and running
		and is_inside_tree()
		and not get_tree().paused
	):
		pause_match()


func set_key(i, v):
	held[i] = v
	if running and v and i in [1, 2]:
		var now = Time.get_ticks_msec()
		if now - last_tap.get(i, -1000) < 260 and a.stun <= 0 and a.cd <= 0:
			a.position.x = clamp(a.position.x + (145 if i == 2 else -145), 50, 1230)
			last_tap.erase(i)
		else:
			last_tap[i] = now


func _input(event):
	if running and get_tree().paused:
		if (
			event is InputEventKey
			and event.pressed
			and not event.echo
			and event.keycode in [KEY_ESCAPE, KEY_P]
		):
			resume_match()
		return
	if (
		event is InputEventKey
		and event.pressed
		and not event.echo
		and event.keycode in [KEY_ESCAPE, KEY_P]
		and running
	):
		pause_match()
	if event is InputEventKey and not event.echo and event.keycode in [KEY_A, KEY_D]:
		if event.pressed:
			var direction = 1 if event.keycode == KEY_A else 2
			set_key(direction, true)
			held[direction] = pad.active.has(direction)


func down(i):
	return (
		held.get(i, false)
		or Input.is_key_pressed(
			[0, KEY_A, KEY_D, KEY_W, KEY_S, KEY_J, KEY_K, KEY_L, KEY_U, KEY_F, KEY_B][i]
		)
	)


func tick(f, dt):
	f.window -= dt
	if f.window <= 0:
		f.chain = 0
	f.cd -= dt
	f.stun -= dt
	f.energy = min(100, f.energy + dt * 9)
	f.vy += dt * 1900
	f.position.y = min(540, f.position.y + dt * f.vy)
	if f.position.y >= 540:
		f.vy = 0
	f.queue_redraw()


func hit(f, t, n, guard):
	var burst = preload("res://scripts/Impact.gd").new()
	add_child(burst)
	burst.fire(t, f.face, n, guard)
	if not guard:
		f.chain += 1
		f.window = 0.85
		f.meter = min(300, f.meter + 22)
		t.meter = min(300, t.meter + 35)
	t.hp = max(0, t.hp - (1 if guard else n))
	t.position.x = clamp(t.position.x + f.face * (9 if guard else 40), 50, 1230)
	t.stun = 0.05 if guard else 0.18


func act(f, t, i, guard):
	if f.stun > 0 or f.cd > 0 or i < 5:
		return
	if i == 7:
		if f.energy < 35:
			return
		f.energy -= 35
	if i == 9:
		if f.used or f.hp >= 30:
			return
		f.used = true
	f.reach = [125, 162, 340, 0, 220][i - 5]
	f.cd = [0.29, 0.51, 0.7, 0, 1.1][i - 5] + (0.32 if f == b else 0.0)
	if abs(t.position.x - f.position.x) < f.reach + 25 and abs(t.position.y - f.position.y) < 100:
		hit(f, t, [7, 13, 18, 0, 34][i - 5], guard)


func _physics_process(dt):
	if not running:
		return
	if mode != "PRACTICE":
		clock = max(0, clock - dt)
	wait -= dt
	tick(a, dt)
	tick(b, dt)
	var d = b.position.x - a.position.x
	a.face = 1 if d >= 0 else -1
	b.face = -a.face
	var cpu = 0 if mode == "PRACTICE" else AI.choose(-d)
	a.guarding = down(4)
	b.guarding = cpu == 4
	if down(10) and a.meter >= 100 and a.stun > 0:
		a.meter -= 100
		a.stun = 0
		b.stun = 0.7
	if a.stun <= 0 and not down(4):
		a.position.x = clamp(a.position.x + (int(down(2)) - int(down(1))) * dt * 360, 50, 1230)
		if down(3) and a.vy == 0:
			a.vy = -830
		if down(8) and wait <= 0:
			wait = Assist.COOLDOWN[assist]
			helper = fighter(b.position.x - a.face * 95, Assist.COLORS[assist])
			helper.face = a.face
			helper.reach = 100
			helper.cd = 1
			get_tree().create_timer(0.4).timeout.connect(helper.queue_free)
			hit(a, b, Assist.DAMAGE[assist], cpu == 4)
		for i in [9, 7, 6, 5]:
			if down(i):
				act(a, b, i, cpu == 4)
	if b.hp > 0 and b.stun <= 0:
		if cpu in [1, 2]:
			b.position.x = AI.walk(b.position.x, b.face, dt)
		act(b, a, cpu, down(4) and a.cd <= 0)
	pad.queue_redraw()
	queue_redraw()
	if min(a.hp, b.hp) <= 0 or clock <= 0:
		running = false
		clear_ui()
		var delta = a.hp - b.hp
		if delta != 0:
			score[0 if delta > 0 else 1] += 1
		var done = mode != "DUEL" or score.has(2)
		outcome = (
			("DRAW" if delta == 0 else ("VICTORY" if delta > 0 else "DEFEAT"))
			+ "   %d : %d" % score
		)
		var next_wave = mode == "WAVE" and delta > 0
		ui.add_button("MENU", 480, 350, menu, 320)
		if not done:
			ui.add_button("NEXT ROUND", 480, 260, start.bind(mode, level, score[0], score[1]), 320)
		else:
			ui.add_button(
				"NEXT WAVE" if next_wave else "REMATCH",
				480,
				260,
				start.bind(mode, level + 1 if next_wave else 1),
				320
			)


func label(s, x, y, size):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size)


func _draw():
	if safe_view:
		draw_safe()
	if not running:
		if outcome != "":
			label(outcome, 430, 195, 48)
			return
		label("SHINOBI", 112, 145, 96)
		label("K O M B A T    /    1", 120, 207, 38)
		return
	for i in 2:
		var f = [a, b][i]
		var x = 45 + i * 750
		label((roster[pick] if i == 0 else roster[rival]) + "   " + str(f.hp), x, 43, 26)
		draw_rect(Rect2(x, 55, 440, 19), Color.BLACK)
		draw_rect(Rect2(x, 55, 440 * f.hp / (150.0 if i and level % 5 == 0 else 100.0), 19), f.tint)
		draw_rect(Rect2(x, 79, 4.4 * f.energy, 7), Assist.COLORS[assist])
		for bar in 3:
			draw_rect(Rect2(x + bar * 100, 93, 95, 12), Color("38364a"))
			draw_rect(
				Rect2(x + bar * 100, 93, 0.95 * clamp(f.meter - 100 * bar, 0, 100), 12), Color.GOLD
			)
		if f.chain >= 2:
			label(str(f.chain) + " HITS", x, 185, 32)
	label("%d    %02d    %d" % [score[0], ceil(clock), score[1]], 540, 52, 32)
	label(mode + " " + str(level), 560, 80, 17)
	label("ASSIST   " + str(max(0, ceil(wait))), 43, 134, 18)


func toggle_view():
	safe_view = not safe_view
	get_viewport().disable_3d = safe_view
	switcher.text = "TRY 3D" if safe_view else "USE SAFE 2D"
	if not safe_view:
		cam.make_current()
	queue_redraw()


func draw_safe():
	for i in 90:
		draw_rect(Rect2(0, i * 6, 1280, 6), Color("140f32").lerp(Color("fa7550"), i / 89.0))
	draw_circle(Vector2(767, 298), 105, Color("ffe3a2"))
	for j in 3:
		var ink = Color("93435b").lerp(Color("231931"), j * 0.47)
		for i in 13:
			var p = Vector2(i * 119 - j * 45, 345 + j * 73 + sin(i * 18 + j) * 60)
			draw_rect(Rect2(p, Vector2(108, 420)), ink)
			for k in 3:
				var q = p + Vector2(54, -k * 30)
				draw_colored_polygon(
					PackedVector2Array(
						[q + Vector2(-79, 0), q + Vector2(0, -43), q + Vector2(79, 0)]
					),
					ink
				)
			for w in 6:
				draw_rect(Rect2(p + Vector2(w * 17 + 6, 9), Vector2(8, 15)), Color("e88950"))
	draw_rect(Rect2(0, 540, 1280, 180), Color("151328"))
	draw_line(Vector2(0, 540), Vector2(1280, 540), Color.GOLD, 4)
	if not running:
		return
	for f in [a, b, helper]:
		if not is_instance_valid(f):
			continue
		var ink = Color("121027")
		var cloth = Color.WHITE if f.stun > 0 else f.tint
		draw_set_transform(f.position, 0, Vector2(f.face, 1))
		var step = (
			sin(Time.get_ticks_msec() * 0.016) * 12
			if f.vy != 0 or abs(f.position.x - f.rig.position.x - 640) > 1
			else 0
		)
		for side in [-1, 1]:
			var foot = Vector2(side * (37 + step), -9)
			draw_line(Vector2(0, -92), foot, ink, 27)
			draw_line(foot, foot + Vector2(23, 0), cloth, 14)
		draw_line(Vector2(0, -86), Vector2(0, -159), cloth, 62)
		draw_line(Vector2(-34, -99), Vector2(34, -99), ink, 13)
		draw_circle(Vector2(2, -186), 34, ink)
		draw_line(Vector2(-32, -200), Vector2(35, -200), cloth, 10)
		draw_line(Vector2(10, -188), Vector2(32, -191), Color.WHITE, 5)
		draw_line(
			Vector2(-19, -169),
			Vector2(-106, -176 + sin(Time.get_ticks_msec() / 135.0) * 15),
			cloth,
			12
		)
		var hand = Vector2(43, -186) if f.guarding else Vector2(52, -151)
		if f.cd > 0.15:
			hand = Vector2(min(140, f.reach), -139)
		draw_line(Vector2(-15, -147), hand, ink, 22)
		draw_circle(hand, 17, cloth)
		if f.cd > 0.15 and f.reach > 150:
			draw_arc(hand, 31, 0, TAU, 25, Color.CYAN, 4)
		draw_set_transform(Vector2.ZERO)
