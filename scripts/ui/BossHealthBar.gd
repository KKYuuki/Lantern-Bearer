extends CanvasLayer

@export var boss_name: String = "Floor 3 Boss"
@export var boss_path: NodePath = "../Floor3Boss"

@onready var name_label: Label = $BossBar/BossNameLabel
@onready var health_bar: ProgressBar = $BossBar/HealthBar
@onready var hp_label: Label = $BossBar/HpLabel

var _health: HealthComponent


func _ready() -> void:
	name_label.text = boss_name

	var trigger := get_node_or_null("../BossIntroTrigger")
	if trigger == null:
		push_warning("BossHealthBar: BossIntroTrigger sibling not found; bar will not auto-show.")
	else:
		trigger.intro_requested.connect(_on_intro_requested)

	var boss := get_node_or_null(boss_path)
	if boss == null:
		push_warning("BossHealthBar: boss sibling not found at path: %s" % boss_path)
		return

	_health = boss.get_node_or_null("HealthComponent") as HealthComponent
	if _health == null:
		push_warning("BossHealthBar: boss HealthComponent not found.")
		return

	_health.health_changed.connect(_on_health_changed)
	_health.died.connect(_on_boss_died, CONNECT_ONE_SHOT)
	_on_health_changed(_health.current_health, _health.max_health)


func _on_intro_requested() -> void:
	visible = true


func _on_health_changed(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health
	hp_label.text = "%d / %d" % [current_health, max_health]


func _on_boss_died() -> void:
	visible = false
