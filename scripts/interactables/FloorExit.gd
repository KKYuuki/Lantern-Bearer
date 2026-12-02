extends Interactable

@export var target_floor_path: String = ""
@export var target_spawn_marker: String = "PlayerSpawn"

var _transitioning: bool = false


func _ready() -> void:
	interaction_name = "Enter"


func interact(_player: Node) -> void:
	if _transitioning:
		return

	if target_floor_path == "":
		push_error("FloorExit: target_floor_path is not configured.")
		return

	if not ResourceLoader.exists(target_floor_path):
		push_error("FloorExit: target floor scene not found: %s" % target_floor_path)
		return

	var world := get_tree().current_scene.get_node_or_null("World")
	if world == null or not world.has_method("change_floor"):
		push_error("FloorExit: World node with change_floor() not found.")
		return

	_transitioning = true
	world.change_floor(target_floor_path, target_spawn_marker)

	await get_tree().process_frame
	_transitioning = false
