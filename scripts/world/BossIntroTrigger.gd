extends Area2D

signal intro_requested

## Optional progression gates. Empty strings preserve the original
## always-fire, one-shot behavior used by the boss intros.
@export var required_flag: String = ""
@export var blocked_flag: String = ""

var _fired: bool = false


func _ready() -> void:
	if blocked_flag != "" and GameManager.has_flag(blocked_flag):
		set_deferred("monitoring", false)
		return
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _fired or not body.is_in_group("player"):
		return
	if required_flag != "" and not GameManager.has_flag(required_flag):
		return
	_fired = true
	set_deferred("monitoring", false)
	intro_requested.emit()
