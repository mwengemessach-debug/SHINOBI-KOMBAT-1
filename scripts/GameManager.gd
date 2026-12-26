extends Node2D
const AI = preload("res://scripts/EnemyAI.gd")
const Assist = preload("res://scripts/Kameo.gd")
const AnimatedRig = preload("res://scripts/AnimatedRig.gd")
var ui = preload("res://scenes/CharacterSelect.tscn").instantiate()
var a
var b
var preview
var mode = ""
var level = 1
var running = false
var wait = 0.0
var helper
var held = {}
# The pad and keyboard share actions, but release independently.
var pad = preload("res://scripts/Pad.gd").new()
var pick = 0
var score = [0, 0]
var clock = 99.0
var assist = 0
var outcome = ""
var rival = 1
const Schools = preload("res://scripts/Schools.gd")
var progress_count = 0
var flash = 0.0
var sounds = []
var banner = ""
var last_tap = {}

var safe_view = false
var switcher = Button.new()
var cam = Camera3D.new()
var stage
var stage_sun: DirectionalLight3D
var world_environment: WorldEnvironment
var panorama_material: PanoramaSkyMaterial
var stage_name := "NINOMARU GARDEN"
const SAVE_PATH := "user://shinobi_kombat_progress.cfg"
var story_cleared := 0
var story_chapter := 1
var story_step := 0
var dialogue_active := false
var dialogue_lines: Array = []
var boot_lines: Array = []
var boot_file: FileAccess = null
var prev_boot_lines: Array = []
var boot_overlay_visible := true
var boot_continue: Button
var dialogue_index := 0
var dialogue_after := "menu"


func _process(dt):
	var center = 0.0
	var zoom = 0.0
	if running:
		center = (a.position.x + b.position.x) * 0.5 - 640
		zoom = clamp(300 - abs(a.position.x - b.position.x) * 0.5, 0, 200)
	flash = maxf(0, flash - dt)
	if running:
		zoom += flash * 95
	cam.position.x = lerpf(cam.position.x, center * 0.23, 1 - exp(-4 * dt))
	cam.position.z = lerpf(cam.position.z, 1600 - zoom, 1 - exp(-4 * dt))


## Appends to the on-screen boot log and to user://boot.log, so a phone that
## closes during startup shows its last completed step on the next launch.
func _boot_log(msg: String) -> void:
	boot_lines.append(msg)
	if boot_file == null:
		boot_file = FileAccess.open("user://boot.log", FileAccess.WRITE)
	if boot_file != null:
		boot_file.store_line(msg)
		boot_file.flush()
	queue_redraw()


func _load_prev_boot() -> void:
	if FileAccess.file_exists("user://boot.log"):
		var f := FileAccess.open("user://boot.log", FileAccess.READ)
		if f != null:
			prev_boot_lines = Array(f.get_as_text().split("\n")).filter(func(l): return l.strip_edges() != "")


## Holds each boot step on screen briefly so the last visible step can be
## read (or screenshot) if the app dies right after it.
func _boot_pause(frames: int) -> void:
	for frame in frames:
		await get_tree().process_frame


func _finish_boot() -> void:
	boot_overlay_visible = false
	boot_continue.hide()
	queue_redraw()


