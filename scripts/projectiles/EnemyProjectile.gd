extends Area2D

@export var speed: float = 150.0
@export var damage: int = 10
@export var lifetime: float = 6.0
@export var arena_bounds: Rect2 = Rect2(0, 0, 1600, 1280)
@export var velocity: Vector2 = Vector2.ZERO

var _age: float = 0.0
var _entered_arena: bool = false
var _hit: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if velocity == Vector2.ZERO:
		push_error("EnemyProjectile: velocity was not set before spawn.")


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_age += delta

	if arena_bounds.has_point(global_position):
		_entered_arena = true
	elif _entered_arena:
		queue_free()
		return

	if _age >= lifetime:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _hit:
		return
	if body is StaticBody2D:
		# Enemy attack hitboxes (e.g. the Lich's AttackBody) are StaticBody2D
		# children of enemies; they must not destroy the enemy's own shots.
		var parent := body.get_parent()
		if parent is Node and parent.is_in_group("enemies"):
			return
		queue_free()
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		_hit = true
		body.take_damage(damage)
		queue_free()
