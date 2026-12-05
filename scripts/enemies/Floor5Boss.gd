extends CharacterBody2D


class BurstRing:
	extends Node2D

	const RING_COLOR := Color(1.0, 0.85, 0.2, 0.9)
	const FILL_COLOR := Color(1.0, 0.85, 0.2, 0.07)
	const RING_WIDTH := 6.0

	var max_radius: float = 600.0
	var duration: float = 1.0
	var _t: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
		if _t >= duration:
			queue_free()

	func _draw() -> void:
		var radius := max_radius * minf(_t / duration, 1.0)
		draw_circle(Vector2.ZERO, radius, FILL_COLOR)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 96, RING_COLOR, RING_WIDTH, true)


@export var move_speed: float = 55.0
@export var engagement_range: float = 120.0
@export var burst_damage: int = 40
@export var burst_max_radius: float = 600.0
@export var burst_duration: float = 1.0
@export var dash_speed: float = 600.0
@export var dash_duration: float = 0.4
@export var dash_arrive_radius: float = 24.0
@export var dash_damage: int = 60
@export var dash_hit_radius: float = 42.0
@export var bullet_count: int = 8
@export var bullet_speed: float = 150.0
@export var bullet_damage: int = 10
@export var bullet_spawn_radius: float = 40.0
@export var bullet_arena_bounds: Rect2 = Rect2(0, 0, 1664, 1312)
@export var attack_range: float = 600.0
@export var attack_cooldown: float = 2.5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent

var player: Node2D
var _dead: bool = false
var _activated: bool = false
var _controller_started: bool = false
var _attack_running: bool = false
var _dash_active: bool = false
var _dash_target: Vector2 = Vector2.ZERO
var _dash_timer: float = 0.0
var _dash_fired: bool = false
var _dash_hit_done: bool = false
var _next_is_burst: bool = true


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	health_component.died.connect(_on_boss_died)


func activate(_body: Node2D = null) -> void:
	if _body != null and not _body.is_in_group("player"):
		return
	if _activated or _dead:
		return
	_activated = true
	AudioManager.play_boss_music(self)
	if not _controller_started:
		_controller_started = true
		_attack_controller()


func _physics_process(_delta: float) -> void:
	if _dead or player == null:
		return

	if not _activated:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if _attack_running:
		if _dash_active:
			_dash_timer -= _delta
			var to_target := _dash_target - global_position
			if to_target.length() <= dash_arrive_radius or _dash_timer <= 0.0:
				_dash_active = false
				if not _dash_fired:
					_dash_fired = true
					_fire_radial_burst()
				_attack_running = false
			else:
				velocity = to_target.normalized() * dash_speed
		else:
			velocity = Vector2.ZERO
		move_and_slide()
		if _dash_active and not _dash_hit_done and is_instance_valid(player) \
				and global_position.distance_to(player.global_position) <= dash_hit_radius:
			_dash_hit_done = true
			player.take_damage(dash_damage)
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	if sprite != null:
		sprite.flip_h = to_player.x < 0.0

	if distance > engagement_range:
		velocity = to_player.normalized() * move_speed
		_play_anim(&"movement")
	else:
		velocity = Vector2.ZERO
		_play_anim(&"idle")

	move_and_slide()


func _play_anim(anim_name: StringName) -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	if not sprite.sprite_frames.has_animation(anim_name):
		return
	if sprite.animation == anim_name and sprite.is_playing():
		return
	sprite.play(anim_name)


func take_damage(amount: int) -> void:
	if _dead:
		return
	health_component.take_damage(amount)


func _on_boss_died() -> void:
	if _dead:
		return
	_dead = true
	_attack_running = false
	_dash_active = false
	velocity = Vector2.ZERO
	collision_mask = 0
	# Wisp survives until the post-battle dialogue ends: stay visibly idle,
	# never play the death anim here. play_death() runs it after the dialogue.
	if sprite != null:
		sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	_play_anim(&"idle")


