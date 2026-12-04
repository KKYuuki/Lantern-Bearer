extends AnimatedSprite2D

var facing := "down"
var busy := false

func _ready() -> void:
	animation_finished.connect(_on_animation_finished)
	play("idle_down")

func _physics_process(_delta: float) -> void:
	if busy:
		return
	if InputMap.has_action("attack") and Input.is_action_just_pressed("attack"):
		play_attack()
		return
	var body := get_parent() as CharacterBody2D
	var v: Vector2 = body.velocity if body else Vector2.ZERO
	if v.length() > 5.0:
		if absf(v.x) > absf(v.y):
			facing = "side"
			flip_h = v.x < 0.0
		else:
			facing = "down" if v.y > 0.0 else "up"
		play("walk_" + facing)
	else:
		play("idle_" + facing)

func play_attack() -> void:
	busy = true
	play("attack_" + facing)

func play_death() -> void:
	busy = true
	flip_h = false
	play("death")

func _on_animation_finished() -> void:
	if animation.begins_with("attack"):
		busy = false
