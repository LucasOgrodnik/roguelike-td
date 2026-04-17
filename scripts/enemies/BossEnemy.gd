class_name BossEnemy
extends BaseEnemy

@export var spawn_scene: PackedScene
var has_spawned: bool = false

func _ready() -> void:
	super._ready()
	max_hp = int(max_hp * 8.0)
	hp = max_hp
	speed *= 0.6
	gold_reward = 50

func take_damage(amount: int) -> void:
	super.take_damage(amount)
	if hp <= max_hp / 2 and not has_spawned:
		has_spawned = true
		_spawn_minions()

func _spawn_minions() -> void:
	if not spawn_scene:
		return
	for i in range(3):
		var minion = spawn_scene.instantiate()
		get_parent().add_child(minion)
		minion.setup(path_points)
		minion.path_index = path_index
