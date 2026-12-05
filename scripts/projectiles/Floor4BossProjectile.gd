extends Area2D

@export var speed: float = 180.0
@export var damage: int = 20
@export var lifetime: float = 6.0
@export var arena_bounds: Rect2 = Rect2(0, 0, 1600, 1280)
@export var velocity: Vector2 = Vector2.ZERO
@export var slow_multiplier: float = 0.5
@export var effect_time: float = 2.0
@export var dash_lock_time: float = 2.0

var _age: float = 0.0
var _entered_arena: bool = false
var _hit: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if velocity == Vector2.ZERO:
		push_error("Floor4BossProjectile: velocity was not set before spawn.")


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
		queue_free()
		return
	if not body.is_in_group("player") or not body.has_method("take_damage"):
		return
	if body.get("is_dashing"):
		return
	_hit = true
	body.take_damage(damage)
	if effect_time > 0.0 and body.has_method("apply_slow"):
		body.apply_slow(slow_multiplier, effect_time)
	if dash_lock_time > 0.0 and body.has_method("apply_dash_lockout"):
		body.apply_dash_lockout(dash_lock_time)
	queue_free()
