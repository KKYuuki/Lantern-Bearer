extends Control

const FLAG_NAME := "kellan_healing_upgrade_done"

var _open_frame: int = -1


func _ready() -> void:
	add_to_group("tutorial_overlay")
	hide()


func show_tutorial() -> void:
	_open_frame = Engine.get_process_frames()
	show()

	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		player.set("dialogue_active", true)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Engine.get_process_frames() == _open_frame:
		return

	if event.is_action_pressed("interact"):
		GameManager.set_flag(FLAG_NAME)
		hide()

		var player := get_tree().get_first_node_in_group("player")
		if player != null:
			player.set("dialogue_active", false)

		get_viewport().set_input_as_handled()
