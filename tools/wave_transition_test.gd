extends SceneTree
## Headless regression check for model reuse and stage rotation across Waves.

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
	quit()
