extends SceneTree


func _initialize() -> void:
	var packed: PackedScene = load("res://scenes/world/floors/Floor2.tscn")
	var floor: Node = packed.instantiate()
	root.add_child(floor)

	for child in floor.get_children():
		if child is TileMapLayer and child.get_used_cells().size() > 0:
			var f := FileAccess.open("res://tools/%s_cells.csv" % child.name, FileAccess.WRITE)
			for c in child.get_used_cells():
				var src: int = child.get_cell_source_id(c)
				var ac: Vector2i = child.get_cell_atlas_coords(c)
				var alt: int = child.get_cell_alternative_tile(c)
				f.store_line("%d,%d,%d,%d,%d,%d" % [c.x, c.y, src, ac.x, ac.y, alt])
			f.close()
			print("wrote %s: %d cells" % [child.name, child.get_used_cells().size()])

	var marker := floor.find_child("PlayerSpawn", true, false) as Marker2D
	print("PlayerSpawn global_position=", marker.global_position if marker else "NOT FOUND")
	quit()
