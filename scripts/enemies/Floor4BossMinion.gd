extends CharacterBody2D

@export var max_health: int = 50
@export var move_speed: float = 90.0
@export var detection_range: float = 420.0
@export var contact_range: float = 30.0
@export var contact_damage: int = 10
@export var contact_cooldown: float = 0.8
@export var arena_bounds_local: Rect2 = Rect2()
@export var arena_margin: float = 16.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D
var _dead: bool = false
var _hit_cooldown: float = 0.0


func _ready() -> void:
	health_component.max_health = max_health
	health_component.reset_health()
	health_component.died.connect(_on_minion_died)
	player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if _dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if _hit_cooldown > 0.0:
		_hit_cooldown = max(_hit_cooldown - delta, 0.0)

	if player != null:
		var to_player := player.global_position - global_position
		sprite.flip_h = to_player.x < 0.0
		var dist := to_player.length()
		if dist <= detection_range:
			velocity = to_player / max(dist, 1.0) * move_speed if dist > contact_range else Vector2.ZERO
		else:
			velocity = Vector2.ZERO
		if dist <= contact_range and _hit_cooldown <= 0.0:
			_hit_cooldown = contact_cooldown
			player.take_damage(contact_damage)
	else:
		velocity = Vector2.ZERO

	move_and_slide()
	_clamp_to_arena()
	_play_anim(&"idle")


func take_damage(amount: int) -> void:
	if _dead:
		return
	health_component.take_damage(amount)


func _play_anim(anim_name: StringName) -> void:
	if sprite.sprite_frames.has_animation(anim_name) \
			and sprite.animation != anim_name:
		sprite.play(anim_name)


func _arena_global_rect() -> Rect2:
	return get_parent().get_global_transform() * arena_bounds_local


func _clamp_to_arena() -> void:
	if arena_bounds_local.size == Vector2.ZERO:
		return
	var rect := _arena_global_rect()
	var half := Vector2(12.0, 12.0)
	global_position = global_position.clamp(
		rect.position + half + Vector2(arena_margin, arena_margin),
		rect.end - half - Vector2(arena_margin, arena_margin)
	)


func _on_minion_died() -> void:
	if _dead:
		return
	_dead = true
	velocity = Vector2.ZERO

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	queue_free()
