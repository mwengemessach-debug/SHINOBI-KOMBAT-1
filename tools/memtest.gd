extends SceneTree

func _init() -> void:
	var before := int(Performance.get_monitor(Performance.MEMORY_STATIC))
	print("BASELINE_STATIC_MB=", before / 1048576.0)
	var total := 0
	for m in ["Barbarian", "Knight", "Mage", "Rogue", "Rogue_Hooded"]:
		var ps: PackedScene = load("res://assets/characters/" + String(m) + ".glb")
		if ps == null:
			print(m, " FAILED TO LOAD")
			continue
		var node: Node = ps.instantiate()
		var after := int(Performance.get_monitor(Performance.MEMORY_STATIC))
		print(m, "_DELTA_MB=", (after - before) / 1048576.0)
		total += after - before
		before = after
		node.free()
	print("FIVE_MODELS_TOTAL_MB=", total / 1048576.0)
	quit()
