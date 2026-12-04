extends Node

const MEMORY_SCENE_PATH := "res://scenes/Memory.tscn"
const PORTAL_SCENE_PATH := "res://scenes/interactables/FloorExit.tscn"
const TARGET_FLOOR_PATH := "res://scenes/world/floors/Floor1.tscn"
const TARGET_SPAWN_MARKER := "PlayerSpawn"
const MEMORY_ID := "mira_memory"
const PROGRESSION_FLAG := "floor3_boss_defeated"
const HEART_FLAG := "floor3_boss_heart"
const HEART_HP := 20

@export var boss_root_path: NodePath
@export var boss_health_path: NodePath
@export var memory_parent_path: NodePath
@export var portal_parent_path: NodePath

@export var memory_offset: Vector2 = Vector2.ZERO
@export var portal_offset: Vector2 = Vector2.ZERO

var _rewards_spawned: bool = false
var _boss_spawn_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	var boss := _resolve_boss_root()
	if boss != null:
		_boss_spawn_position = boss.global_position

	var health := _resolve_health_component()
	if health == null:
		push_error("Floor3BossReward: could not resolve boss HealthComponent.")
		return

	health.died.connect(_on_boss_died, CONNECT_ONE_SHOT)


func _resolve_health_component() -> HealthComponent:
	if not boss_health_path.is_empty():
		var node := get_node_or_null(boss_health_path)
		if node is HealthComponent:
			return node
		push_error("Floor3BossReward: boss_health_path does not resolve to a HealthComponent: %s" % boss_health_path)
		return null

	if not boss_root_path.is_empty():
		var root := get_node_or_null(boss_root_path)
		if root != null:
			var found := root.find_child("HealthComponent", true, false)
			if found is HealthComponent:
				return found
		push_error("Floor3BossReward: no HealthComponent found under boss root: %s" % boss_root_path)
		return null

	push_error("Floor3BossReward: neither boss_health_path nor boss_root_path is configured.")
	return null


func _on_boss_died() -> void:
	if _rewards_spawned:
		return
	_rewards_spawned = true
	GameManager.set_flag(PROGRESSION_FLAG)

	var boss := _resolve_boss_root()
	if boss == null:
		push_error("Floor3BossReward: boss root not found; cannot determine reward position.")
		return

	var death_position := boss.global_position

	_spawn_memory(death_position)
	_spawn_portal(_boss_spawn_position)
	_grant_heart()


func _grant_heart() -> void:
	if GameManager.has_flag(HEART_FLAG):
		return

	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		push_error("Floor3BossReward: player not found; heart not granted.")
		return

	var health := player.get_node_or_null("HealthComponent") as HealthComponent
	if health == null:
		push_error("Floor3BossReward: player HealthComponent not found; heart not granted.")
		return

	health.increase_max_health(HEART_HP)
	GameManager.set_flag(HEART_FLAG)


func _resolve_boss_root() -> Node2D:
	if not boss_root_path.is_empty():
		var node := get_node_or_null(boss_root_path)
		if node is Node2D:
			return node
		push_error("Floor3BossReward: boss_root_path does not resolve to a Node2D: %s" % boss_root_path)
		return null

	if not boss_health_path.is_empty():
		var health := get_node_or_null(boss_health_path)
		if health != null:
			var parent := health.get_parent()
			if parent is Node2D:
				return parent

	push_error("Floor3BossReward: boss root could not be resolved.")
	return null


func _spawn_memory(death_position: Vector2) -> void:
	var parent := get_node_or_null(memory_parent_path) as Node2D
	if parent == null:
		push_error("Floor3BossReward: memory_parent_path does not resolve to a Node2D: %s" % memory_parent_path)
		return

	var packed := load(MEMORY_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("Floor3BossReward: failed to load memory scene: %s" % MEMORY_SCENE_PATH)
		return

	var memory := packed.instantiate()
	memory.set("memory_id", MEMORY_ID)
	parent.add_child(memory)
	memory.global_position = death_position + memory_offset


func _spawn_portal(spawn_position: Vector2) -> void:
	var parent := get_node_or_null(portal_parent_path) as Node2D
	if parent == null:
		push_error("Floor3BossReward: portal_parent_path does not resolve to a Node2D: %s" % portal_parent_path)
		return

	var packed := load(PORTAL_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("Floor3BossReward: failed to load portal scene: %s" % PORTAL_SCENE_PATH)
		return

	var portal := packed.instantiate()
	portal.set("target_floor_path", TARGET_FLOOR_PATH)
	portal.set("target_spawn_marker", TARGET_SPAWN_MARKER)
	portal.set("required_memory_id", MEMORY_ID)
	portal.set("locked_message", "The way is sealed.")
	parent.add_child(portal)
	portal.global_position = spawn_position + portal_offset
