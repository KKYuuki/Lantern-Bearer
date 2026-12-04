extends Node2D

@export var speaker_name: String = "Boss"
@export var dialogue_lines: PackedStringArray = [
	"You carry a light that remembers what the world has forgotten...",
	"Tell me, bearer... how many faces do you still remember?",
	"Their voices. Their laughter. The promises you made to them.",
	"I once tried to hold on to every soul that passed through this place.",
	"But memories fade... even the ones we desperately wish to keep.",
	"And when you forget someone... what remains of the bond you once shared?",
	"Show me, then. Show me that your light can preserve what mine could not.",
]

@export var intro_zoom: float = 2.3
@export var zoom_in_time: float = 1.0
@export var zoom_out_time: float = 0.9
@export var boss_path: NodePath = "../Floor3Boss"
@export var use_dialogue_style: bool = false
@export var completion_flag: String = ""

@onready var dialogue_panel: PanelContainer = $DialogueLayer/DialoguePanel
@onready var dialogue_label: Label = $DialogueLayer/DialoguePanel/DialogueText

var _player: Node = null
var _boss = null
var _camera: Camera2D = null
var _prev_dialogue_active: bool = false
var _active: bool = false
var _page: int = 0
var _open_frame: int = -1

var _cam_zoom_orig: Vector2 = Vector2.ZERO
var _cam_pos_orig: Vector2 = Vector2.ZERO
var _cam_smoothing_orig: bool = true


func _ready() -> void:
	dialogue_panel.hide()

	if use_dialogue_style:
		dialogue_panel.add_theme_stylebox_override("panel", DialogueStyle.make_box())
		DialogueStyle.pin_to_bottom(dialogue_panel)
		dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var trigger := get_node_or_null("../BossIntroTrigger")
	if trigger == null:
		push_error("BossIntro: BossIntroTrigger sibling not found.")
		return
	trigger.intro_requested.connect(_start_intro)

	_boss = get_node_or_null(boss_path)
	if _boss == null:
		push_error("BossIntro: boss sibling not found at path: %s" % boss_path)


func _start_intro() -> void:
	if _active:
		return
	_player = get_tree().get_first_node_in_group("player")
	if _player == null or _boss == null:
		return

	_camera = _player.get_node_or_null("Camera2D") as Camera2D
	if _camera == null:
		push_error("BossIntro: player Camera2D not found.")
		return

	_active = true
	_prev_dialogue_active = _player.get("dialogue_active")
	_player.set("dialogue_active", true)

	_cam_zoom_orig = _camera.zoom
	_cam_pos_orig = _camera.position
	_cam_smoothing_orig = _camera.position_smoothing_enabled
	_camera.position_smoothing_enabled = false

	_page = 0
	_open_frame = Engine.get_process_frames()
	_cinematic()


func _cinematic() -> void:
	var boss_focus: Vector2 = _boss.global_position - _player.global_position
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.set_parallel(true)
	tween.tween_property(_camera, "zoom", Vector2(intro_zoom, intro_zoom), zoom_in_time)
	tween.tween_property(_camera, "position", boss_focus, zoom_in_time)
	await tween.finished

	_show_page()
	dialogue_panel.show()


func _show_page() -> void:
	dialogue_label.text = "%s\n%s" % [speaker_name, dialogue_lines[_page]]


func _input(event: InputEvent) -> void:
	if not _active or not dialogue_panel.visible:
		return
	if Engine.get_process_frames() == _open_frame:
		return

	if event.is_action_pressed("interact"):
		_page += 1
		if _page >= dialogue_lines.size():
			_finish()
		else:
			_show_page()
		get_viewport().set_input_as_handled()


func _finish() -> void:
	_active = false
	dialogue_panel.hide()
	if completion_flag != "":
		GameManager.set_flag(completion_flag)
	_restore_camera()


func _restore_camera() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.set_parallel(true)
	tween.tween_property(_camera, "zoom", _cam_zoom_orig, zoom_out_time)
	tween.tween_property(_camera, "position", _cam_pos_orig, zoom_out_time)
	tween.finished.connect(_on_camera_restored)


func _on_camera_restored() -> void:
	_camera.position_smoothing_enabled = _cam_smoothing_orig
	_player.set("dialogue_active", _prev_dialogue_active)
	if _boss.has_method("start_combat"):
		_boss.start_combat()
