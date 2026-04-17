class_name WarriorHero
extends BaseTower
# Héros Guerrier — très courte portée, frappe tous les ennemis autour de lui.
# Les stats sont définies dans WarriorHero.tscn (exports overrides).

@export var aoe_radius: float = 35.0

@onready var sprite: Sprite2D = $Sprite2D

func _shoot() -> void:
	if not target:
		return
	can_shoot = false
	sprite.flip_h = target.global_position.x < global_position.x
	# Flash visuel lors de l'attaque
	modulate = Color(1.6, 0.7, 0.5)
	get_tree().create_timer(0.12).timeout.connect(func():
		if is_instance_valid(self): modulate = Color(1.0, 1.0, 1.0)
	)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if global_position.distance_to(enemy.global_position) <= aoe_radius:
			enemy.take_damage(damage)
	await get_tree().create_timer(1.0 / fire_rate).timeout
	can_shoot = true
