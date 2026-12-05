extends ProgressBar
## Dash cooldown bar. Reads the player's actual dash_cooldown_timer each
## frame so the fill always reflects real cooldown state.

var player: Node


func _ready() -> void:
	call_deferred("connect_to_player")


func connect_to_player() -> void:
	player = get_tree().get_first_node_in_group("player")

	if player == null:
		push_error("Dash HUD: Player not found!")
		return

	min_value = 0
	max_value = 1
	show_percentage = false


func _process(_delta: float) -> void:
	if player == null:
		return

	var cooldown: float = player.get("dash_cooldown")
	var remaining: float = player.get("dash_cooldown_timer")

	if cooldown <= 0.0:
		value = 1.0
	else:
		value = clampf(1.0 - remaining / cooldown, 0.0, 1.0)
