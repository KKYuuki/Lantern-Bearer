extends Node

const MEMORY_SCENE_PATH := "res://scenes/Memory.tscn"
const MEMORY_ID := "sella_quill_memory"
const PROGRESSION_FLAG := "floor4_boss_defeated"
const HEART_REWARD_HP := 20

@export var boss_root_path: NodePath
@export var boss_health_path: NodePath
@export var memory_parent_path: NodePath

@export var memory_offset: Vector2 = Vector2.ZERO

var _rewards_spawned: bool = false


func _ready() -> void:
	# On revisits the boss may already be freed; hide the portal regardless.
	_update_return_portal()

	var health := _resolve_health_component()
	if health == null:
		push_error("Floor4BossReward: could not resolve boss HealthComponent.")
		return

	health.died.connect(_on_boss_died, CONNECT_ONE_SHOT)


func _update_return_portal() -> void:
	if not GameManager.has_flag(PROGRESSION_FLAG):
		return
	var portal := get_node_or_null("../ReturnPortal") as CanvasItem
	if portal != null:
		portal.hide()


func _resolve_health_component() -> HealthComponent:
	if not boss_health_path.is_empty():
		var node := get_node_or_null(boss_health_path)
		if node is HealthComponent:
			return node
		push_error("Floor4BossReward: boss_health_path does not resolve to a HealthComponent: %s" % boss_health_path)
		return null

	if not boss_root_path.is_empty():
		var root := get_node_or_null(boss_root_path)
		if root != null:
			var found := root.find_child("HealthComponent", true, false)
			if found is HealthComponent:
				return found
		push_error("Floor4BossReward: no HealthComponent found under boss root: %s" % boss_root_path)
		return null

	push_error("Floor4BossReward: neither boss_health_path nor boss_root_path is configured.")
	return null


func _on_boss_died() -> void:
	if _rewards_spawned or GameManager.has_flag(PROGRESSION_FLAG):
		return
	_rewards_spawned = true
	GameManager.set_flag(PROGRESSION_FLAG)
	_update_return_portal()

	var boss := _resolve_boss_root()
	if boss == null:
		push_error("Floor4BossReward: boss root not found; cannot determine reward position.")
		return

	_grant_heart()
	_spawn_memory(boss.global_position)


func _grant_heart() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		push_error("Floor4BossReward: player not found; heart not granted.")
		return

	var health := player.get_node_or_null("HealthComponent") as HealthComponent
	if health == null:
		push_error("Floor4BossReward: player HealthComponent not found; heart not granted.")
		return

	health.increase_max_health(HEART_REWARD_HP)


func _resolve_boss_root() -> Node2D:
	if not boss_root_path.is_empty():
		var node := get_node_or_null(boss_root_path)
		if node is Node2D:
			return node
		push_error("Floor4BossReward: boss_root_path does not resolve to a Node2D: %s" % boss_root_path)
		return null

	if not boss_health_path.is_empty():
		var health := get_node_or_null(boss_health_path)
		if health != null:
			var parent := health.get_parent()
			if parent is Node2D:
				return parent

	push_error("Floor4BossReward: boss root could not be resolved.")
	return null


func _spawn_memory(spawn_position: Vector2) -> void:
	var parent := get_node_or_null(memory_parent_path) as Node2D
	if parent == null:
		push_error("Floor4BossReward: memory_parent_path does not resolve to a Node2D: %s" % memory_parent_path)
		return

	var packed := load(MEMORY_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("Floor4BossReward: failed to load memory scene: %s" % MEMORY_SCENE_PATH)
		return

	var memory := packed.instantiate()
	memory.set("memory_id", MEMORY_ID)
	parent.add_child(memory)
	memory.global_position = spawn_position + memory_offset
