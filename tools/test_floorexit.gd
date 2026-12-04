extends SceneTree

var _done := false

func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	if _done:
		return
	_done = true
	var gm := root.get_node_or_null("GameManager")
	print("GameManager node: ", gm)
	var script: Script = load("res://scripts/interactables/FloorExit.gd")

	var e1 := Area2D.new()
	e1.set_script(script)
	e1.set("target_floor_path", "res://scenes/world/floors/Floor1.tscn")
	root.add_child(e1)
	print("CASE1 empty id:")
	e1.interact(null)

	var e2 := Area2D.new()
	e2.set_script(script)
	e2.set("target_floor_path", "res://scenes/world/floors/Floor1.tscn")
	e2.set("required_memory_id", "kellan_memory")
	root.add_child(e2)
	print("CASE2 missing memory (expect silence):")
	e2.interact(null)

	if gm:
		gm.collect_memory("kellan_memory")
	print("CASE3 memory collected:")
	e2.interact(null)

	quit()
