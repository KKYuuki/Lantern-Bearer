extends CharacterBody2D

const ENEMY_SCENE_PATH := "res://scenes/enemies/Enemy.tscn"

@export var max_health: int = 500
@export var detection_range: float = 200.0
@export var dash_speed: float = 400.0
@export var dash_duration: float = 0.4
@export var dash_damage: int = 30
@export var dash_cooldown: float = 2.2
@export var dash_hit_radius: float = 24.0
@export var summon_cooldown: float = 6.5
@export var summon_offset: Vector2 = Vector2(48, 0)

@onready var health_component: HealthComponent = $HealthComponent

var player: Node2D
var _dead: bool = false

var _dashing: bool = false
var _dash_timer: float = 0.0
var _dash_direction: Vector2 = Vector2.ZERO
var _dash_hit_pending: bool = false
var _dash_cooldown_timer: float = 0.0
var _summon_cooldown_timer: float = 0.0


func _ready() -> void:
	if GameManager.has_flag("floor2_boss_defeated"):
		queue_free()
		return
	health_component.max_health = max_health
	health_component.reset_health()
	health_component.died.connect(_on_boss_died)
	player = get_tree().get_first_node_in_group("player")


func _physics_process(delta: float) -> void:
	if _dead:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if _dash_cooldown_timer > 0.0:
		_dash_cooldown_timer = max(_dash_cooldown_timer - delta, 0.0)

	if _summon_cooldown_timer > 0.0:
		_summon_cooldown_timer = max(_summon_cooldown_timer - delta, 0.0)

	if _dashing:
		_tick_dash(delta)
		return

	if player == null:
		return

	var distance_to_player := global_position.distance_to(player.global_position)

	if distance_to_player <= detection_range \
			and _dash_cooldown_timer <= 0.0:
		_start_dash()
		return

	if distance_to_player <= detection_range \
			and _summon_cooldown_timer <= 0.0:
		_summon()


func start_combat() -> void:
	AudioManager.play_boss_music(self)


func take_damage(amount: int) -> void:
	if _dead:
		return
	health_component.take_damage(amount)


func _start_dash() -> void:
	_dash_direction = global_position.direction_to(player.global_position)
	_dashing = true
	_dash_timer = dash_duration
	_dash_hit_pending = true
	_dash_cooldown_timer = dash_cooldown


func _tick_dash(delta: float) -> void:
	_dash_timer -= delta
	velocity = _dash_direction * dash_speed
	move_and_slide()

	if _dash_hit_pending and player != null \
			and global_position.distance_to(player.global_position) <= dash_hit_radius \
			and player.has_method("take_damage"):
		_dash_hit_pending = false
		player.take_damage(dash_damage)

	var blocked := get_slide_collision_count() > 0
	if _dash_timer <= 0.0 or blocked:
		_end_dash()


func _summon() -> void:
	_summon_cooldown_timer = summon_cooldown

	var packed := load(ENEMY_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("Boss: failed to load enemy scene: %s" % ENEMY_SCENE_PATH)
		return

	var parent := get_parent()
	if parent == null:
		push_error("Boss: cannot summon, boss has no parent.")
		return

	for side in [-1.0, 1.0]:
		var enemy := packed.instantiate()
		parent.add_child(enemy)
		enemy.global_position = global_position + summon_offset * side


func _end_dash() -> void:
	_dashing = false
	_dash_hit_pending = false
	velocity = Vector2.ZERO


func _on_boss_died() -> void:
	if _dead:
		return
	_dead = true
	_dashing = false
	_dash_hit_pending = false
	velocity = Vector2.ZERO

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	queue_free()
