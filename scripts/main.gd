extends Control


func _ready() -> void:
	var floor_spawn: Marker2D = $World/Floor1/ForestSpawnArea/PlayerSpawn
	$Player.global_position = floor_spawn.global_position

	var title := Label.new()
	title.text = "Lantern Bearer"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(title)
