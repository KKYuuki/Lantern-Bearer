extends Interactable

@export var target_floor_path: String = ""
@export var target_spawn_marker: String = "PlayerSpawn"
@export var required_memory_id: String = ""
@export var locked_message: String = "The way is sealed."
@export var blocked_flag: String = ""
@export var blocked_message: String = ""
@export var required_flag: String = ""
@export var required_flag_message: String = ""

var _transitioning: bool = false


func _ready() -> void:
	interaction_name = "Enter"


## Shows a message in the blue typewriter box (falls back to plain text).
func _show_message(message: String) -> void:
	var prompt := get_tree().get_first_node_in_group("interaction_prompt")
	if prompt == null:
		return
	if prompt.has_method("show_message"):
		prompt.show_message(message)
	else:
		prompt.text = message
		prompt.show()


func interact(_player: Node) -> void:
	if _transitioning:
		return

	if blocked_flag != "" and GameManager.has_flag(blocked_flag):
		_show_message(blocked_message)
		return

	if required_flag != "" and not GameManager.has_flag(required_flag):
		_show_message(required_flag_message)
		return

	if required_memory_id != "" and not GameManager.has_memory(required_memory_id):
		_show_message(locked_message)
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
