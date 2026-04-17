extends Area2D

const BURN_DPS_RATIO := 0.3      # 30 % des dégâts du projectile par seconde
const BURN_TICK_INTERVAL := 0.5  # tick toutes les 0.5 s
const BOUNCE_RADIUS := 120.0     # portée max du rebond
const CHAIN_RADIUS := 80.0       # rayon de recherche des cibles électriques
const CHAIN_DAMAGE_RATIO := 0.6  # 60 % des dégâts par chaîne

var damage: int = 5
var speed: float = 150.0
var target: Node = null

# Effets spéciaux (alimentés par les gemmes de la tour)
var bounce_count: int = 0
var chain_count: int = 0
var burn_duration: float = 0.0
var slow_amount: float = 0.0
var splash_radius: float = 0.0   # Mage — dégâts AoE au point d'impact

# Ennemis déjà touchés dans cette chaîne / série de rebonds
var _hit_ids: Array = []

func setup(t: Node, dmg: int,
		bounces: int = 0, chains: int = 0,
		burn: float = 0.0, slow: float = 0.0,
		already_hit: Array = [], splash: float = 0.0) -> void:
	target = t
	damage = dmg
	bounce_count = bounces
	chain_count = chains
	burn_duration = burn
	slow_amount = slow
	splash_radius = splash
	_hit_ids = already_hit.duplicate()

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	var direction = (target.global_position - global_position).normalized()
	global_position += direction * speed * delta
	if global_position.distance_to(target.global_position) < 4.0:
		_on_hit()

func _on_hit() -> void:
	if not is_instance_valid(target):
		queue_free()
		return

	_hit_ids.append(target.get_instance_id())
	target.take_damage(damage)

	if slow_amount > 0.0:
		_apply_slow(target)
	if burn_duration > 0.0:
		_apply_burn(target)
	if splash_radius > 0.0:
		_apply_splash()
	if chain_count > 0:
		_apply_chain()
	if bounce_count > 0:
		_bounce()
		return  # le rebond recrée un projectile, on ne free pas ici

	queue_free()

# ─── Splash magique ──────────────────────────────────────────────────────────
func _apply_splash() -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == target or enemy.get_instance_id() in _hit_ids:
			continue
		if global_position.distance_to(enemy.global_position) <= splash_radius:
			enemy.take_damage(damage)

# ─── Slow ────────────────────────────────────────────────────────────────────
func _apply_slow(enemy: Node) -> void:
	if enemy.get_meta("slowed", false):
		return
	var factor = 1.0 - slow_amount
	factor = clampf(factor, 0.1, 0.9)
	enemy.set_meta("slowed", true)
	enemy.speed *= factor
	get_tree().create_timer(1.5).timeout.connect(func():
		if is_instance_valid(enemy):
			enemy.speed /= factor
			enemy.set_meta("slowed", false)
	)

# ─── Brûlure ─────────────────────────────────────────────────────────────────
func _apply_burn(enemy: Node) -> void:
	if enemy.get_meta("burning", false):
		return
	enemy.set_meta("burning", true)
	var burn_dmg = maxi(1, int(damage * BURN_DPS_RATIO))
	_burn_tick(enemy, burn_dmg, burn_duration)

func _burn_tick(enemy: Node, burn_dmg: int, remaining: float) -> void:
	if remaining <= 0.0 or not is_instance_valid(enemy):
		if is_instance_valid(enemy):
			enemy.set_meta("burning", false)
		return
	get_tree().create_timer(BURN_TICK_INTERVAL).timeout.connect(func():
		if not is_instance_valid(enemy):
			return
		enemy.take_damage(burn_dmg)
		_draw_burn_effect(enemy)
		_burn_tick(enemy, burn_dmg, remaining - BURN_TICK_INTERVAL)
	)

func _draw_burn_effect(enemy: Node) -> void:
	# Petit flash rouge-orange via modulate temporaire
	if not is_instance_valid(enemy):
		return
	var orig = enemy.modulate
	enemy.modulate = Color(1.0, 0.4, 0.0, 1.0)
	get_tree().create_timer(0.15).timeout.connect(func():
		if is_instance_valid(enemy):
			enemy.modulate = orig
	)

# ─── Chaîne électrique ────────────────────────────────────────────────────────
func _apply_chain() -> void:
	var chain_dmg = maxi(1, int(damage * CHAIN_DAMAGE_RATIO))
	var targets_found := 0
	var candidates: Array = []

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.get_instance_id() in _hit_ids:
			continue
		candidates.append([global_position.distance_to(enemy.global_position), enemy])

	candidates.sort_custom(func(a, b): return a[0] < b[0])

	for pair in candidates:
		if targets_found >= chain_count:
			break
		var enemy = pair[1]
		if pair[0] > CHAIN_RADIUS:
			break
		_spawn_chain_bolt(enemy, chain_dmg)
		targets_found += 1

func _spawn_chain_bolt(enemy: Node, dmg: int) -> void:
	var bolt = preload("res://scenes/entities/projectiles/Projectile.tscn").instantiate()
	get_parent().add_child(bolt)
	bolt.global_position = global_position
	# Teinte électrique bleue
	bolt.modulate = Color(0.5, 0.9, 1.0)
	bolt.speed = 220.0
	var new_hit = _hit_ids.duplicate()
	new_hit.append(target.get_instance_id() if is_instance_valid(target) else 0)
	bolt.setup(enemy, dmg, 0, 0, 0.0, 0.0, new_hit)

# ─── Rebond ───────────────────────────────────────────────────────────────────
func _bounce() -> void:
	var best: Node = null
	var best_dist := BOUNCE_RADIUS

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.get_instance_id() in _hit_ids:
			continue
		var d = global_position.distance_to(enemy.global_position)
		if d < best_dist:
			best_dist = d
			best = enemy

	if best == null:
		queue_free()
		return

	# Reuse this projectile as the bounced one
	_hit_ids.append(target.get_instance_id() if is_instance_valid(target) else 0)
	target = best
	bounce_count -= 1
	# Teinte turquoise pour le rebond
	modulate = Color(0.2, 1.0, 0.8)
