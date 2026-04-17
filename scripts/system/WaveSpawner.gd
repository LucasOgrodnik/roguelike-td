extends Node

@export var enemies_container: Node2D

var path_container: Node
var base_point: Vector2 = Vector2.ZERO
var spawn_interval: float = 1.0
var enemies_alive: int = 0
var enemies_spawned: int = 0
var wave_composition: Array = []

const SPAWN_UNLOCK_WAVES := [1, 10, 20]

var enemy_scenes = {
	"basic": preload("res://scenes/entities/enemies/BasicEnemy.tscn"),
	"runner": preload("res://scenes/entities/enemies/RunnerEnemy.tscn"),
	"tank": preload("res://scenes/entities/enemies/TankEnemy.tscn"),
	"boss": preload("res://scenes/entities/enemies/BossEnemy.tscn"),
}

func start_wave(wave_number: int) -> void:
	_check_spawn_unlocks(wave_number)
	wave_composition = _build_wave(wave_number)
	enemies_alive = wave_composition.size()
	enemies_spawned = 0
	spawn_interval = max(0.3, 1.0 - wave_number * 0.05)
	_spawn_loop()

func _check_spawn_unlocks(wave: int) -> void:
	var portals = get_tree().get_nodes_in_group("portals")
	for i in range(portals.size()):
		var unlock = SPAWN_UNLOCK_WAVES[i] if i < SPAWN_UNLOCK_WAVES.size() else 1
		if wave >= unlock and portals[i]._locked:
			portals[i].set_locked(false)

func _get_active_paths(wave: int) -> Array:
	var paths = path_container.get_children()
	var active: Array = []
	for i in range(paths.size()):
		var unlock = SPAWN_UNLOCK_WAVES[i] if i < SPAWN_UNLOCK_WAVES.size() else 1
		if wave >= unlock:
			active.append(paths[i])
	return active

func _build_wave(wave: int) -> Array:
	var composition = []
	for i in range(3 + wave * 2):
		composition.append("basic")
	if wave >= 3:
		for i in range(wave - 2):
			composition.append("runner")
	if wave >= 5:
		for i in range((wave - 4) / 2 + 1):
			composition.append("tank")
	if wave % 5 == 0:
		composition.append("boss")
	composition.shuffle()
	return composition

func _spawn_loop() -> void:
	while enemies_spawned < wave_composition.size():
		if not is_inside_tree():
			return
		_spawn_enemy(wave_composition[enemies_spawned])
		enemies_spawned += 1
		await get_tree().create_timer(spawn_interval).timeout

func _spawn_enemy(type: String) -> void:
	var active_paths = _get_active_paths(GameManager.current_wave)
	if active_paths.is_empty():
		return
	var path2d = active_paths[randi() % active_paths.size()]
	var points = path2d.curve.get_baked_points()
	if points.is_empty():
		return
	var scene = enemy_scenes.get(type, enemy_scenes["basic"])
	var enemy = scene.instantiate()
	enemies_container.add_child(enemy)
	enemy.setup(points)
	enemy.tree_exited.connect(_on_enemy_removed)

func _on_enemy_removed() -> void:
	enemies_alive -= 1
	if enemies_alive <= 0 and enemies_spawned >= wave_composition.size():
		EventBus.wave_completed.emit(GameManager.current_wave)
