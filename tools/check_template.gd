extends SceneTree

func _initialize() -> void:
	var packed: PackedScene = load("res://scenes/world/floors/Floor2.tscn")
	if packed == null:
		printerr("FAIL: Floor2.tscn did not load")
		quit(1)
		return
	var floor: Node = packed.instantiate()
	root.add_child(floor)
	var mb := floor.get_node_or_null("MapBoundaries")
	var t := mb.get_node_or_null("SquareCollisionTemplate") as StaticBody2D
	if t == null:
		printerr("FAIL: template not found")
		quit(1)
		return
	var cs := t.get_node_or_null("CollisionShape2D") as CollisionShape2D
	var rect := cs.shape as RectangleShape2D
	print("template position=", t.position, " global=", t.global_position)
	print("shape size=", rect.size, " disabled=", cs.disabled)
	print("body layer=", t.collision_layer, " mask=", t.collision_mask)
	# compare with existing boundary
	var rb := mb.get_node("RightBoundary") as StaticBody2D
	print("RightBoundary layer=", rb.collision_layer, " mask=", rb.collision_mask)
	quit()