func _ready() -> void:
	_load_prev_boot()
	boot_continue = Button.new()
	boot_continue.text = "CONTINUE"
	boot_continue.position = Vector2(540, 634)
	boot_continue.size = Vector2(200, 58)
	boot_continue.focus_mode = Control.FOCUS_NONE
	boot_continue.z_index = 9
	boot_continue.pressed.connect(_finish_boot)
	boot_continue.hide()
	add_child(boot_continue)
	_boot_log("Godot engine started")
	if prev_boot_lines.size() > 0:
		# The last run closed during startup: freeze on the readable
		# diagnostic screen instead of rushing into the same crash.
		boot_continue.text = "START GAME ANYWAY"
		boot_continue.show()
		queue_redraw()
		await boot_continue.pressed
	for freq in [180, 70, 520]:
		sounds.append(forge_sound(freq))
	_boot_log("Audio OK")
	await _boot_pause(14)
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
	ui.z_index = 3
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	pad.game = self
	pad.z_index = 2
	pad.hide()
	add_child(pad)
	_load_progress()
	menu()
	_boot_log("Menu up, loading 3D fighter...")
	await _boot_pause(14)
	_boot_log("GPU: " + RenderingServer.get_video_adapter_name())
	stage_sun = DirectionalLight3D.new()
	stage_sun.rotation = Vector3(-0.45, -0.45, 0)
	add_child(stage_sun)
	world_environment = WorldEnvironment.new()
	world_environment.environment = Environment.new()
	world_environment.environment.background_mode = Environment.BG_SKY
	world_environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	var sky := Sky.new()
	panorama_material = PanoramaSkyMaterial.new()
	sky.sky_material = panorama_material
	world_environment.environment.sky = sky
	add_child(world_environment)
	_boot_log("Sky and lighting OK")
	await _boot_pause(14)
	stage = preload("res://scenes/Stage_Leaf.tscn").instantiate()
	add_child(stage)
	_apply_stage(0)
	_boot_log("3D stage OK")
	await _boot_pause(14)
	_boot_log("STARTUP_COMPLETE")
	DirAccess.remove_absolute("user://boot.log")
	if prev_boot_lines.size() > 0:
		boot_continue.show()
	else:
		boot_overlay_visible = false
	queue_redraw()


func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		story_cleared = clampi(int(cfg.get_value("progress", "story_cleared", 0)), 0, Schools.STORY.size())


func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "story_cleared", story_cleared)
	cfg.save(SAVE_PATH)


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
	for node in [a, b, helper, preview]:
		if is_instance_valid(node):
			node.queue_free()
	a = null
	b = null
	helper = null
	preview = null
	level = 1
	outcome = ""
	_apply_stage(pick % 3)
	ui.add_button("U  /  " + Assist.NAMES[assist], 570, 151, cycle, 260)
	for i in Schools.ROSTER.size():
		var b: Button = ui.add_button(
			("◆ " if i == pick else "") + Schools.ROSTER[i],
			150 + i % 3 * 235,
			265 + floor(i / 3.0) * 86,
			select.bind(i),
			215
		)
		if menu_locked(i):
			b.disabled = true
			b.text = "×  " + Schools.ROSTER[i]
			b.modulate = Color(1, 1, 1, 0.45)
	for i in 5:
		var m = ["STORY", "DUEL", "WAVE", "PRACTICE", "TRIALS"][i]
		var handler := start.bind(m)
		if m == "STORY":
			var chapter := mini(story_cleared + 1, Schools.STORY.size())
			m += "  ·  CH %d" % chapter
			handler = _story_start.bind(chapter)
		ui.add_button(m, 90 + i * 225, 494, handler, 210)
	preview = fighter(965, Color(Schools.DYES[pick]), pick)
	preview.face = -1
	var shot := TextureRect.new()
	shot.texture = load("res://assets/avatars/" + String(Schools.ALL[pick]).to_lower() + ".png")
	shot.position = Vector2(1030, 200)
	shot.size = Vector2(190, 190)
	shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(shot)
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
	get_tree().paused = false
	running = false
	for node in [a, b, helper, preview]:
		if is_instance_valid(node):
			node.queue_free()
	a = null
	b = null
	helper = null
	preview = null
	level = stage_number
	score = [wins, losses]
	clock = 99.0
	outcome = ""
	last_tap.clear()
	rival = (
		(1 + (int(level / 5.0) - 1) % 3) if m == "WAVE" and level % 5 == 0 else (pick + level) % 9
	)
	mode = m
	progress_count = 0
	flash = 0
	if mode == "TRIALS":
		rival = Schools.FOES[level - 1]
		clock = [65, 60, 55, 50, 45][level - 1]
	_apply_stage(_stage_for_match())
	a = fighter(390, Color(Schools.DYES[pick]), pick)
	b = fighter(890, Color(Schools.DYES[rival]), rival)
	if mode == "TRIALS" and level == 5:
		b.hp = 150
	b.face = -1
	if mode == "WAVE" and level % 5 == 0:
		b.hp = 150
	wait = 0
	running = true
	resume_match()


