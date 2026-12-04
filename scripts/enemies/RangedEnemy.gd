extends "res://scripts/enemies/Enemy.gd"

@export var preferred_range: float = 180.0
@export var projectile_scene: PackedScene = preload("res://scenes/projectiles/EnemyProjectile.tscn")
@export var projectile_speed: float = 150.0
@export var projectile_damage: int = 10
@export var muzzle_offset: float = 30.0
@export var arena_bounds: Rect2 = Rect2(0, 0, 1664, 1312)


func _physics_process(_delta: float) -> void:
	if _dead or player == null:
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	if sprite != null:
		sprite.flip_h = to_player.x < 0.0

	if distance <= detection_range:
		if distance > preferred_range:
			var direction := global_position.direction_to(player.global_position)
			velocity = direction * move_speed
			move_and_slide()
		else:
			velocity = Vector2.ZERO
			attack_player()
	else:
		velocity = Vector2.ZERO

	_update_locomotion_anim()


func attack_player() -> void:
	if not can_attack or _dead:
		return

	can_attack = false

	_fire_projectile()
	_start_attack_anim()

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func _fire_projectile() -> void:
	if player == null:
		return

	var proj := projectile_scene.instantiate()
	var direction := global_position.direction_to(player.global_position)
	proj.velocity = direction * projectile_speed
	proj.damage = projectile_damage
	proj.arena_bounds = arena_bounds
	get_parent().add_child(proj)
	proj.global_position = global_position + direction * muzzle_offset
