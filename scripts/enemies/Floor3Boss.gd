extends CharacterBody2D

const PROJECTILE_SCENE := preload("res://scenes/projectiles/EnemyProjectile.tscn")
const MARKER_SCENE := preload("res://scenes/projectiles/TelegraphMarker.tscn")

enum Attack {
	VOID_BARRAGE,
	SPIRAL,
	MEMORY_RAIN,
	HOLLOW_PULSE,
}

@export var max_health: int = 600
@export var move_speed: float = 50.0
@export var detection_range: float = 460.0
@export var stop_distance: float = 90.0
@export var arena_bounds_local: Rect2 = Rect2(0, 0, 1600, 1280)

@export var attack_cooldown_min: float = 2.0
@export var attack_cooldown_max: float = 3.0
@export var telegraph_time: float = 0.9
@export var recovery_time: float = 1.4

@export var projectile_speed: float = 150.0
@export var projectile_damage: int = 10

@export var barrage_count: int = 5
@export var barrage_spread_degrees: float = 32.0
@export var barrage_shot_interval: float = 0.09

@export var spiral_projectiles_per_stream: int = 12
@export var spiral_tick_interval: float = 0.14
@export var spiral_angle_step: float = 0.38

@export var rain_count: int = 6
@export var rain_radius: float = 150.0
@export var rain_fall_speed: float = 320.0
@export var rain_spawn_height: float = 460.0
@export var rain_marker_time: float = 1.1

@export var pulse_count: int = 16
@export var pulse_gap_slots: int = 1
@export var pulse_second_ring_delay: float = 0.45
@export var pulse_ring_offset_degrees: float = 11.25

@onready var health_component: HealthComponent = $HealthComponent
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_body: StaticBody2D = $AttackBody

var player: Node2D
var combat_enabled: bool = false
var _dead: bool = false
var _attack_timer: float = 1.0
var _attack_running: bool = false
var _last_attack: int = -1
var _projectiles: Array[Node] = []
var _markers: Array[Node] = []


func _ready() -> void:
	if GameManager.has_flag("floor3_boss_defeated"):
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

	var solid := _attack_running and not _dead
	if (attack_body.collision_layer == 1) != solid:
		attack_body.collision_layer = 1 if solid else 0

	if _attack_running:
		velocity = Vector2.ZERO
		_play_anim(&"attacking")
		return

	if player != null and combat_enabled:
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
	else:
		velocity = Vector2.ZERO
	move_and_slide()

	if velocity != Vector2.ZERO:
		_play_anim(&"chasing")
	else:
		_play_anim(&"idle")

	if (_attack_timer <= 0.0 and not _attack_running and combat_enabled
			and player != null
			and global_position.distance_to(player.global_position) <= detection_range):
		_run_attack_cycle()


func start_combat() -> void:
	combat_enabled = true
	AudioManager.play_boss_music(self)


func take_damage(amount: int) -> void:
	if _dead:
		return
	health_component.take_damage(amount)


func _play_anim(anim_name: StringName) -> void:
	if sprite.animation != anim_name:
		sprite.play(anim_name)


func _pick_attack() -> int:
	var atk := randi() % 4
	if atk == _last_attack:
		atk = (atk + 1 + randi() % 3) % 4
	_last_attack = atk
	return atk


func _run_attack_cycle() -> void:
	_attack_running = true
	var atk := _pick_attack()

	sprite.modulate = Color(2.2, 0.6, 2.2)
	await get_tree().create_timer(telegraph_time).timeout
	sprite.modulate = Color.WHITE
	if _dead:
		_attack_running = false
		return

	match atk:
		Attack.VOID_BARRAGE:
			await _void_barrage()
		Attack.SPIRAL:
			await _spiral()
		Attack.MEMORY_RAIN:
			await _memory_rain()
		Attack.HOLLOW_PULSE:
			await _hollow_pulse()

	if _dead:
		_attack_running = false
		return

	await get_tree().create_timer(recovery_time).timeout
	_attack_running = false
	_attack_timer = randf_range(attack_cooldown_min, attack_cooldown_max)