func _stage_for_match() -> int:
	if mode == "WAVE":
		return int((level - 1) / 5.0) % 3
	if mode == "TRIALS":
		return (level - 1) % 3
	if mode == "STORY":
		return Schools.STORY[story_chapter - 1]["stage"]
	if mode == "DUEL":
		return (pick + rival) % 3
	return pick % 3


func _apply_stage(index: int) -> void:
	if stage == null:
		return
	var palette: Dictionary = stage.set_stage(index, panorama_material)
	stage_name = palette["name"]
	stage_sun.light_color = palette["sun"]
	stage_sun.light_energy = palette["energy"]
	world_environment.environment.ambient_light_color = palette["ambient"]
	world_environment.environment.ambient_light_energy = palette["ambient_energy"]


## A wave transition resets the two existing fighters instead of destroying
## and re-importing animated models during play.
func advance_wave() -> void:
	if mode != "WAVE":
		return
	get_tree().paused = false
	running = false
	level += 1
	clock = 99.0
	outcome = ""
	last_tap.clear()
	if is_instance_valid(helper):
		helper.queue_free()
	helper = null
	rival = 1 + (int(level / 5.0) - 1) % 3 if level % 5 == 0 else (pick + level) % 9
	if is_instance_valid(a):
		a.reset_for_round(390, pick, Color(Schools.DYES[pick]), 1)
	else:
		a = fighter(390, Color(Schools.DYES[pick]), pick)
	if is_instance_valid(b):
		b.reset_for_round(890, rival, Color(Schools.DYES[rival]), -1)
	else:
		b = fighter(890, Color(Schools.DYES[rival]), rival)
	if level % 5 == 0:
		b.hp = 150
	progress_count = 0
	flash = 0.0
	wait = 0.0
	running = true
	_apply_stage(_stage_for_match())
	resume_match()


## Select-screen lock state for a legend, kept in one place for tests and UI.
func menu_locked(style: int) -> bool:
	return not Schools.unlocked(style, story_cleared)


func _story_start(chapter: int) -> void:
	story_chapter = clampi(chapter, 1, Schools.STORY.size())
	story_step = 0
	_show_dialogue(Schools.STORY[story_chapter - 1]["intro"], "story_fight")


func _story_fight() -> void:
	mode = "STORY"
	level = story_chapter
	get_tree().paused = false
	running = false
	clear_ui()
	for node in [a, b, helper, preview]:
		if is_instance_valid(node):
			node.queue_free()
	a = null
	b = null
	helper = null
	preview = null
	outcome = ""
	clock = 99.0
	score = [0, 0]
	last_tap.clear()
	progress_count = 0
	flash = 0
	wait = 0
	var chapter: Dictionary = Schools.STORY[story_chapter - 1]
	# Three rounds against the boss faction, then the named boss at 150 HP.
	rival = chapter["boss"]
	_apply_stage(chapter["stage"])
	a = fighter(390, Color(Schools.DYES[pick]), pick)
	b = fighter(890, Color(Schools.DYES[rival]), rival)
	b.face = -1
	if story_step >= 3:
		b.hp = 150
	running = true
	resume_match()


func _story_round_end() -> void:
	running = false
	clear_ui()
	if b.hp <= 0 and a.hp > 0:
		story_step += 1
		if story_step < 4:
			_story_fight()
		else:
			_show_dialogue(Schools.STORY[story_chapter - 1]["outro"], "story_clear")
	else:
		outcome = "DEFEAT   %d : %d" % [a.hp, b.hp]
		ui.add_button("RETRY", 480, 260, _story_fight, 320)
		ui.add_button("MENU", 480, 350, menu, 320)
		queue_redraw()


