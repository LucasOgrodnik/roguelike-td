class_name BaseTower
extends Node2D

@export var damage: int = 5
@export var range: float = 60.0
@export var fire_rate: float = 1.0
@export var cost: int = 50
@export var can_place_on_path: bool = false

# Stats issus des gemmes spéciales
var crit_chance: float = 0.0     # Topaz   — chance de coup critique (×2 dégâts)
var slow_amount: float = 0.0     # Amethyst — ralentissement appliqué par le projectile
var bounce_count: int = 0        # Tourmaline — rebonds sur d'autres ennemis
var extra_shots: int = 0         # Citrine   — projectiles supplémentaires
var burn_duration: float = 0.0   # Onyx      — durée de brûlure (sec)
var chain_count: int = 0         # Zircon    — chaînes électriques

var target: Node = null
var can_shoot: bool = true
var enemies_in_range: Array[Node] = []
var projectile_scene = preload("res://scenes/entities/projectiles/Projectile.tscn")
var projectiles_container: Node = null
var _base_stats: Dictionary = {}

@onready var detection_area: Area2D = $DetectionArea
@onready var collision_shape: CollisionShape2D = $DetectionArea/CollisionShape2D

func _ready() -> void:
	add_to_group("towers")
	projectiles_container = get_tree().get_first_node_in_group("projectiles_container")
	detection_area.collision_mask = 2
	detection_area.body_entered.connect(_on_enemy_entered)
	detection_area.body_exited.connect(_on_enemy_exited)
	var shape = CircleShape2D.new()
	shape.radius = range
	collision_shape.shape = shape
	GemManager.register_tower(get_instance_id())
	_save_base_stats()
	EventBus.gem_socketed.connect(_on_gems_changed)
	EventBus.gem_unsocketed.connect(_on_gems_changed)

func _save_base_stats() -> void:
	for key in ["damage", "range", "fire_rate", "crit_chance", "slow_amount",
				"bounce_count", "extra_shots", "burn_duration", "chain_count"]:
		if get(key) != null:
			_base_stats[key] = get(key)

func reset_stats() -> void:
	for key in _base_stats:
		set(key, _base_stats[key])

func update_range_shape() -> void:
	if collision_shape and collision_shape.shape is CircleShape2D:
		collision_shape.shape.radius = range

func _exit_tree() -> void:
	GemManager.unregister_tower(get_instance_id())

func _on_gems_changed(_a = null, _b = null, _c = null) -> void:
	queue_redraw()

func _draw() -> void:
	var tower_id = get_instance_id()
	var sockets = GemManager.tower_sockets.get(tower_id, [null, null, null])
	var gems_present: Array = []
	for gem in sockets:
		if gem != null:
			gems_present.append(gem)
	if gems_present.is_empty():
		return
	var total = gems_present.size()
	var start_x = -(total - 1) * 5.0
	for i in range(total):
		var color = GemResource.COLORS.get(gems_present[i].gem_type, Color.WHITE)
		draw_circle(Vector2(start_x + i * 10.0, 14.0), 3.5, Color(0, 0, 0, 0.6))
		draw_circle(Vector2(start_x + i * 10.0, 14.0), 2.5, color)

func _process(_delta: float) -> void:
	_update_target()
	if target and can_shoot:
		_shoot()

func _update_target() -> void:
	enemies_in_range = enemies_in_range.filter(func(e): return is_instance_valid(e))
	if enemies_in_range.is_empty():
		target = null
		return
	target = enemies_in_range[0]

func _on_enemy_entered(body: Node) -> void:
	if body.is_in_group("enemies"):
		enemies_in_range.append(body)

func _on_enemy_exited(body: Node) -> void:
	enemies_in_range.erase(body)
	if target == body:
		target = null

func _shoot() -> void:
	if not target:
		return
	can_shoot = false
	_fire_at(target)
	# Multishot : projectiles supplémentaires sur d'autres cibles
	if extra_shots > 0:
		var others = enemies_in_range.filter(func(e): return e != target)
		for i in range(mini(extra_shots, others.size())):
			_fire_at(others[i])
	await get_tree().create_timer(1.0 / fire_rate).timeout
	can_shoot = true

func _fire_at(enemy: Node) -> void:
	var actual_damage = damage
	if crit_chance > 0.0 and randf() < crit_chance:
		actual_damage = damage * 2
	var p = projectile_scene.instantiate()
	if projectiles_container:
		projectiles_container.add_child(p)
	else:
		get_tree().root.add_child(p)
	p.global_position = global_position
	p.setup(enemy, actual_damage, bounce_count, chain_count, burn_duration, slow_amount)
