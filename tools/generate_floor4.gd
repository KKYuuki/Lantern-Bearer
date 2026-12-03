@tool
extends EditorScript
# Generates Floor 4 (The Withered Grove): ground, solid walls, tree walls,
# player spawn, mob spots, memory spot and exit.
# Open Floor4.tscn, then run this with File > Run (Ctrl+Shift+X) in the Script editor.
# Safe to run again: it replaces what it made before.

# ---------- EDIT THESE 3 NUMBERS ----------
# From the TileSet tab: hover the top-left tile of the plain brown block.
# The readout at the top right looks like: 1, (18, 15), 0
const SOURCE_ID := 2   # first number
const BROWN_X := 11    # x inside the brackets
const BROWN_Y := 14    # y inside the brackets
# -------------------------------------------

const BROWN_W := 4     # the plain brown block is 4 tiles wide...
const BROWN_H := 3     # ...and 3 tiles tall

const MAP_W := 100     # tiles (1600 px)
const MAP_H := 80      # tiles (1280 px)
const TREE_SPACING := 56.0

const TREE_SCENES := [
	"res://scenes/world/floors/Tree_Large.tscn",
	"res://scenes/world/floors/Tree_Small.tscn",
]

# Solid areas in pixels (x, y, width, height). Everything else is walkable.
# Three lanes (A bottom, B middle, C top), joined at the right and left ends.
const WALLS := [
	Rect2(0, 0, 1600, 140),      # top edge
	Rect2(0, 1200, 1600, 80),    # bottom edge
	Rect2(0, 140, 80, 1060),     # left edge
	Rect2(1520, 140, 80, 1060),  # right edge
	Rect2(240, 340, 1360, 220),  # wall between lane C and lane B
	Rect2(0, 760, 1360, 240),    # wall between lane B and lane A
]

const PLAYER_SPAWN := Vector2(160, 1100)
const EXIT_POS := Vector2(1440, 240)
const MEMORY_POS := Vector2(160, 450)
const MOB_SPOTS := [
	Vector2(520, 1100), Vector2(900, 1100), Vector2(1250, 1100),
	Vector2(1250, 660), Vector2(900, 660), Vector2(560, 660), Vector2(300, 660),
	Vector2(400, 240), Vector2(800, 240), Vector2(1150, 240),
]


func _run() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root == null:
		push_error("Open Floor4.tscn first.")
		return
	var ground := root.find_child("GroundLayer", true, false) as TileMapLayer
	if ground == null:
		push_error("No GroundLayer found in this scene.")
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = 4

	_remove_old(root)
	_fill_ground(ground, rng)
	_make_walls(root)
	var tree_count := _make_trees(root, rng)
	_make_markers(root)

	print("Floor generated: %d trees, %d mob spots. Save the scene (Ctrl+S)." % [tree_count, MOB_SPOTS.size()])


func _remove_old(root: Node) -> void:
	for node_name in ["GeneratedWalls", "GeneratedTrees", "MobSpawns", "Exit", "MemorySpawn"]:
		var old := root.find_child(node_name, true, false)
		if old:
			old.get_parent().remove_child(old)
			old.queue_free()


func _fill_ground(ground: TileMapLayer, rng: RandomNumberGenerator) -> void:
	ground.clear()
	for tx in MAP_W:
		for ty in MAP_H:
			var atlas := Vector2i(BROWN_X + rng.randi() % BROWN_W, BROWN_Y + rng.randi() % BROWN_H)
			ground.set_cell(Vector2i(tx, ty), SOURCE_ID, atlas)


func _make_walls(root: Node) -> void:
	# Copy the collision layer/mask from the boundary walls so the player is blocked the same way.
	var ref := root.find_child("TopBoundary", true, false) as StaticBody2D
	var walls := Node2D.new()
	walls.name = "GeneratedWalls"
	root.add_child(walls)
	walls.owner = root
	for i in WALLS.size():
		var r: Rect2 = WALLS[i]
		var body := StaticBody2D.new()
		body.name = "Wall%02d" % (i + 1)
		if ref:
			body.collision_layer = ref.collision_layer
			body.collision_mask = ref.collision_mask
		body.position = r.get_center()
		walls.add_child(body)
		body.owner = root
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = r.size
		shape.shape = rect
		shape.name = "CollisionShape2D"
		body.add_child(shape)
		shape.owner = root


func _make_trees(root: Node, rng: RandomNumberGenerator) -> int:
	var decor := root.find_child("DecorationLayer", true, false) as Node2D
	if decor == null:
		decor = Node2D.new()
		decor.name = "DecorationLayer"
		root.add_child(decor)
		decor.owner = root
	decor.y_sort_enabled = true

	var trees := Node2D.new()
	trees.name = "GeneratedTrees"
	trees.y_sort_enabled = true
	decor.add_child(trees)
	trees.owner = root

	var scenes: Array[PackedScene] = []
	for path in TREE_SCENES:
		scenes.append(load(path) as PackedScene)

	var count := 0
	var py := 0.0
	while py < MAP_H * 16.0:
		var px := 0.0
		while px < MAP_W * 16.0:
			var p := Vector2(px + rng.randf_range(-12.0, 12.0), py + rng.randf_range(-12.0, 12.0))
			if _in_wall(p):
				var pick := 0 if rng.randf() < 0.7 else 1
				var tree := scenes[pick].instantiate() as Node2D
				tree.position = p
				trees.add_child(tree, true)
				tree.owner = root
				count += 1
			px += TREE_SPACING
		py += TREE_SPACING
	return count


func _in_wall(p: Vector2) -> bool:
	for r in WALLS:
		var rect: Rect2 = r
		if rect.has_point(p):
			return true
	return false


func _make_markers(root: Node) -> void:
	var mobs := Node2D.new()
	mobs.name = "MobSpawns"
	root.add_child(mobs)
	mobs.owner = root
	for i in MOB_SPOTS.size():
		var m := Marker2D.new()
		m.name = "MobSpawn%02d" % (i + 1)
		m.position = MOB_SPOTS[i]
		mobs.add_child(m)
		m.owner = root

	_add_marker(root, "Exit", EXIT_POS)
	_add_marker(root, "MemorySpawn", MEMORY_POS)

	var spawn := root.find_child("PlayerSpawn", true, false) as Node2D
	if spawn:
		spawn.global_position = PLAYER_SPAWN


func _add_marker(root: Node, marker_name: String, pos: Vector2) -> void:
	var m := Marker2D.new()
	m.name = marker_name
	m.position = pos
	root.add_child(m)
	m.owner = root
