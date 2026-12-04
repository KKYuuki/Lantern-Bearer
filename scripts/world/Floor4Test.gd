extends Node2D


func _ready() -> void:
	var world := $World
	world._current_floor = $World/Floor4

	var marker := $World/Floor4/ForestSpawnArea/PlayerSpawn as Marker2D
	if marker != null:
		$Player.global_position = marker.global_position

	var death_screen := $UILayer/DeathScreen
	GameManager.player_died.connect(death_screen.show_death_screen)
