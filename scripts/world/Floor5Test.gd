extends Node2D

const ENDING_FLOOR := "res://scenes/world/floors/Floor1.tscn"
const ENDING_SPAWN := "VillageSpawn"
const TEST_MEMORIES: Array[String] = [
	"elder_memory",
	"kellan_memory",
	"mira_memory",
	"sella_quill_memory",
]

var _ending_triggered: bool = false
var _had_flag_at_start: bool = false


func _ready() -> void:
	# Test scene has no memory pickups; grant the four required memories
	# so WispDefeat's _memories_ready() gate passes and the full
	# defeat -> death -> portal -> village sequence can be tested.
	for memory_id in TEST_MEMORIES:
		GameManager.collect_memory(memory_id)

	var marker := $ForestSpawnArea/PlayerSpawn as Marker2D
	if marker != null:
		$Player.global_position = marker.global_position

	var death_screen := $UILayer/DeathScreen
	GameManager.player_died.connect(death_screen.show_death_screen)

	_had_flag_at_start = GameManager.has_flag("first_lantern_restored")


func _process(_delta: float) -> void:
	# Test shortcut: once Wisp's death sequence sets the ending flag,
	# skip the portal walk and drop the player straight into the village.
	if _ending_triggered or _had_flag_at_start:
		return
	if not GameManager.has_flag("first_lantern_restored"):
		return
	_ending_triggered = true
	await get_tree().create_timer(1.5).timeout
	_go_to_village()


func _go_to_village() -> void:
	var world := get_node_or_null("World")
	if world == null or not world.has_method("change_floor"):
		return
	world.change_floor(ENDING_FLOOR, ENDING_SPAWN)

	# WorldManager only frees its tracked floor; this test scene isn't
	# tracked, so move it (and everything in it) out of the way instead.
	# Player/HUD/UI are reparented to World first so they survive.
	for child_name in ["Player", "Hud", "UILayer"]:
		var child := get_node_or_null(child_name)
		if child != null:
			world.add_child(child)
	position = Vector2(-10000, -10000)
