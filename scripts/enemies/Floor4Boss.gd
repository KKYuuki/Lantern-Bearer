extends CharacterBody2D

const MINION_SCENE := preload("res://scenes/enemies/floor4/Floor4BossMinion.tscn")
const PROJECTILE_SCENE := preload("res://scenes/projectiles/Floor4BossProjectile.tscn")

enum Attack {
	SUMMON,
	BOLT,
	DASH,
}

@export var max_health: int = 1400
@export var move_speed: float = 50.0
@export var detection_range: float = 460.0
@export var stop_distance: float = 90.0
@export var arena_bounds_local: Rect2 = Rect2()
@export var arena_margin: float = 24.0

@export var attack_cooldown_min: float = 2.0
@export var attack_cooldown_max: float = 3.2
@export var telegraph_time: float = 0.85
@export var recovery_time: float = 1.2

@export var minion_count: int = 3
@export var minion_spawn_radius: float = 70.0

@export var bolt_count: int = 3
@export var bolt_spread_degrees: float = 24.0
@export var bolt_shot_interval: float = 0.12
@export var bolt_speed: float = 180.0
@export var bolt_damage: int = 20
@export var bolt_slow_multiplier: float = 0.5
@export var bolt_effect_time: float = 2.0

@export var dash_speed: float = 700.0
@export var dash_duration: float = 0.35
@export var dash_damage: int = 20
@export var dash_hit_radius: float = 42.0
@export var dash_lock_time: float = 3.0

@onready var health_component: HealthComponent = $HealthComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D
var combat_enabled: bool = false
var _dead: bool = false
var _attack_timer: float = 1.5
var _attack_running: bool = false
var _last_attack: int = -1
var _minions: Array[Node] = []
var _projectiles: Array[Node] = []
var _dash_active: bool = false
var _dash_dir: Vector2 = Vector2.ZERO
var _dash_timer: float = 0.0
var _dash_hit_done: bool = false


func _ready() -> void:
	if GameManager.has_flag("floor4_boss_defeated"):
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

	if _attack_timer > 0.0:
		_attack_timer = max(_attack_timer - delta, 0.0)

	if (combat_enabled and player != null and not _attack_running
			and _attack_timer <= 0.0
			and global_position.distance_to(player.global_position) <= detection_range):
		_run_attack_cycle()

	if _dash_active:
		_dash_timer -= delta
		velocity = _dash_dir * dash_speed
		if not _dash_hit_done and player != null \
				and global_position.distance_to(player.global_position) <= dash_hit_radius:
			if not player.is_dashing:
				_dash_hit_done = true
				player.take_damage(dash_damage)
				player.apply_dash_lockout(dash_lock_time)
		if _dash_timer <= 0.0:
			_dash_active = false
			velocity = Vector2.ZERO
	elif _attack_running or player == null or not combat_enabled:
		velocity = Vector2.ZERO
	else:
		var to_player := player.global_position - global_position
		sprite.flip_h = to_player.x < 0.0
		var dist := to_player.length()
		if dist <= detection_range * 1.5:
			if dist > stop_distance:
				velocity = to_player / dist * move_speed
			elif dist < stop_distance * 0.6:
				var away := Vector2.RIGHT
				if dist >= 1.0:
					away = -to_player / dist
				velocity = away * move_speed
			else:
				velocity = Vector2.ZERO
		else:
			velocity = Vector2.ZERO

	move_and_slide()
	_clamp_to_arena()
	_play_anim(&"idle")


func start_combat() -> void:
	combat_enabled = true
	AudioManager.play_boss_music(self)


func take_damage(amount: int) -> void:
	if _dead:
		return
	health_component.take_damage(amount)


func _play_anim(anim_name: StringName) -> void:
	if sprite.sprite_frames.has_animation(anim_name) \
			and sprite.animation != anim_name:
		sprite.play(anim_name)


func _pick_attack() -> int:
	var atk := randi() % 3
	if atk == _last_attack:
		atk = (atk + 1 + randi() % 2) % 3
	_last_attack = atk
	return atk


func _run_attack_cycle() -> void:
	_attack_running = true
	var atk := _pick_attack()

	sprite.modulate = Color(0.5, 2.0, 0.7)
	await get_tree().create_timer(telegraph_time).timeout
	sprite.modulate = Color.WHITE
	if _dead:
		_attack_running = false
		return

	match atk:
		Attack.SUMMON:
			_summon_minions()
		Attack.BOLT:
			await _green_bolt()
		Attack.DASH:
			await _dash_attack()

	if _dead:
		_attack_running = false
		return

	await get_tree().create_timer(recovery_time).timeout
	_attack_running = false
	_attack_timer = randf_range(attack_cooldown_min, attack_cooldown_max)


func _summon_minions() -> void:
	for i in minion_count:
		if _dead:
			return
		var minion := MINION_SCENE.instantiate()
		get_parent().add_child(minion)
		var angle := TAU * float(i) / minion_count + randf_range(-0.3, 0.3)
		minion.global_position = global_position \
			+ Vector2.from_angle(angle) * minion_spawn_radius
		minion.set("arena_bounds_local", arena_bounds_local)
		_minions.append(minion)


func _green_bolt() -> void:
	if player == null:
		return
	var base_angle := global_position.direction_to(player.global_position).angle()
	var muzzle_offset := 40.0
	for i in bolt_count:
		if _dead:
			return
		var t: float = float(i) / max(bolt_count - 1, 1) - 0.5
		var ang := base_angle + deg_to_rad(t * bolt_spread_degrees)
		var dir := Vector2.from_angle(ang)
		var proj := PROJECTILE_SCENE.instantiate()
		proj.velocity = dir * bolt_speed
		proj.damage = bolt_damage
		proj.slow_multiplier = bolt_slow_multiplier
		proj.effect_time = bolt_effect_time
		proj.dash_lock_time = bolt_effect_time
		proj.arena_bounds = _projectile_bounds()
		get_parent().add_child(proj)
		proj.global_position = global_position + dir * muzzle_offset
		_projectiles.append(proj)
		await get_tree().create_timer(bolt_shot_interval).timeout


func _dash_attack() -> void:
	if player == null:
		return
	_dash_dir = global_position.direction_to(player.global_position)
	if _dash_dir == Vector2.ZERO:
		_dash_dir = Vector2.RIGHT
	_dash_active = true
	_dash_timer = dash_duration
	_dash_hit_done = false
	await get_tree().create_timer(dash_duration + 0.05).timeout
	_dash_active = false
	velocity = Vector2.ZERO


func _projectile_bounds() -> Rect2:
	if arena_bounds_local.size == Vector2.ZERO:
		return Rect2(-100000, -100000, 200000, 200000)
	return _arena_global_rect()


func _arena_global_rect() -> Rect2:
	return get_parent().get_global_transform() * arena_bounds_local


func _clamp_to_arena() -> void:
	if arena_bounds_local.size == Vector2.ZERO:
		return
	var rect := _arena_global_rect()
	var half := Vector2(24.0, 24.0)
	global_position = global_position.clamp(
		rect.position + half + Vector2(arena_margin, arena_margin),
		rect.end - half - Vector2(arena_margin, arena_margin)
	)


func _on_boss_died() -> void:
	if _dead:
		return
	_dead = true
	combat_enabled = false
	_attack_running = false
	_dash_active = false
	velocity = Vector2.ZERO

	for minion in _minions:
		if is_instance_valid(minion):
			minion.queue_free()
	_minions.clear()

	for proj in _projectiles:
		if is_instance_valid(proj):
			proj.queue_free()
	_projectiles.clear()

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	queue_free()
