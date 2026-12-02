extends Node2D

var _current_floor: Node = null


func _ready() -> void:
	_current_floor = get_node_or_null("Floor1")


func change_floor(floor_scene_path: String, spawn_marker_name: String = "PlayerSpawn") -> void:
	if not ResourceLoader.exists(floor_scene_path):
		push_error("WorldManager: floor scene not found: %s" % floor_scene_path)
		return

	var packed := load(floor_scene_path) as PackedScene
	if packed == null:
		push_error("WorldManager: failed to load PackedScene: %s" % floor_scene_path)
		return

	var new_floor := packed.instantiate()
	add_child(new_floor)

	var marker := new_floor.find_child(spawn_marker_name, true, false) as Marker2D
	if marker == null:
		push_error("WorldManager: spawn marker '%s' not found in %s" % [spawn_marker_name, floor_scene_path])
		new_floor.queue_free()
		return

	if _current_floor != null and _current_floor != new_floor:
		_current_floor.queue_free()
	_current_floor = new_floor

	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		push_error("WorldManager: player node not found in 'player' group")
		return

	player.global_position = marker.global_position
