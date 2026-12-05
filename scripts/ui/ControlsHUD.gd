extends PanelContainer
## Bottom-right controls guide. Reads the actual Input Map bindings at
## runtime so displayed keys always match project.godot.

const ACTIONS: Array[String] = ["attack", "lantern", "dash"]
const HEAL_FLAG := "kellan_healing_upgrade_done"
const KEY_COLOR := Color(1.0, 0.85, 0.4)
const NAME_COLOR := Color(0.85, 0.85, 0.9)

var _box: VBoxContainer
var _heal_row_added: bool = false


func _ready() -> void:
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 2)
	add_child(_box)

	for action in ACTIONS:
		_add_action_row(action)

	if GameManager.has_flag(HEAL_FLAG):
		_heal_row_added = true
		_add_action_row("heal")

	GameManager.flag_set.connect(_on_flag_set)


func _on_flag_set(flag_name: String) -> void:
	if flag_name == HEAL_FLAG and not _heal_row_added:
		_heal_row_added = true
		_add_action_row("heal")


func _add_action_row(action: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var name_label := Label.new()
	name_label.text = action.to_upper()
	name_label.custom_minimum_size.x = 64.0
	name_label.add_theme_color_override("font_color", NAME_COLOR)
	row.add_child(name_label)

	var key_label := Label.new()
	key_label.text = _key_text(action)
	key_label.add_theme_color_override("font_color", KEY_COLOR)
	row.add_child(key_label)

	_box.add_child(row)


func _key_text(action: String) -> String:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var code: int = event.keycode if event.keycode != 0 else event.physical_keycode
			return OS.get_keycode_string(code)
		if event is InputEventMouseButton:
			return "LMB" if event.button_index == MOUSE_BUTTON_LEFT else "RMB"
	return "?"
