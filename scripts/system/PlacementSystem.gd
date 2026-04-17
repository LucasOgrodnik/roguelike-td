extends Node2D
@export var tilemap: TileMap
@export var towers_container: Node2D
var selected_tower_scene: PackedScene = null
var preview: Node2D = null
var range_circle: Node2D = null
var can_place: bool = false
var occupied_cells: Dictionary = {}
var _selected_can_place_on_path: bool = false

func select_tower(scene: PackedScene) -> void:
	selected_tower_scene = scene
	if preview:
		preview.queue_free()
	if range_circle:
		range_circle.queue_free()
	preview = scene.instantiate()
	_selected_can_place_on_path = scene.resource_path.contains("Trap")
	preview.modulate.a = 0.5
	preview.set_process(false)
	preview.set_physics_process(false)
	preview.set_process_unhandled_input(false)
	preview.set_script(null)
	add_child(preview)
	range_circle = Node2D.new()
	add_child(range_circle)
	range_circle.draw.connect(_draw_range.bind(range_circle))

func deselect() -> void:
	selected_tower_scene = null
	if preview:
		preview.queue_free()
		preview = null
	if range_circle:
		range_circle.queue_free()
		range_circle = null

func _process(_delta: float) -> void:
	if not preview:
		return
	var mouse_pos = get_global_mouse_position()
	var cell = tilemap.local_to_map(mouse_pos)
	var snapped = tilemap.map_to_local(cell)
	preview.position = snapped
	if range_circle:
		range_circle.position = snapped
		range_circle.queue_redraw()
	can_place = _is_cell_valid(cell)
	preview.modulate = Color(0, 1, 0, 0.5) if can_place else Color(1, 0, 0, 0.5)

func _is_cell_valid(cell: Vector2i) -> bool:
	if cell in occupied_cells:
		return false
	var map_gen = get_tree().get_first_node_in_group("map_generator")
	if map_gen:
		var on_path = not map_gen.is_cell_buildable(cell)
		if _selected_can_place_on_path:
			if not on_path:
				return false
		elif on_path:
			return false
	if GameManager.gold < _get_selected_cost():
		return false
	return true

func _get_selected_cost() -> int:
	if not selected_tower_scene:
		return 0
	var tmp = selected_tower_scene.instantiate()
	var cost = tmp.cost if tmp.get("cost") != null else 50
	tmp.free()
	return cost

func _draw_range(circle: Node2D) -> void:
	if not selected_tower_scene:
		return
	var tmp = selected_tower_scene.instantiate()
	var r = tmp.range if tmp.get("range") != null else 60.0
	tmp.free()
	circle.draw_circle(Vector2.ZERO, r, Color(1, 1, 1, 0.08))
	circle.draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(1, 1, 1, 0.4), 1.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if selected_tower_scene:
			if can_place:
				_place_tower()
		else:
			_try_select_tower(event.global_position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if selected_tower_scene:
			deselect()
		else:
			EventBus.tower_selected.emit(null)

func _try_select_tower(screen_pos: Vector2) -> void:
	var camera = get_viewport().get_camera_2d()
	if not camera:
		return
	var viewport_size = get_viewport().get_visible_rect().size
	var offset = screen_pos - viewport_size / 2.0
	var world_pos = camera.global_position + offset / camera.zoom
	var best_tower: Node = null
	var best_dist := 30.0
	for tower in get_tree().get_nodes_in_group("towers"):
		var d = tower.global_position.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best_tower = tower
	EventBus.tower_selected.emit(best_tower)

func _place_tower() -> void:
	var mouse_pos = get_global_mouse_position()
	var cell = tilemap.local_to_map(mouse_pos)
	if not _is_cell_valid(cell):
		return
	var cost = _get_selected_cost()
	if not GameManager.spend_gold(cost):
		return
	var tower = selected_tower_scene.instantiate()
	tower.position = tilemap.map_to_local(cell)
	towers_container.add_child(tower)
	occupied_cells[cell] = true
	EventBus.tower_placed.emit(tower, cell)
