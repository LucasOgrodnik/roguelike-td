class_name MageHero
extends BaseTower
# Héros Mage — courte portée, dégâts magiques élevés avec explosion au point d'impact.
# Les stats sont définies dans MageHero.tscn (exports overrides).

const SPLASH_RADIUS := 40.0

@onready var sprite: Sprite2D = $Sprite2D

func _shoot() -> void:
	if not target:
		return
	sprite.flip_h = target.global_position.x < global_position.x
	super._shoot()

func _fire_at(enemy: Node) -> void:
	var actual_damage := damage
	if crit_chance > 0.0 and randf() < crit_chance:
		actual_damage = damage * 2
	var p = projectile_scene.instantiate()
	if projectiles_container:
		projectiles_container.add_child(p)
	else:
		get_tree().root.add_child(p)
	p.global_position = global_position
	p.modulate = Color(0.75, 0.45, 1.0)   # teinte violette
	p.speed = 130.0                         # légèrement plus lent que la normale
	p.setup(enemy, actual_damage, bounce_count, chain_count, burn_duration, slow_amount, [], SPLASH_RADIUS)
