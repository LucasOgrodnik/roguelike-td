class_name BaseEnemy
extends CharacterBody2D

@export var max_hp: int = 10
@export var speed: float = 50.0
@export var gold_reward: int = 5

var hp: int
var path_points: PackedVector2Array
var path_index: int = 0

func _ready() -> void:
	hp = max_hp
	add_to_group("enemies")
	collision_layer = 2
	collision_mask = 0

func setup(points: PackedVector2Array) -> void:
	path_points = points
	path_index = 0
	position = path_points[0]

func _physics_process(delta: float) -> void:
	if path_index >= path_points.size():
		_reach_end()
		return
	var target = path_points[path_index]
	var direction = (target - position).normalized()
	var distance = position.distance_to(target)
	if distance < 2.0:
		path_index += 1
	else:
		velocity = direction * speed
		move_and_slide()

func take_damage(amount: int) -> void:
	hp -= amount
	queue_redraw()
	if hp <= 0:
		_die()

func _draw() -> void:
	if hp >= max_hp:
		return
	var bar_width = 12
	var bar_height = 2
	var offset = Vector2(-bar_width / 2.0, -10)
	var ratio = float(hp) / float(max_hp)
	draw_rect(Rect2(offset, Vector2(bar_width, bar_height)), Color(0.2, 0.2, 0.2))
	var fill_color = Color(0, 1, 0) if ratio > 0.3 else Color(1, 0, 0)
	draw_rect(Rect2(offset, Vector2(bar_width * ratio, bar_height)), fill_color)

func _die() -> void:
	GameManager.add_gold(gold_reward)
	EventBus.enemy_died.emit(self)
	queue_free()

func _reach_end() -> void:
	GameManager.damage_base(1)
	EventBus.enemy_reached_end.emit(self)
	path_index = 0
	position = path_points[0]
