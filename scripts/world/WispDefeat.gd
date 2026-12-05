extends "res://scripts/world/BossIntro.gd"
## Floor5 Wisp defeat sequence. Reuses the BossIntro cinematic/dialogue
## presentation, but is triggered by the boss HealthComponent.died signal
## instead of a BossIntroTrigger Area2D. After the 16-line dialogue, Wisp's
## death and restoration sequence leads into the paused ending scene.

const ENDING_SCENE_PATH := "res://scenes/ui/WispEnding.tscn"
const FLOOR5_TEST_SCENE_PATH := "res://scenes/world/floors/Floor5Test.tscn"
const MEMORY_IDS: Array[String] = [
	"elder_memory",
	"kellan_memory",
	"mira_memory",
	"sella_quill_memory",
]
const RESTORATION_FLASH_PEAK := 0.28
const RESTORATION_FLASH_IN_TIME := 0.18
const RESTORATION_FLASH_OUT_TIME := 0.45
const FADE_TO_BLACK_TIME := 0.75

var _restoration_done: bool = false
var _ending_started: bool = false


func _ready() -> void:
	# Keep dialogue, tweens, and the ending transition processing while paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	dialogue_panel.hide()

	if use_dialogue_style:
		dialogue_panel.add_theme_stylebox_override("panel", DialogueStyle.make_box())
		DialogueStyle.pin_to_bottom(dialogue_panel)
		dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_boss = get_node_or_null(boss_path)
	if _boss == null:
		push_error("WispDefeat: boss not found at path: %s" % boss_path)
		return

	var health := _boss.get_node_or_null("HealthComponent") as HealthComponent
	if health == null:
		push_error("WispDefeat: HealthComponent not found on boss.")
		return

	health.died.connect(_on_boss_defeated)

	# If the player already finished the sequence on a previous visit,
	# the village portal at Wisp's spawn is already unlocked.
	var portal := _find_village_return()
	if portal != null and GameManager.has_flag("first_lantern_restored"):
		portal.show()


func _on_boss_defeated() -> void:
	# Lock down the whole encounter immediately: freezes enemy AI,
	# projectiles, player physics, and all combat damage until the
	# ending UI releases the pause when the player returns to the title.
	get_tree().paused = true
	# Let the boss settle into his idle state first.
	await get_tree().create_timer(1.3).timeout
	if not is_instance_valid(_boss):
		get_tree().paused = false
		return
	_start_intro()


func _finish() -> void:
	if _ending_started:
		return
	if _restoration_done or not _memories_ready():
		get_tree().paused = false
		super._finish()
		return
	_restoration_done = true
	_ending_started = true
	_active = false
	dialogue_panel.hide()
	_run_death_sequence()


func _memories_ready() -> bool:
	for memory_id in MEMORY_IDS:
		if not GameManager.has_memory(memory_id):
			push_warning("WispDefeat: missing memory '%s'; skipping ending sequence." % memory_id)
			return false
	return true


func _run_death_sequence() -> void:
	# Camera is still focused on the boss from the dialogue cinematic;
	# return it to the player before the death animation.
	if _camera != null:
		var cam_out := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		cam_out.set_parallel(true)
		cam_out.tween_property(_camera, "zoom", _cam_zoom_orig, zoom_out_time)
		cam_out.tween_property(_camera, "position", _cam_pos_orig, zoom_out_time)
		await cam_out.finished
		_camera.position_smoothing_enabled = _cam_smoothing_orig
	if is_instance_valid(_player):
		_player.set("dialogue_active", _prev_dialogue_active)

	# Play the existing death animation before restoring Wisp visually.
	if is_instance_valid(_boss) and _boss.has_method("play_death"):
		await _boss.play_death()
	_restore_wisp_visual()

	GameManager.set_flag("first_lantern_restored")
	var portal := _find_village_return()
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path == FLOOR5_TEST_SCENE_PATH:
		if portal != null:
			portal.show()
		get_tree().paused = false
		return
	await _play_restoration_flash_and_open_ending()


func _restore_wisp_visual() -> void:
	if not is_instance_valid(_boss):
		push_error("WispDefeat: Wisp was missing during the restoration sequence.")
		return
	var wisp_sprite := _boss.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if (
		wisp_sprite == null
		or wisp_sprite.sprite_frames == null
		or not wisp_sprite.sprite_frames.has_animation(&"idle")
	):
		push_error("WispDefeat: Wisp's idle animation was not available for restoration.")
		return
	wisp_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	wisp_sprite.play(&"idle")


func _play_restoration_flash_and_open_ending() -> void:
	var flash_layer := CanvasLayer.new()
	flash_layer.layer = 127
	flash_layer.process_mode = Node.PROCESS_MODE_ALWAYS

	var flash_rect := ColorRect.new()
	flash_rect.color = Color(1.0, 0.78, 0.28, 0.0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	flash_layer.add_child(flash_rect)
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(flash_layer)

	var restoration_tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	restoration_tween.tween_property(flash_rect, "color:a", RESTORATION_FLASH_PEAK, RESTORATION_FLASH_IN_TIME)
	restoration_tween.tween_property(flash_rect, "color:a", 0.0, RESTORATION_FLASH_OUT_TIME)
	await restoration_tween.finished

	flash_rect.color = Color(0, 0, 0, 0)
	var fade_tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade_tween.tween_property(flash_rect, "color:a", 1.0, FADE_TO_BLACK_TIME)
	await fade_tween.finished

	var error := get_tree().change_scene_to_file(ENDING_SCENE_PATH)
	if error != OK:
		flash_layer.queue_free()
		var portal := _find_village_return()
		if portal != null:
			portal.show()
		get_tree().paused = false
		push_error("WispDefeat: failed to load ending scene: %s" % ENDING_SCENE_PATH)


func _find_village_return() -> CanvasItem:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("VillageReturn") as CanvasItem
