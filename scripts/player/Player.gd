
extends CharacterBody2D

@export var move_speed: float = 120.0
@export var attack_damage: int = 25
@export var dash_speed: float = 400.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 0.9

@onready var health_component: HealthComponent = $HealthComponent
@onready var attack_area: Area2D = $AttackArea
@onready var lantern: LanternComponent = $LanternComponent

var facing_direction: Vector2 = Vector2.DOWN
var can_attack: bool = true
var current_interactable: Interactable = null
var dialogue_active: bool = false
var is_dashing: bool = false
var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_direction: Vector2 = Vector2.DOWN
var speed_multiplier: float = 1.0
var _slow_timer: float = 0.0
var _dash_lock_timer: float = 0.0


func _ready() -> void:
	health_component.died.connect(_on_player_died)


func _physics_process(_delta: float) -> void:
	if dialogue_active:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	if input_direction != Vector2.ZERO:
		facing_direction = input_direction

	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer = max(dash_cooldown_timer - _delta, 0.0)

	if _slow_timer > 0.0:
		_slow_timer -= _delta
		if _slow_timer <= 0.0:
			speed_multiplier = 1.0
	if _dash_lock_timer > 0.0:
		_dash_lock_timer = max(_dash_lock_timer - _delta, 0.0)

	if is_dashing:
		dash_timer -= _delta
		velocity = dash_direction * dash_speed
		if dash_timer <= 0.0:
			is_dashing = false
			dash_cooldown_timer = dash_cooldown
	else:
		velocity = input_direction * move_speed * speed_multiplier

	move_and_slide()


func _input(event: InputEvent) -> void:
	if dialogue_active:
		return

	if event.is_action_pressed("attack"):
		perform_attack()

	if event.is_action_pressed("lantern"):
		lantern.toggle_lantern()

	if event.is_action_pressed("interact"):
		if current_interactable != null:
			current_interactable.interact(self)

	if event.is_action_pressed("dash"):
		try_dash()

	if event.is_action_pressed("heal"):
		if not (event is InputEventKey and event.echo):
			try_heal()


func perform_attack() -> void:
	if not can_attack:
		return

	can_attack = false

	attack_area.position = facing_direction * 20

	for body in attack_area.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			body.take_damage(attack_damage)

	await get_tree().create_timer(0.3).timeout
	can_attack = true


func try_dash() -> void:
	if is_dashing or dash_cooldown_timer > 0.0 or _dash_lock_timer > 0.0:
		return

	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)

	dash_direction = input_direction if input_direction != Vector2.ZERO else facing_direction
	is_dashing = true
	dash_timer = dash_duration


func apply_slow(multiplier: float, duration: float) -> void:
	if duration <= 0.0:
		speed_multiplier = 1.0
		_slow_timer = 0.0
		return
	_slow_timer = duration
	speed_multiplier = multiplier


func apply_dash_lockout(duration: float) -> void:
	_dash_lock_timer = max(duration, 0.0)


func try_heal() -> void:
	if not GameManager.has_flag("kellan_healing_upgrade_done"):
		return
	if not lantern.is_active:
		return
	if health_component.current_health >= health_component.max_health:
		return
	if not lantern.consume_energy(20.0):
		return

	health_component.heal(20)


func take_damage(amount: int, ignore_dash_invulnerability: bool = false) -> void:
	if is_dashing and not ignore_dash_invulnerability:
		return
	health_component.take_damage(amount)


func _on_player_died() -> void:
	GameManager.die()