func _arena_global_rect() -> Rect2:
	return get_parent().get_global_transform() * arena_bounds_local


func _spawn_projectile(spawn_pos: Vector2, vel: Vector2, damage: int = -1) -> void:
	var proj := PROJECTILE_SCENE.instantiate()
	proj.velocity = vel
	proj.damage = projectile_damage if damage < 0 else damage
	proj.arena_bounds = _arena_global_rect()
	get_parent().add_child(proj)
	proj.global_position = spawn_pos
	_projectiles.append(proj)


func _spawn_marker(pos: Vector2, warn_time: float) -> Node2D:
	var marker := MARKER_SCENE.instantiate()
	marker.warn_time = warn_time
	get_parent().add_child(marker)
	marker.global_position = pos
	_markers.append(marker)
	return marker


func _void_barrage() -> void:
	if player == null:
		return
	var base_angle := global_position.direction_to(player.global_position).angle()
	var muzzle_offset := 30.0
	for i in barrage_count:
		if _dead:
			return
		var t: float = float(i) / max(barrage_count - 1, 1) - 0.5
		var ang := base_angle + deg_to_rad(t * barrage_spread_degrees)
		var dir := Vector2.from_angle(ang)
		_spawn_projectile(global_position + dir * muzzle_offset, dir * projectile_speed)
		await get_tree().create_timer(barrage_shot_interval).timeout


func _spiral() -> void:
	var angle := randf() * TAU
	for i in spiral_projectiles_per_stream:
		if _dead:
			return
		for arm in 2:
			_spawn_projectile(
				global_position,
				Vector2.from_angle(angle + arm * PI) * projectile_speed
			)
		angle += spiral_angle_step
		await get_tree().create_timer(spiral_tick_interval).timeout


func _memory_rain() -> void:
	if player == null:
		return
	for i in rain_count:
		if _dead:
			return
		var target := player.global_position \
			+ Vector2(randf_range(-rain_radius, rain_radius),
				randf_range(-rain_radius, rain_radius))
		_spawn_marker(target, rain_marker_time)
		_rain_drop(target)
		await get_tree().create_timer(0.08).timeout


func _rain_drop(target: Vector2) -> void:
	await get_tree().create_timer(rain_marker_time).timeout
	if _dead:
		return
	_spawn_projectile(
		target + Vector2(0, -rain_spawn_height),
		Vector2(0, rain_fall_speed)
	)


func _hollow_pulse() -> void:
	if player == null:
		return
	var gap_angle := global_position.direction_to(player.global_position).angle()
	_pulse_ring(gap_angle)
	if _dead:
		return
	await get_tree().create_timer(pulse_second_ring_delay).timeout
	if _dead:
		return
	_pulse_ring(gap_angle + deg_to_rad(pulse_ring_offset_degrees))


func _pulse_ring(gap_angle: float) -> void:
	var step := TAU / pulse_count
	var gap_half_width := step * (pulse_gap_slots + 0.5)
	for i in pulse_count:
		var ang := i * step
		var d_gap := absf(wrapf(ang - gap_angle, -PI, PI))
		var d_opp := absf(wrapf(ang - gap_angle - PI, -PI, PI))
		if d_gap < gap_half_width or d_opp < gap_half_width:
			continue
		_spawn_projectile(
			global_position,
			Vector2.from_angle(ang) * projectile_speed
		)


func _on_boss_died() -> void:
	if _dead:
		return
	_dead = true
	velocity = Vector2.ZERO
	attack_body.collision_layer = 0

	for proj in _projectiles:
		if is_instance_valid(proj):
			proj.queue_free()
	_projectiles.clear()
	for marker in _markers:
		if is_instance_valid(marker):
			marker.queue_free()
	_markers.clear()

	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)

	if sprite.sprite_frames.has_animation(&"death"):
		sprite.play(&"death")
		await sprite.animation_finished
	queue_free()
