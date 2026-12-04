extends Node2D


func _ready() -> void:
	_build_floor()
	var death_screen := $UILayer/DeathScreen
	GameManager.player_died.connect(death_screen.show_death_screen)


func _build_floor() -> void:
	var layer: TileMapLayer = $Arena/GroundLayer
	for x in range(-55, 55):
		for y in range(-42, 42):
			layer.set_cell(Vector2i(x, y), 0, Vector2i(4, (x * 31 + y * 17) % 10))
