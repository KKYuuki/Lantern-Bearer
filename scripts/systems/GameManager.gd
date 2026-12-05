
extends Node

signal memory_collected(memory_id: String)
signal player_died
signal player_respawned
signal flag_set(flag_name: String)

var collected_memories: Array[String] = []
var player_dead: bool = false

var progression_flags: Dictionary = {}

var current_world: String = "forest"


func collect_memory(memory_id: String) -> void:
	if collected_memories.has(memory_id):
		return

	collected_memories.append(memory_id)
	memory_collected.emit(memory_id)


func die() -> void:
	if player_dead:
		return

	player_dead = true
	player_died.emit()


func respawn() -> void:
	player_dead = false
	player_respawned.emit()


func has_memory(memory_id: String) -> bool:
	return collected_memories.has(memory_id)


func set_flag(flag_name: String) -> void:
	progression_flags[flag_name] = true
	flag_set.emit(flag_name)


func has_flag(flag_name: String) -> bool:
	return progression_flags.get(flag_name, false)
