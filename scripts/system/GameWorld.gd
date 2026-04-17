extends Node2D

@onready var tilemap = $TileMap
@onready var path_container = $PathContainer
@onready var towers_container = $TowersContainer
@onready var enemies_container = $EnemiesContainer
@onready var projectiles_container = $ProjectilesContainer
@onready var wave_spawner = $WaveSpawner
@onready var placement_system = $PlacementSystem
@onready var reward_screen = $RewardScreen
@onready var game_over = $GameOver
@onready var map_generator = $MapGenerator
@onready var hud = $HUD
@onready var camera = $Camera

func _ready() -> void:
	EventBus.run_ended.connect(_on_run_ended)
	EventBus.wave_completed.connect(_on_wave_completed)
	reward_screen.visible = false
	await get_tree().process_frame
	map_generator.generate(GameManager.run_seed, GameManager.difficulty, path_container)
	_setup_camera()
	_setup_spawner()
	_setup_placement()
	_start_next_wave()

func _setup_camera() -> void:
	var map_size = map_generator.get_map_size()
	var map_world_size = tilemap.map_to_local(Vector2i(map_size.x, map_size.y))
	var viewport_size = get_viewport_rect().size
	var zoom_x = viewport_size.x / map_world_size.x
	var zoom_y = viewport_size.y / map_world_size.y
	var zoom = min(zoom_x, zoom_y) * 0.9
	camera.zoom = Vector2(zoom, zoom)
	camera.position = map_world_size / 2
	camera.offset = Vector2.ZERO

func _setup_spawner() -> void:
	wave_spawner.enemies_container = enemies_container
	wave_spawner.path_container = path_container
	wave_spawner.base_point = map_generator.get_base_point()

func _setup_placement() -> void:
	placement_system.tilemap = tilemap
	placement_system.towers_container = towers_container

func _start_next_wave() -> void:
	# Victoire si toutes les manches sont terminées
	if GameManager.current_wave >= GameManager.get_max_waves():
		EventBus.run_ended.emit(true)
		return

	var old_phase := (GameManager.current_wave - 1) / 20 if GameManager.current_wave > 0 else -1
	GameManager.current_wave += 1
	var new_phase := (GameManager.current_wave - 1) / 20

	GameManager.state = GameManager.State.WAVE_ACTIVE
	EventBus.wave_started.emit(GameManager.current_wave)

	# Transition de phase toutes les 20 manches
	if new_phase != old_phase:
		_apply_phase_theme(new_phase)
		EventBus.phase_changed.emit(new_phase)

	wave_spawner.start_wave(GameManager.current_wave)

func _apply_phase_theme(phase: int) -> void:
	var theme: Dictionary = GameManager.get_phase_theme(phase)
	var tween := create_tween()
	tween.tween_property(tilemap, "modulate", theme["map_color"], 1.5)
	tween.parallel().tween_property(enemies_container, "modulate", theme["enemy_color"], 1.5)
	hud.show_phase_announcement(phase)

func _on_wave_completed(_wave_number: int) -> void:
	if not is_inside_tree():
		return
	GameManager.state = GameManager.State.REWARD
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return
	reward_screen.show_rewards()
	await reward_screen.reward_chosen
	if not is_inside_tree():
		return
	_start_next_wave()

func _on_run_ended(_victory: bool) -> void:
	pass
