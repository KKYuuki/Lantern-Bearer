extends SceneTree

func _initialize() -> void:
	var packed := load("res://scenes/interactables/FloorExit.tscn")
	if packed == null:
		print("FAIL: scene failed to load")
		quit()
		return
	var inst = packed.instantiate()
	root.add_child(inst)
	print("root: ", inst.name, " type: ", inst.get_class(), " script: ", inst.get_script().resource_path)
	var shape_node = inst.get_node_or_null("CollisionShape2D")
	print("shape node: ", shape_node != null, " shape: ", shape_node.shape, " radius: ", shape_node.shape.radius if shape_node and shape_node.shape else "n/a")
	print("target_floor_path='", inst.target_floor_path, "' target_spawn_marker='", inst.target_spawn_marker, "' required_memory_id='", inst.required_memory_id, "' locked_message='", inst.locked_message, "'")
	print("connections body_entered: ", inst.is_connected("body_entered", Callable(inst, "_on_body_entered")))
	print("connections body_exited: ", inst.is_connected("body_exited", Callable(inst, "_on_body_exited")))
	quit()
