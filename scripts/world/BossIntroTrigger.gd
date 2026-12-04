extends Area2D

signal intro_requested

var _fired: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _fired or not body.is_in_group("player"):
		return
	_fired = true
	set_deferred("monitoring", false)
	intro_requested.emit()
