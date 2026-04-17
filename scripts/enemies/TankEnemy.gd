class_name TankEnemy
extends BaseEnemy

func _ready() -> void:
	super._ready()
	max_hp = int(max_hp * 4.0)
	hp = max_hp
	speed *= 0.5
	gold_reward = 20
