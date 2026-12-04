extends CharacterBody2D

@export var move_speed: float = 55.0
@export var detection_range: float = 150.0
@export var attack_range: float = 25.0
@export var attack_damage: int = 10
@export var attack_cooldown: float = 1.0

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var health_component: HealthComponent = $HealthComponent

var player: Node2D
var can_attack: bool = true
var _attack_anim_active: bool = false
var _dead: bool = false


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	health_component.died.connect(_on_enemy_died)
	if _has_anim(&"attack"):
		sprite.animation_finished.connect(_on_attack_anim_finished)


func _physics_process(_delta: float) -> void:
	if _dead or player == null:
		return

	var to_player := player.global_position - global_position
	var distance := to_player.length()
	if sprite != null:
		sprite.flip_h = to_player.x < 0.0

	if distance <= detection_range:
		if distance > attack_range:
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
	if not can_attack:
		return

	can_attack = false

	if player.has_method("take_damage"):
		player.take_damage(attack_damage)

	_start_attack_anim()

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func take_damage(amount: int) -> void:
	health_component.take_damage(amount)


func _has_anim(anim_name: StringName) -> bool:
	return sprite != null and sprite.sprite_frames != null \
		and sprite.sprite_frames.has_animation(anim_name)


func _play_anim(anim_name: StringName) -> void:
	if sprite.animation == anim_name and sprite.is_playing():
		return
	sprite.play(anim_name)


func _update_locomotion_anim() -> void:
	if _dead or _attack_anim_active or sprite == null or sprite.sprite_frames == null:
		return
	if velocity != Vector2.ZERO:
		if _has_anim(&"walk"):
			_play_anim(&"walk")
		elif _has_anim(&"idle"):
			_play_anim(&"idle")
	elif _has_anim(&"idle"):
		_play_anim(&"idle")
	elif _has_anim(&"walk"):
		_play_anim(&"walk")


func _start_attack_anim() -> void:
	if not _has_anim(&"attack"):
		return
	_attack_anim_active = true
	_play_anim(&"attack")


func _on_attack_anim_finished() -> void:
	if sprite.animation == &"attack":
		_attack_anim_active = false
		_update_locomotion_anim()


func _on_enemy_died() -> void:
	if _dead:
		return
	_dead = true
	velocity = Vector2.ZERO
	if not _has_anim(&"death"):
		queue_free()
		return
	_attack_anim_active = false
	set_deferred("collision_layer", 0)
	_play_anim(&"death")
	await sprite.animation_finished
	queue_free()
