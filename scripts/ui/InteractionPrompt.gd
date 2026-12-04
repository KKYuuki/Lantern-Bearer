extends Label
## Bottom "E - ..." prompt, plus a blue message box (with typewriter text)
## used by portals and other interactables via show_message().

## Typewriter speed for messages, in characters per second.
@export var type_speed: float = 40.0

var _msg_layer: CanvasLayer
var _msg_panel: PanelContainer
var _msg_label: Label
var _type_tween: Tween = null
var _open_frame: int = -1


func _ready() -> void:
	add_to_group("interaction_prompt")
	hide()
	_build_message_box()


func show_prompt(target: Interactable) -> void:
	# NPCs have their own label above their head, so skip the bottom one.
	if target.has_node("InteractPrompt"):
		hide()
		return
	# Don't put the small prompt behind an open message box.
	if _msg_panel.visible:
		return
	text = "E - " + target.interaction_name
	show()


func hide_prompt(_target: Interactable = null) -> void:
	hide()
	_hide_message()


## Show a message in the blue box, typed out letter by letter.
## Pressing a key while it types finishes the sentence; pressing again closes it.
func show_message(message: String) -> void:
	# Pressing E again on the same message: finish it instead of restarting.
	if _msg_panel.visible and _msg_label.text == message:
		if _is_typing():
			_finish_typing()
		return
	hide()
	_msg_label.text = message
	_msg_panel.show()
	DialogueStyle.fit_height(_msg_panel)
	_open_frame = Engine.get_process_frames()
	_start_typing()


func _input(event: InputEvent) -> void:
	if not _msg_panel.visible:
		return
	if Engine.get_process_frames() == _open_frame:
		return
	var is_press := false
	if event is InputEventKey:
		is_press = event.pressed and not event.echo
	elif event is InputEventMouseButton or event is InputEventJoypadButton:
		is_press = event.pressed
	if not is_press:
		return
	if _is_typing():
		_finish_typing()
		get_viewport().set_input_as_handled()
	else:
		_hide_message()


# --- Message box ------------------------------------------------------------

func _build_message_box() -> void:
	_msg_layer = CanvasLayer.new()
	_msg_layer.layer = 10
	add_child(_msg_layer)

	_msg_panel = PanelContainer.new()
	_msg_panel.add_theme_stylebox_override("panel", DialogueStyle.make_box())
	_msg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_msg_layer.add_child(_msg_panel)
	DialogueStyle.pin_to_bottom(_msg_panel)

	_msg_label = Label.new()
	_msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Same font look as the small prompt.
	_msg_label.label_settings = label_settings
	_msg_label.add_theme_font_override("font", get_theme_font("font"))
	_msg_label.add_theme_font_size_override("font_size", get_theme_font_size("font_size"))
	_msg_panel.add_child(_msg_label)

	_msg_panel.hide()


func _hide_message() -> void:
	_finish_typing()
	if _msg_panel != null:
		_msg_panel.hide()
	_open_frame = -1


# --- Typewriter -------------------------------------------------------------

func _start_typing() -> void:
	if _type_tween != null:
		_type_tween.kill()
	var total := _msg_label.get_total_character_count()
	_msg_label.visible_characters = 0
	_type_tween = create_tween()
	_type_tween.tween_property(_msg_label, "visible_characters", total,
			float(total) / maxf(type_speed, 1.0))
	_type_tween.finished.connect(_finish_typing)


func _is_typing() -> bool:
	return _type_tween != null and _type_tween.is_running()


func _finish_typing() -> void:
	if _type_tween != null:
		_type_tween.kill()
		_type_tween = null
	if _msg_label != null:
		_msg_label.visible_characters = -1
