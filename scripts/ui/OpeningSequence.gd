extends Control

const GAMEPLAY_SCENE := "res://scenes/main.tscn"
const INTRO_MUSIC: AudioStream = preload("res://assets/audio/intro.mp3")
const GAMEPLAY_MUSIC: AudioStream = preload("res://assets/audio/background music.mp3")
const TYPEWRITER_SPEED := 32.0
const FADE_OUT_DURATION := 0.8
const BLACK_HOLD_DURATION := 0.35
const FADE_IN_DURATION := 1.0
const NARRATION: PackedStringArray = [
	"Before the darkness, there was a village protected by the light of the First Lantern.",
	"Its light carried the memories of those who lived beneath it — their stories, their promises, and everything that made them who they were.",
	"But something came from the darkness. The light faded, and the memories began to disappear.",
	"Now, a lone traveler awakens with a lantern in hand.",
	"The path ahead is forgotten. The truth lies buried.",
	"And the last light still waits.",
]

enum SequenceState {
	TITLE,
	NARRATOR,
}

class FadeOverlay extends CanvasLayer:
	var fade_rect: ColorRect
	var fade_in_duration: float
	var gameplay_music: AudioStream
	var _gameplay_scene: Node
	var _previous_process_mode: Node.ProcessMode = Node.PROCESS_MODE_INHERIT

	func _init(duration: float, music: AudioStream) -> void:
		layer = 127
		fade_in_duration = duration
		gameplay_music = music
		fade_rect = ColorRect.new()
		fade_rect.color = Color(0, 0, 0, 0)
		fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(fade_rect)
		fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func begin_fade_in() -> void:
		var scene := get_tree().current_scene
		if scene == null:
			push_error("OpeningSequence: gameplay scene was not ready for fade-in.")
			queue_free()
			return
		_gameplay_scene = scene
		_previous_process_mode = scene.process_mode
		scene.process_mode = Node.PROCESS_MODE_DISABLED
		AudioManager.play_music(gameplay_music)

		var fade_in := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fade_in.tween_property(fade_rect, "color:a", 0.0, fade_in_duration)
		fade_in.tween_callback(_finish_fade_in)

	func _finish_fade_in() -> void:
		if is_instance_valid(_gameplay_scene):
			_gameplay_scene.process_mode = _previous_process_mode
		queue_free()


@onready var _title_screen: Control = $TitleScreen
@onready var _start_button: Button = $TitleScreen/StartButton
@onready var _narrator_screen: Control = $NarratorScreen
@onready var _narration_label: Label = $NarratorScreen/NarrationLabel
@onready var _advance_hint: Label = $NarratorScreen/AdvanceHint

var _state: SequenceState = SequenceState.TITLE
var _passage_index: int = 0
var _page_shown_frame: int = -1
var _typing_tween: Tween
var _prompt_tween: Tween
var _transitioning: bool = false


func _ready() -> void:
	_narrator_screen.hide()
	_advance_hint.hide()
	_start_button.pressed.connect(_begin_narration)
	_start_button.grab_focus()
	_start_prompt_pulse()
	AudioManager.play_music(INTRO_MUSIC)


func _unhandled_input(event: InputEvent) -> void:
	if _transitioning:
		return

	if _state == SequenceState.TITLE:
		if _is_advance_key_input(event):
			_begin_narration()
			get_viewport().set_input_as_handled()
		return

	if _state != SequenceState.NARRATOR or not _is_advance_input(event):
		return
	if Engine.get_process_frames() == _page_shown_frame:
		return

	if _is_typing():
		_finish_typing()
	else:
		_advance_narration()
	get_viewport().set_input_as_handled()


func _is_advance_input(event: InputEvent) -> bool:
	if event is InputEventKey:
		return _is_advance_key_input(event)
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		return mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	return false


func _is_advance_key_input(event: InputEvent) -> bool:
	if not event is InputEventKey:
		return false
	var key_event := event as InputEventKey
	return key_event.pressed and not key_event.echo and (
		key_event.keycode == KEY_ENTER
		or key_event.keycode == KEY_KP_ENTER
		or key_event.keycode == KEY_SPACE
		or key_event.physical_keycode == KEY_ENTER
		or key_event.physical_keycode == KEY_KP_ENTER
		or key_event.physical_keycode == KEY_SPACE
	)


func _begin_narration() -> void:
	if _state != SequenceState.TITLE:
		return
	_state = SequenceState.NARRATOR
	_stop_prompt_pulse()
	_title_screen.hide()
	_narrator_screen.show()
	_passage_index = 0
	_show_passage()


func _show_passage() -> void:
	_narration_label.text = NARRATION[_passage_index]
	_narration_label.visible_characters = 0
	_advance_hint.hide()
	_page_shown_frame = Engine.get_process_frames()

	var character_count := _narration_label.get_total_character_count()
	_typing_tween = create_tween()
	_typing_tween.tween_property(
		_narration_label,
		"visible_characters",
		character_count,
		float(character_count) / TYPEWRITER_SPEED
	)
	_typing_tween.finished.connect(_finish_typing)


func _is_typing() -> bool:
	return _typing_tween != null and _typing_tween.is_running()


func _finish_typing() -> void:
	if _typing_tween != null:
		_typing_tween.kill()
		_typing_tween = null
	_narration_label.visible_characters = -1
	_advance_hint.show()


func _advance_narration() -> void:
	_passage_index += 1
	if _passage_index < NARRATION.size():
		_show_passage()
	else:
		_enter_gameplay()


func _enter_gameplay() -> void:
	if _transitioning:
		return
	_transitioning = true

	var tree := get_tree()
	var fade_layer := FadeOverlay.new(FADE_IN_DURATION, GAMEPLAY_MUSIC)
	tree.root.add_child(fade_layer)

	var fade_out := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(fade_layer.fade_rect, "color:a", 1.0, FADE_OUT_DURATION)
	fade_out.tween_interval(BLACK_HOLD_DURATION)
	fade_out.tween_callback(_load_gameplay_behind_fade.bind(tree, fade_layer))


func _load_gameplay_behind_fade(tree: SceneTree, fade_layer: FadeOverlay) -> void:
	var on_scene_changed := Callable(fade_layer, "begin_fade_in")
	tree.scene_changed.connect(on_scene_changed, CONNECT_ONE_SHOT)
	var error := tree.change_scene_to_file(GAMEPLAY_SCENE)
	if error != OK:
		tree.scene_changed.disconnect(on_scene_changed)
		fade_layer.queue_free()
		_transitioning = false
		push_error("OpeningSequence: failed to load gameplay scene: %s" % GAMEPLAY_SCENE)


func _start_prompt_pulse() -> void:
	_start_button.modulate.a = 1.0
	_prompt_tween = create_tween().set_loops()
	_prompt_tween.tween_property(_start_button, "modulate:a", 0.65, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_prompt_tween.tween_property(_start_button, "modulate:a", 1.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_prompt_pulse() -> void:
	if _prompt_tween != null:
		_prompt_tween.kill()
		_prompt_tween = null
