extends SceneTree
## Headless regression check for model reuse, stage rotation, lane physics and
## the Shinobi Storm story flow.

const Schools = preload("res://scripts/Schools.gd")
const MAX_TRANSITION_MS := 250.0
const MAX_NODE_GROWTH := 100


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var game = load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	# Let the threaded model warmup finish before measuring transitions.
	for frame in 90:
		await process_frame
	game.start("WAVE")
	await process_frame
	var player_id: int = game.a.get_instance_id()
	var opponent_id: int = game.b.get_instance_id()
	var baseline_nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var slowest_transition := 0.0
	for step in 15:
		var start_usec := Time.get_ticks_usec()
		game.advance_wave()
		slowest_transition = maxf(slowest_transition, (Time.get_ticks_usec() - start_usec) / 1000.0)
		for frame in 2:
			await process_frame
		var expected_stage := int((game.level - 1) / 5.0) % 3
		var nodes := int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
		if game.a.get_instance_id() != player_id or game.b.get_instance_id() != opponent_id:
			push_error("Wave advance replaced a fighter node instead of reusing it")
			quit(1)
			return
		if game.a.rig.model_root == null or game.b.rig.model_root == null:
			push_error("A 3D fighter model was lost during a wave advance")
			quit(2)
			return
		if game.stage.stage_index != expected_stage:
			push_error("Stage did not rotate at the expected wave boundary")
			quit(3)
			return
		if nodes > baseline_nodes + MAX_NODE_GROWTH:
			push_error("Scene node count grew across wave advances")
			quit(4)
			return
		if slowest_transition > MAX_TRANSITION_MS:
			push_error("A wave transition exceeded the 250 ms CPU setup budget")
			quit(5)
			return
	game.start("PRACTICE")
	var victim_x: float = game.b.position.x
	game.hit(game.a, game.b, 20.0, false)
	if game.b.vx <= 0.0 or game.b.hp != 80:
		push_error("A clean hit did not apply damage and directional momentum")
		quit(6)
		return
	game.tick(game.b, 0.06)
	if game.b.position.x <= victim_x + 9.0:
		push_error("Hit momentum did not move the target after contact")
		quit(7)
		return
	game.b.position.x = 1229.0
	game.b.vx = 400.0
	game.tick(game.b, 0.016)
	if game.b.position.x > 1230.0 or game.b.vx >= 0.0:
		push_error("Arena wall collision did not clamp and rebound the fighter")
		quit(8)
		return
	game.b.position.y = 530.0
	game.b.vy = 900.0
	game.b.landing = 0.0
	game.tick(game.b, 0.016)
	if game.b.position.y != 540.0 or game.b.landing <= 0.0:
		push_error("Airborne fighter did not land on the 3D arena floor")
		quit(9)
		return
	print("PASS: 15 wave advances; stable fighter IDs, bounded node count, rotating stages; max setup %.1f ms" % slowest_transition)
	print("PASS: directional hit force, wall rebound and grounded landing")

	# --- Shinobi Storm story flow ---
	game.story_cleared = 0
	game._save_progress()
	game.menu()
	game._story_start(1)
	if not game.dialogue_active or game.story_chapter != 1 or game.story_step != 0:
		push_error("Story chapter did not open with its intro dialogue")
		quit(10)
		return
	game._advance_dialogue()
	game._advance_dialogue()
	game._finish_dialogue()
	if game.mode != "STORY" or game.story_step != 0 or game.b.style != 6 or not game.running:
		push_error("Story fight did not start against the Emberfall boss faction")
		quit(11)
		return
	for round in 4:
		game.b.hp = 0
		game._physics_process(0.016)
		if round < 3:
			if game.mode != "STORY" or game.story_step != round + 1 or not game.running:
				push_error("Story did not advance to wave %d after a KO" % (round + 2))
				quit(12)
				return
	if not game.dialogue_active or game.dialogue_after != "story_clear":
		push_error("Chapter clear did not play the outro dialogue")
		quit(13)
		return
	game._finish_dialogue()
	if game.story_cleared != 1 or Schools.unlocked(2, game.story_cleared) != true:
		push_error("Clearing a chapter did not persist progress and unlock RAIDEN")
		quit(14)
		return
	if game.menu_locked(2):
		push_error("A story-unlocked fighter is still locked on the select screen")
		quit(15)
		return
	game.story_cleared = 0
	game._save_progress()
	print("PASS: story chapter dialogue, three-rival gauntlet, boss, unlock and save")
	quit()