func _story_clear() -> void:
	story_cleared = maxi(story_cleared, story_chapter)
	_save_progress()
	menu()


func _show_dialogue(lines: Array, after: String) -> void:
	dialogue_lines = lines
	dialogue_index = 0
	dialogue_after = after
	dialogue_active = true
	running = false
	clear_ui()
	ui.add_button("SKIP", 1120, 60, _finish_dialogue, 110)
	queue_redraw()


func _advance_dialogue() -> void:
	dialogue_index += 1
	if dialogue_index >= dialogue_lines.size():
		_finish_dialogue()
	else:
		queue_redraw()


func _finish_dialogue() -> void:
	dialogue_active = false
	match dialogue_after:
		"story_fight":
			_story_fight()
		"story_clear":
			_story_clear()
		_:
			menu()


func _draw_boot_overlay() -> void:
	var box_h := 74.0 + 24.0 * (boot_lines.size() + mini(prev_boot_lines.size(), 7) + 2)
	draw_rect(Rect2(0, 720.0 - box_h, 1280, box_h), Color(0.02, 0.01, 0.04, 0.9))
	draw_rect(Rect2(0, 720.0 - box_h, 1280, box_h), Color("dfaf65"), false, 2)
	var y := 720.0 - box_h + 32.0
	if prev_boot_lines.size() > 0:
		draw_string(ThemeDB.fallback_font, Vector2(30, y), "LAST RUN CLOSED EARLY - SCREENSHOT THIS SCREEN AND SEND IT", HORIZONTAL_ALIGNMENT_LEFT, 1200, 18, Color("ff6a6a"))
		y += 28.0
		for line in prev_boot_lines.slice(maxi(0, prev_boot_lines.size() - 5), prev_boot_lines.size()):
			draw_string(ThemeDB.fallback_font, Vector2(46, y), line, HORIZONTAL_ALIGNMENT_LEFT, 1180, 16, Color("ffb0a0"))
			y += 24.0
		y += 14.0
	draw_string(ThemeDB.fallback_font, Vector2(30, y), "THIS RUN:", HORIZONTAL_ALIGNMENT_LEFT, 1200, 18, Color("dfaf65"))
	y += 28.0
	for line in boot_lines.slice(maxi(0, boot_lines.size() - 8), boot_lines.size()):
		var done: bool = line.begins_with("GPU") or line.ends_with("OK") or line == "STARTUP_COMPLETE"
		draw_string(ThemeDB.fallback_font, Vector2(46, y), ("+ " if done else "> ") + line, HORIZONTAL_ALIGNMENT_LEFT, 1180, 17, Color("9fe8b0") if done else Color.WHITE)
		y += 24.0


