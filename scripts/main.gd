extends Control


func _ready() -> void:
	var player := $Player as CharacterBody2D
	var player_spawn := $World/Floor1/ForestSpawnArea/PlayerSpawn as Marker2D

	if player == null:
		push_error("Main: Player node was not found at $Player.")
		return
	if player_spawn == null:
		push_error("Main: PlayerSpawn marker was not found at $World/Floor1/ForestSpawnArea/PlayerSpawn.")
		return

	player.global_position = player_spawn.global_position

	var death_screen := $UILayer/DeathScreen
	GameManager.player_died.connect(death_screen.show_death_screen)

	var title := Label.new()
	title.text = "Lantern Bearer"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(title)