## Called by WispDefeat after the post-battle dialogue. Plays the death
## animation exactly once and holds the final frame. Safe to await.
func play_death() -> void:
	if sprite == null or sprite.sprite_frames == null \
			or not sprite.sprite_frames.has_animation(&"death"):
		return
	sprite.sprite_frames.set_animation_loop(&"death", false)
	sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	collision_layer = 0
	_play_anim(&"death")
	await sprite.animation_finished
	sprite.pause()


func _attack_controller() -> void:
	while not _dead:
		if not is_instance_valid(player):
			await get_tree().physics_frame
			continue
		if global_position.distance_to(player.global_position) > attack_range:
			await get_tree().physics_frame
			continue
		if _next_is_burst:
			await _perform_lantern_burst()
		else:
			_perform_spirit_dash()
			while _attack_running and not _dead:
				await get_tree().physics_frame
		_next_is_burst = not _next_is_burst
		if _dead:
			break
		await get_tree().create_timer(attack_cooldown).timeout


func _perform_lantern_burst() -> void:
	if _dead or _attack_running or not is_instance_valid(player):
		return
	print("[Wisp] Lantern Burst started")
	_attack_running = true
	velocity = Vector2.ZERO
	_play_anim(&"lanternburst")

	var ring := BurstRing.new()
	ring.max_radius = burst_max_radius
	ring.duration = burst_duration
	ring.z_index = 1
	add_child(ring)

	var hit := false
	var elapsed := 0.0
	while elapsed < burst_duration and not _dead:
		var delta := get_physics_process_delta_time()
		elapsed += delta
		if not hit and is_instance_valid(player):
			var radius := burst_max_radius * (elapsed / burst_duration)
			if radius >= global_position.distance_to(player.global_position):
				hit = true
				if _tree_blocks_player():
					print("[Wisp] Lantern Burst: player protected by tree")
				else:
					print("[Wisp] Lantern Burst: player HIT for %d" % burst_damage)
					player.take_damage(burst_damage, true)
		await get_tree().physics_frame

	_attack_running = false


func _tree_blocks_player() -> bool:
	if not is_instance_valid(player):
		return false
	var from := global_position
	var to := player.global_position
	var segment := to - from
	var length := segment.length()
	if length < 1.0:
		return false
	var direction := segment / length

	var shape := RectangleShape2D.new()
	shape.size = Vector2(length + 48.0, 20.0)
	var xform := Transform2D(direction.angle(), (from + to) * 0.5)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = xform
	query.exclude = [get_rid()]
	var hits := get_world_2d().direct_space_state.intersect_shape(query, 32)

	var trunk_t := INF
	var other_t := INF
	for hit in hits:
		var collider = hit["collider"]
		if collider == null or not is_instance_valid(collider):
			continue
		var t: float = (collider.global_position - from).dot(direction) / length
		if t < 0.0 or t > 1.0:
			continue
		if collider.name == "TrunkCollision":
			trunk_t = minf(trunk_t, t)
		else:
			other_t = minf(other_t, t)
	return trunk_t < other_t


func _perform_spirit_dash() -> void:
	if _dead or _attack_running or not is_instance_valid(player):
		return
	print("[Wisp] Spirit Dash started -> target %s" % str(player.global_position))
	_attack_running = true
	_dash_active = true
	_dash_fired = false
	_dash_hit_done = false
	_dash_target = player.global_position
	_dash_timer = dash_duration
	velocity = Vector2.ZERO
	_play_anim(&"spiritdash")


func _fire_radial_burst() -> void:
	print("[Wisp] Spirit Dash: firing %d bullets" % bullet_count)
	var projectile_scene := preload("res://scenes/projectiles/EnemyProjectile.tscn")
	for i in bullet_count:
		var direction := Vector2.RIGHT.rotated(TAU * float(i) / float(bullet_count))
		var proj := projectile_scene.instantiate()
		proj.velocity = direction * bullet_speed
		proj.damage = bullet_damage
		proj.arena_bounds = bullet_arena_bounds
		get_parent().add_child(proj)
		proj.global_position = global_position + direction * bullet_spawn_radius
