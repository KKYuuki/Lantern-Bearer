extends Interactable

@export var npc_name: String = "Villager"
@export var memory_id: String = ""
@export_multiline var personality: String = ""
@export_multiline var initial_dialogue: String = ""
@export_multiline var restored_dialogue: String = ""
@export var upgrade_memory_id: String = ""
@export_multiline var upgrade_dialogue: String = ""
@export var return_memory_id: String = ""
@export var return_flag: String = ""
@export var sprite_frames: SpriteFrames
@export var sprite_vertical_offset: float = -8.0
## Typewriter speed in characters per second.
@export var type_speed: float = 40.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_prompt: Label = $InteractPrompt
@onready var dialogue_panel: PanelContainer = $DialogueLayer/DialoguePanel
@onready var dialogue_label: Label = $DialogueLayer/DialoguePanel/DialogueText

var _dialogue_pages: PackedStringArray = []
var _current_page: int = 0
var _player: Node = null
var _open_frame: int = -1
var _upgrade_dialogue_shown: bool = false
var _type_tween: Tween = null


func _ready() -> void:
	interaction_name = "Talk"
	interact_prompt.text = "E - " + interaction_name
	interact_prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	body_entered.connect(_on_prompt_body_entered)
	body_exited.connect(_on_prompt_body_exited)
	add_to_group("village_npcs")
	dialogue_panel.add_theme_stylebox_override("panel", DialogueStyle.make_box())
	DialogueStyle.pin_to_bottom(dialogue_panel)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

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
	if body.is_in_group("player") and not dialogue_panel.visible:
		interact_prompt.show()


func _on_prompt_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		interact_prompt.hide()


func _update_dialogue_label() -> void:
	if _dialogue_pages.is_empty():
		dialogue_label.text = npc_name
		_finish_typing()
	else:
		dialogue_label.text = "%s\n%s" % [npc_name, _dialogue_pages[_current_page]]
		_start_typing()
	DialogueStyle.fit_height(dialogue_panel)


# --- Typewriter -------------------------------------------------------------

func _start_typing() -> void:
	if _type_tween != null:
		_type_tween.kill()
	var total := dialogue_label.get_total_character_count()
	# The NPC's name shows right away; only the sentence types out.
	var start := mini(npc_name.length() + 1, total)
	dialogue_label.visible_characters = start
	_type_tween = create_tween()
	_type_tween.tween_property(dialogue_label, "visible_characters", total,
			float(total - start) / maxf(type_speed, 1.0))
	_type_tween.finished.connect(_finish_typing)


func _is_typing() -> bool:
	return _type_tween != null and _type_tween.is_running()


func _finish_typing() -> void:
	if _type_tween != null:
		_type_tween.kill()
		_type_tween = null
	dialogue_label.visible_characters = -1


# ----------------------------------------------------------------------------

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
		# First press finishes the sentence; the next press goes to the next page.
		if _is_typing():
			_finish_typing()
		else:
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

	if return_memory_id != "" and return_flag != "" \
			and GameManager.has_memory(return_memory_id):
		GameManager.set_flag(return_flag)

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
		interact_prompt.hide()
		dialogue_panel.show()
		_update_dialogue_label()
		_open_frame = Engine.get_process_frames()
		if _player != null:
			_player.set("dialogue_active", true)


func close_dialogue() -> void:
	_finish_typing()
	_current_page = 0
	var was_open := dialogue_panel.visible
	dialogue_panel.hide()
	_open_frame = -1
	if was_open and _player is Node2D and has_method("overlaps_body") \
			and call("overlaps_body", _player):
		interact_prompt.show()
	if _player != null:
		_player.set("dialogue_active", false)
	if _upgrade_dialogue_shown:
		_upgrade_dialogue_shown = false
		var tutorial := get_tree().get_first_node_in_group("tutorial_overlay")
		if tutorial != null and tutorial.has_method("show_tutorial"):
			tutorial.show_tutorial()
