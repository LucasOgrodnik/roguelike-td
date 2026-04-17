class_name ArcherHero
extends BaseTower

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	super._ready()
	anim.animation_finished.connect(_on_attack_finished)

func _on_attack_finished() -> void:
	if anim.animation == &"attack":
		anim.play(&"idle")

func _shoot() -> void:
	if not target:
		return
	can_shoot = false
	anim.flip_h = target.global_position.x < global_position.x
	anim.play(&"attack")
	_fire_at(target)
	if extra_shots > 0:
		var others = enemies_in_range.filter(func(e): return e != target)
		for i in range(mini(extra_shots, others.size())):
			_fire_at(others[i])
	await get_tree().create_timer(1.0 / fire_rate).timeout
	can_shoot = true
