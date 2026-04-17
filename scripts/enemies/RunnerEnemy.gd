class_name RunnerEnemy
extends BaseEnemy

func _ready() -> void:
	super._ready()
	speed *= 2.5
	max_hp = int(max_hp * 0.5)
	hp = max_hp
	gold_reward = 8
