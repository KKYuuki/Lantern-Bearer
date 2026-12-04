
extends Node
class_name HealthComponent

signal health_changed(current_health: int, max_health: int)
signal died

@export var max_health: int = 100

var current_health: int


func _ready() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)


func take_damage(amount: int) -> void:
	if current_health <= 0:
		return

	current_health = max(current_health - amount, 0)
	health_changed.emit(current_health, max_health)

	if current_health == 0:
		died.emit()


func heal(amount: int) -> void:
	current_health = min(current_health + amount, max_health)
	health_changed.emit(current_health, max_health)


func increase_max_health(amount: int, restore_new_health: bool = true) -> void:
	if amount <= 0:
		return

	max_health += amount
	if restore_new_health:
		current_health = mini(current_health + amount, max_health)
	else:
		current_health = mini(current_health, max_health)
	health_changed.emit(current_health, max_health)


func reset_health() -> void:
	current_health = max_health
	health_changed.emit(current_health, max_health)
