extends Control

const TITLE_SCENE_PATH := "res://scenes/ui/OpeningSequence.tscn"
const TYPEWRITER_SPEED := 32.0
const NARRATION: PackedStringArray = [
	"I remember now... The village. The people. The light we swore to protect.",
	"For so long, I believed everything was lost. But you never gave up, even when I could no longer remember you.",
	"You brought back the memories, restored the light, and reminded me of the promise we made.",
	"I may have forgotten our past, but you helped me find my way home.",
	"Thank you, my old friend.",
]

enum EndingState {
	NARRATION,
	END_CARD,
}

@onready var _narration_group: Control = $Narration
@onready var _speaker_label: Label = $Narration/SpeakerLabel
@onready var _narration_label: Label = $Narration/NarrationLabel
@onready var _advance_hint: Label = $Narration/AdvanceHint
@onready var _end_card: Control = $EndCard
@onready var _return_button: Button = $EndCard/ReturnToTitleButton

var _state: EndingState = EndingState.NARRATION
var _passage_index: int = 0
var _page_shown_frame: int = -1
var _typing_tween: Tween
var _returning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_end_card.hide()
	_speaker_label.text = "Wisp"
	_return_button.pressed.connect(_return_to_title)
	_show_passage()


func _unhandled_input(event: InputEvent) -> void:
	if _returning:
		return
	if _state == EndingState.END_CARD:
		if _is_advance_key_input(event):
			_return_to_title()
			get_viewport().set_input_as_handled()
		return
	if _state != EndingState.NARRATION or not _is_advance_input(event):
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
		_show_end_card()


func _show_end_card() -> void:
	_state = EndingState.END_CARD
	_narration_group.hide()
	_end_card.show()
	_return_button.grab_focus()


func _return_to_title() -> void:
	if _returning:
		return
	_returning = true

	var tree := get_tree()
	var was_paused := tree.paused
	tree.paused = false
	var error := tree.change_scene_to_file(TITLE_SCENE_PATH)
	if error != OK:
		tree.paused = was_paused
		_returning = false
		push_error("WispEnding: failed to load title scene: %s" % TITLE_SCENE_PATH)
