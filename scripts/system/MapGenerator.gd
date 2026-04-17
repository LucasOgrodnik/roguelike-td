extends Node

@export var tilemap: TileMap
@export var portal_scene: PackedScene
@export var portal_container: Node
@export var base_container: Node

const GRASS_TILE := Vector2i(0, 0)
const PATH_TILE  := Vector2i(0, 4)

const MAP_FOLDERS := {
	1: ["res://data/maps/easy/map_1.json"],
	2: [
		"res://data/maps/medium/map_1.json",
		"res://data/maps/medium/map_2.json",
		"res://data/maps/medium/map_3.json",
	],
	3: [
		"res://data/maps/hard/map_1.json",
		"res://data/maps/hard/map_2.json",
		"res://data/maps/hard/map_3.json",
		"res://data/maps/hard/map_4.json",
		"res://data/maps/hard/map_5.json",
	],
}

var rng := RandomNumberGenerator.new()
var grid_size: Vector2i = Vector2i(16, 10)
var path_cells: Dictionary = {}
var paths: Array = []
var spawn_points: Array = []
var base_point: Vector2 = Vector2.ZERO
var current_map_data: Dictionary = {}

func generate(seed: int, difficulty: int, path2d_container: Node) -> void:
	rng.seed = seed
	path_cells.clear()
	paths.clear()
	spawn_points.clear()

	var map_list = MAP_FOLDERS.get(difficulty, MAP_FOLDERS[1])
	var chosen = map_list[rng.randi_range(0, map_list.size() - 1)]
	current_map_data = _load_json(chosen)
	if current_map_data.is_empty():
		push_error("Impossible de charger la map : " + chosen)
		return

	grid_size = Vector2i(
		current_map_data["grid_size"]["x"],
		current_map_data["grid_size"]["y"]
	)

	_fill_ground()
	_carve_paths()
	_extract_path2d_nodes(path2d_container)
	_spawn_portals()
	_spawn_base_indicator()

func _load_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Fichier JSON introuvable : " + path)
		return {}
	var file = FileAccess.open(path, FileAccess.READ)
	var text = file.get_as_text()
	file.close()
	var json = JSON.new()
	var err = json.parse(text)
	if err != OK:
		push_error("Erreur parsing JSON : " + path)
		return {}
	return json.get_data()

func _fill_ground() -> void:
	tilemap.clear()
	for x in range(grid_size.x):
		for y in range(grid_size.y):
			tilemap.set_cell(0, Vector2i(x, y), 0, GRASS_TILE)

func _carve_paths() -> void:
	for path_data in current_map_data["paths"]:
		var waypoints: Array[Vector2i] = []
		for pt in path_data:
			waypoints.append(Vector2i(pt["x"], pt["y"]))

		var world_path: PackedVector2Array = []
		for i in range(waypoints.size() - 1):
			var segment = _connect(waypoints[i], waypoints[i + 1])
			for j in range(segment.size()):
				var cell: Vector2i = segment[j]
				_set_path_cell(cell)
				if j > 0 or i == 0:
					world_path.append(tilemap.map_to_local(cell))

		paths.append(world_path)

	for sp in current_map_data["spawn_points"]:
		spawn_points.append(tilemap.map_to_local(Vector2i(sp["x"], sp["y"])))
	var bp = current_map_data["base_point"]
	base_point = tilemap.map_to_local(Vector2i(bp["x"], bp["y"]))
	
func _connect(a: Vector2i, b: Vector2i) -> Array:
	var result: Array = []
	var cur = a
	while cur.x != b.x:
		result.append(cur)
		cur.x += signi(b.x - cur.x)
	while cur.y != b.y:
		result.append(cur)
		cur.y += signi(b.y - cur.y)
	result.append(cur)
	return result

func _set_path_cell(cell: Vector2i) -> void:
	if cell.x >= 0 and cell.x < grid_size.x and cell.y >= 0 and cell.y < grid_size.y:
		tilemap.set_cell(0, cell, 0, PATH_TILE)
		path_cells[cell] = true

func _extract_path2d_nodes(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
	for i in range(paths.size()):
		var path2d = Path2D.new()
		var curve = Curve2D.new()
		for point in paths[i]:
			curve.add_point(point)
		path2d.curve = curve
		path2d.name = "EnemyPath%d" % i
		container.add_child(path2d)

const SPAWN_UNLOCK_WAVES := [1, 10, 20]

func _spawn_portals() -> void:
	if not portal_scene or not portal_container:
		push_warning("Portal scene ou container manquant !")
		return
	for child in portal_container.get_children():
		child.queue_free()
	for i in range(spawn_points.size()):
		var portal = portal_scene.instantiate()
		portal_container.add_child(portal)
		portal.position = spawn_points[i]
		var unlock = SPAWN_UNLOCK_WAVES[i] if i < SPAWN_UNLOCK_WAVES.size() else 1
		portal.setup(unlock)

func _spawn_base_indicator() -> void:
	var container = base_container if base_container else portal_container
	if not container:
		return
	var base_node = Node2D.new()
	base_node.position = base_point
	base_node.name = "BaseIndicator"
	container.add_child(base_node)

	var bg = ColorRect.new()
	bg.color = Color(0.2, 0.6, 1.0, 0.7)
	bg.size = Vector2(40, 20)
	bg.position = Vector2(-20, -24)
	base_node.add_child(bg)

	var label = Label.new()
	label.text = "BASE"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(-20, -26)
	label.size = Vector2(40, 20)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color.WHITE)
	base_node.add_child(label)

	var icon = Sprite2D.new()
	var img = Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.6, 1.0))
	for x in range(24):
		for y in range(24):
			var dx = x - 12
			var dy = y - 12
			if dx * dx + dy * dy > 144:
				img.set_pixel(x, y, Color.TRANSPARENT)
	icon.texture = ImageTexture.create_from_image(img)
	base_node.add_child(icon)

func is_cell_buildable(cell: Vector2i) -> bool:
	return not (cell in path_cells)

func get_spawn_points() -> Array:
	return spawn_points

func get_base_point() -> Vector2:
	return base_point

func get_map_size() -> Vector2i:
	return grid_size