func _draw_dialogue() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.02, 0.01, 0.04, 0.55))
	draw_rect(Rect2(70, 468, 1140, 196), Color("0a0f1ff0"))
	draw_rect(Rect2(70, 468, 1140, 196), Color("dfaf65"), false, 2)
	var line: Array = dialogue_lines[dialogue_index]
	var info: Array = Schools.SPEAKERS.get(line[0], ["", "cfd6de"])
	if String(info[0]) != "":
		draw_circle(Vector2(96, 502), 10, Color(String(info[1])))
		draw_string(ThemeDB.fallback_font, Vector2(118, 510), String(info[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(String(info[1])))
	draw_multiline_string(ThemeDB.fallback_font, Vector2(104, 548), String(line[1]), HORIZONTAL_ALIGNMENT_LEFT, 1060, 20, 3, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(700, 650), "TAP  /  SPACE  to continue", HORIZONTAL_ALIGNMENT_RIGHT, 480, 14, Color(1, 1, 1, 0.6))


func resume_match():
	clear_ui()
	get_tree().paused = false
	switcher.hide()
	pad.show()
	ui.add_button("Ⅱ", 605, 84, pause_match, 70).size.y = 55
	ui.add_label(stage_name, 410, 118, 16, Color("f3e7d3"))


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
	if dialogue_active:
		var advance := false
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_J]:
			advance = true
		elif (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			advance = true
		if advance:
			_advance_dialogue()
			get_viewport().set_input_as_handled()
		return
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
	f.frozen = maxf(0, f.frozen - dt)
	f.window -= dt
	if f.window <= 0:
		f.chain = 0
	f.cd -= dt
	f.stun -= dt
	f.landing = maxf(0.0, f.landing - dt)
	f.energy = min(100, f.energy + dt * 9)
	var previous_y: float = f.position.y
	f.vy += dt * 1900
	f.position.y += dt * f.vy
	if f.position.y >= 540.0:
		if previous_y < 540.0 and f.vy > 260.0:
			f.landing = 0.18
		f.position.y = 540.0
		f.vy = 0
	var next_x: float = f.position.x + f.vx * dt
	if next_x < 50.0:
		f.position.x = 50.0
		if f.vx < 0.0:
			f.vx = -f.vx * 0.22
			f.stun = maxf(f.stun, 0.06)
	elif next_x > 1230.0:
		f.position.x = 1230.0
		if f.vx > 0.0:
			f.vx = -f.vx * 0.22
			f.stun = maxf(f.stun, 0.06)
	else:
		f.position.x = next_x
		f.vx = move_toward(f.vx, 0.0, 1450.0 * dt)
	f.queue_redraw()


func hit(f, t, n, guard):
	var burst = preload("res://scripts/Impact.gd").new()
	add_child(burst)
	burst.fire(t, f.face, n, guard)
	var audio = AudioStreamPlayer.new()
	audio.stream = sounds[2 if guard else 1 if n >= 13 else 0]
	audio.volume_db = -10
	add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()
	if not guard:
		f.chain += 1
		f.window = 0.85
		f.meter = min(300, f.meter + 22)
		t.meter = min(300, t.meter + 35)
	t.hp = max(0, t.hp - (1 if guard else n))
	var force: float = 90.0 if guard else 235.0 + minf(n, 34.0) * 13.0
	t.vx = clampf(t.vx + f.face * force, -820.0, 820.0)
	t.position.x = clampf(t.position.x + f.face * (4.0 if guard else 9.0), 50.0, 1230.0)
	t.stun = maxf(t.stun, 0.06 if guard else 0.18 + minf(n, 24.0) * 0.004)


func act(f, _t, i, _guard):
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
	var axe = Schools.axe(f.style)
	f.action = i
	f.duration = (
		([0.49, 0.86, 0.94, 0, 1.22] if axe else [0.32, 0.57, 0.74, 0, 1.05])[i - 5]
		+ (0.22 if f == b else 0.0)
	)
	f.cd = f.duration
	f.pending = true
	f.reach = ([204, 240, 352, 0, 323] if axe else [183, 210, 336, 0, 300])[i - 5]
	if i == 7 and f.style in [0, 2, 7]:
		var gap = absf(_t.position.x - f.position.x)
		var shift = minf(215, maxf(0, gap - 105))
		f.position.x = clampf(f.position.x + shift * f.face, 50, 1230)


func resolve(f, t):
	if not f.pending or f.cd > f.duration * 0.56:
		return
	f.pending = false
	if (
		f.hp <= 0
		or f.stun > 0
		or absf(f.position.x - t.position.x) > f.reach
		or absf(t.position.y - f.position.y) > 138
	):
		return
	var guard = t.guarding and t.cd <= 0 and t.stun <= 0
	var dmg = ([10, 19, 23, 0, 37] if Schools.axe(f.style) else [7, 13, 18, 0, 34])[f.action - 5]
	if f.action == 7 and f.style == 6:
		guard = false
	if not guard:
		t.pending = false
		if f.action == 6:
			t.vy = -540
		if f.action == 7:
			match f.style:
				0:
					dmg += 4
				1:
					f.hp = min(100, f.hp + 7)
				2:
					t.energy = maxf(0, t.energy - 28)
				3:
					t.frozen = 0.82
				4:
					t.vy = -715
				5:
					t.position.x = clampf(f.position.x + 65 * f.face, 50, 1230)
				7:
					f.meter = min(300, f.meter + 55)
				8:
					dmg += 6
		if f == a and mode == "TRIALS" and level <= 3 and f.action == 4 + level:
			progress_count += 1
	hit(f, t, dmg, guard)
	if t.frozen > 0:
		t.stun = t.frozen
	banner = (
		"GUARD"
		if guard
		else ("FINAL ECLIPSE" if f.action == 9 else Schools.ARTS[f.style].to_upper())
	)
	if f.action >= 7 or guard:
		flash = 0.56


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
	resolve(a, b)
	resolve(b, a)
	if down(10) and a.meter >= 100 and a.stun > 0:
		a.meter -= 100
		a.stun = 0
		b.stun = 0.7
	if a.stun <= 0 and not down(4) and a.cd <= 0:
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
		if cpu in [1, 2] and b.cd <= 0:
			b.position.x = AI.walk(b.position.x, b.face, dt)
		act(b, a, cpu, down(4) and a.cd <= 0)
	pad.queue_redraw()
	queue_redraw()
	if min(a.hp, b.hp) <= 0 or clock <= 0:
		if mode == "STORY":
			_story_round_end()
			return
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
		if mode == "TRIALS":
			var passed = (
				b.hp == 0
				and a.hp > 0
				and (
					progress_count >= Schools.NEED[level - 1]
					if level <= 3
					else a.hp >= 40 if level == 4 else true
				)
			)
			outcome = (
				("TRIALS CLEARED" if level == 5 else "TRIAL CLEARED") if passed else "TRIAL FAILED"
			)
			ui.add_button("MENU", 480, 350, menu, 320)
			ui.add_button(
				("NEW RUN" if level == 5 else "NEXT TRIAL") if passed else "RETRY",
				480,
				260,
				start.bind(mode, (level % 5 + 1) if passed else level),
				320
			)
			return
		var next_wave = mode == "WAVE" and delta > 0
		ui.add_button("MENU", 480, 350, menu, 320)
		if not done:
			ui.add_button("NEXT ROUND", 480, 260, start.bind(mode, level, score[0], score[1]), 320)
		else:
			if next_wave:
				ui.add_button("NEXT WAVE", 480, 260, advance_wave, 320)
			else:
				ui.add_button("REMATCH", 480, 260, start.bind(mode, 1), 320)


func label(s, x, y, size):
	draw_string(ThemeDB.fallback_font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size)


func _draw():
	if safe_view:
		draw_safe()
		if not running and outcome == "":
			label("Safe 2D   /   Tap 3D • ARMOR above for full fighter models", 380, 675, 19)
	for row in 20:
		draw_rect(Rect2(0, row * 7, 1280, 7), Color(0.03, 0.025, 0.04, 0.72 - row * 0.036))
	if not running:
		if outcome != "":
			label(outcome, 430, 195, 48)
			return
		draw_rect(Rect2(85, 58, 765, 176), Color("080c1ab8"))
		label("SHINOBI", 112, 145, 96)
		label("S T O R M    /    3 D", 120, 207, 38)
		draw_rect(Rect2(120, 420, 903, 58), Color("0e1221ec"))
		label(
			(
				Schools.ALL[pick]
				+ "    /    "
				+ Schools.WEAPONS[pick]
				+ "    /    "
				+ Schools.ARTS[pick].to_upper()
			),
			144,
			457,
			23
		)
		label("STORY   /   Six chapters. Win three duels, then the boss, to free the next legend.", 120, 585, 21)
		label("TRIALS   /   Five contracts. Meet each objective and win by knockout.", 120, 615, 21)
		return
	for i in 2:
		var f = [a, b][i]
		var x = 45 + i * 750
		label((Schools.ALL[pick] if i == 0 else Schools.ALL[rival]) + "   " + str(f.hp), x, 43, 26)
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
	if mode == "TRIALS":
		var count = str(progress_count) + "/" + str(Schools.NEED[level - 1]) if level <= 3 else ""
		draw_rect(Rect2(309, 149, 662, 43), Color("090f1fde"))
		label(
			"TRIAL " + str(level) + "   /   " + Schools.GOALS[level - 1] + "   " + count + "  + KO",
			332,
			179,
			20
		)
	if flash > 0:
		draw_string(
			ThemeDB.fallback_font,
			Vector2(290, 230),
			banner,
			HORIZONTAL_ALIGNMENT_CENTER,
			700,
			28,
			Color("ffdf98")
		)
	if dialogue_active:
		_draw_dialogue()
	if boot_overlay_visible:
		_draw_boot_overlay()
	for unit in [a, b]:
		if unit.cd > 0 and unit.action > 0:
			var phase = 1 - unit.cd / unit.duration
			if phase > 0.25 and phase < 0.65:
				var p = (
					unit.position - Vector2(0, 148)
					if safe_view
					else cam.unproject_position(unit.rig.position + Vector3(0, 162, 0))
				)
				var angle = 0.0 if unit.face > 0 else PI
				var col = Color(Schools.LIGHT[unit.style])
				for k in 4:
					draw_arc(
						p,
						unit.reach * (0.68 + phase * 0.5) - k * 6,
						angle - 0.84,
						angle + 0.39,
						36,
						Color(col, 0.87 - k * 0.21),
						5,
						true
					)
	label("ASSIST   " + str(max(0, ceil(wait))), 43, 134, 18)


func toggle_view():
	safe_view = not safe_view
	get_viewport().disable_3d = safe_view
	switcher.text = "3D • ARMOR" if safe_view else "USE SAFE 2D"
	if not safe_view:
		cam.make_current()
	queue_redraw()


func draw_safe():
	draw_texture_rect(load("res://assets/valley.jpg"), Rect2(0, -32, 1280, 680), false)
	for x in range(0, 1300, 80):
		draw_rect(Rect2(x, 473, 12, 69), Color("381f1c"))
		draw_rect(Rect2(x - 3, 474, 18, 6), Color("ca8942"))
	for y in [485, 512]:
		draw_rect(Rect2(0, y, 1280, 9), Color("633328"))
	draw_texture_rect(
		load("res://assets/monastery_stone_floor_diff_1k.jpg"),
		Rect2(0, 540, 1280, 180),
		false,
		Color("79777e")
	)
	draw_line(Vector2(0, 540), Vector2(1280, 540), Color("bb9156"), 3)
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
		draw_circle(Vector2(2, -186), 26, ink)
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
		var tip = hand + Vector2(112, -8) if f.cd > 0.12 else hand + Vector2(48, -103)
		draw_line(hand, tip, Color("b5bbce"), 8, true)
		draw_line(hand + Vector2(3, 0), tip + Vector2(3, 0), Color(Schools.LIGHT[f.style]), 3, true)
		if Schools.axe(f.style):
			draw_set_transform(f.position + tip * Vector2(f.face, 1), (tip - hand).angle() * f.face)
			draw_colored_polygon(
				PackedVector2Array(
					[
						Vector2(-32, -42),
						Vector2(25, -35),
						Vector2(13, 0),
						Vector2(25, 35),
						Vector2(-32, 42),
						Vector2(-9, 0)
					]
				),
				cloth
			)
		draw_set_transform(Vector2.ZERO)


func forge_sound(freq):
	var wave = AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var buf = PackedByteArray()
	buf.resize(13230)
	for i in 6615:
		var t = i / 22050.0
		var value = (
			0.58 * sin(TAU * freq * t * (1.0 - t)) * exp(-16 * t)
			+ 0.3 * randf_range(-1, 1) * exp(-42 * t)
			+ 0.1 * sin(TAU * freq * 4.1 * t) * exp(-12 * t)
		)
		buf.encode_s16(i * 2, int(30000 * value))
	wave.data = buf
	return wave
