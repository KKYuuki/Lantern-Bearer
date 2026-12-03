extends Interactable

@export var npc_name: String = "Villager"
@export var memory_id: String = ""
@export_multiline var personality: String = ""
@export_multiline var initial_dialogue: String = ""
@export_multiline var restored_dialogue: String = ""
@export var upgrade_memory_id: String = ""
@export_multiline var upgrade_dialogue: String = ""
@export var sprite_frames: SpriteFrames
@export var sprite_vertical_offset: float = -8.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_prompt: Label = $InteractPrompt
@onready var dialogue_panel: PanelContainer = $DialogueLayer/DialoguePanel
@onready var dialogue_label: Label = $DialogueLayer/DialoguePanel/DialogueText

var _dialogue_pages: PackedStringArray = []
var _current_page: int = 0
var _player: Node = null
var _open_frame: int = -1
var _upgrade_dialogue_shown: bool = false


func _ready() -> void:
	interaction_name = "Talk"
	interact_prompt.text = "E - " + interaction_name
	interact_prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	body_entered.connect(_on_prompt_body_entered)
	body_exited.connect(_on_prompt_body_exited)
	add_to_group("village_npcs")

	if sprite_frames == null:
		push_error("%s has no SpriteFrames resource assigned." % npc_name)
	elif not sprite_frames.has_animation("idle"):
		push_error("%s SpriteFrames resource is missing the idle animation." % npc_name)
	else:
		animated_sprite.sprite_frames = sprite_frames
		animated_sprite.position.y = sprite_vertical_offset
		animated_sprite.play("idle")

	_dialogue_pages = initial_dialogue.replace("\r\n", "\n").split("\n\n")
	for i in _dialogue_pages.size():
		_dialogue_pages[i] = _dialogue_pages[i].strip_edges()
	_update_dialogue_label()
	dialogue_panel.hide()


func _on_prompt_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_prompt.show()


func _on_prompt_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_prompt.hide()


func _update_dialogue_label() -> void:
	if _dialogue_pages.is_empty():
		dialogue_label.text = npc_name
	else:
		dialogue_label.text = "%s\n%s" % [npc_name, _dialogue_pages[_current_page]]


func _advance_dialogue() -> void:
	_current_page += 1
	if _current_page >= _dialogue_pages.size():
		close_dialogue()
	else:
		_update_dialogue_label()


func _input(event: InputEvent) -> void:
	if not dialogue_panel.visible:
		return
	if Engine.get_process_frames() == _open_frame:
		return

	var is_press := false
	if event is InputEventKey:
		is_press = event.pressed and not event.echo
	elif event is InputEventMouseButton:
		is_press = event.pressed
	elif event is InputEventJoypadButton:
		is_press = event.pressed

	if is_press:
		_advance_dialogue()
		get_viewport().set_input_as_handled()


func _get_dialogue_source() -> String:
	if upgrade_memory_id != "" and upgrade_dialogue != "" \
			and GameManager.has_memory(upgrade_memory_id) \
			and not GameManager.has_flag("kellan_healing_upgrade_done"):
		return upgrade_dialogue
	var source := initial_dialogue
	if memory_id != "" and restored_dialogue != "" and GameManager.has_memory(memory_id):
		source = restored_dialogue
	return source


func interact(player: Node) -> void:
	_player = player

	for npc in get_tree().get_nodes_in_group("village_npcs"):
		if npc != self:
			npc.close_dialogue()

	if dialogue_panel.visible:
		close_dialogue()
	else:
		var source := _get_dialogue_source()
		_upgrade_dialogue_shown = source == upgrade_dialogue and upgrade_dialogue != ""
		_dialogue_pages = source.replace("\r\n", "\n").split("\n\n")
		for i in _dialogue_pages.size():
			_dialogue_pages[i] = _dialogue_pages[i].strip_edges()
		_current_page = 0
		_update_dialogue_label()
		dialogue_panel.show()
		_open_frame = Engine.get_process_frames()
		if _player != null:
			_player.set("dialogue_active", true)


func close_dialogue() -> void:
	_current_page = 0
	dialogue_panel.hide()
	_open_frame = -1
	if _player != null:
		_player.set("dialogue_active", false)
	if _upgrade_dialogue_shown:
		_upgrade_dialogue_shown = false
		var tutorial := get_tree().get_first_node_in_group("tutorial_overlay")
		if tutorial != null and tutorial.has_method("show_tutorial"):
			tutorial.show_tutorial()
