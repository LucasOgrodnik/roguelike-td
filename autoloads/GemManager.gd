## GemManager.gd
## Autoload singleton — replaces RelicManager.
## Manages the player's gem inventory and per-tower sockets.
extends Node

const MAX_SOCKETS := 3   # gems per tower

## Unequipped gems in the player's bag  [GemResource, ...]
var inventory: Array[GemResource] = []

## Socket map:  tower_id (int or NodePath) -> Array[GemResource|null] (size MAX_SOCKETS)
var tower_sockets: Dictionary = {}

# ---------------------------------------------------------------------------
# Inventory helpers
# ---------------------------------------------------------------------------

func add_gem(gem: GemResource) -> void:
	inventory.append(gem)
	EventBus.gem_added.emit(gem)

func remove_gem_from_inventory(gem: GemResource) -> void:
	inventory.erase(gem)

## Returns all gems in inventory that match type and tier (for combine UI)
func find_matches(gem: GemResource) -> Array[GemResource]:
	var result: Array[GemResource] = []
	for g in inventory:
		if g != gem and g.gem_type == gem.gem_type and g.tier == gem.tier:
			result.append(g)
	return result

# ---------------------------------------------------------------------------
# Socket helpers
# ---------------------------------------------------------------------------

func register_tower(tower_id: int) -> void:
	if tower_id not in tower_sockets:
		tower_sockets[tower_id] = [null, null, null]

func unregister_tower(tower_id: int) -> void:
	if tower_id in tower_sockets:
		# Return socketed gems to inventory
		for gem in tower_sockets[tower_id]:
			if gem != null:
				inventory.append(gem)
		tower_sockets.erase(tower_id)

## Socket a gem into slot [0-2] of a tower.  Returns false if slot is occupied.
func socket_gem(tower_id: int, slot: int, gem: GemResource) -> bool:
	if tower_id not in tower_sockets:
		register_tower(tower_id)
	if tower_sockets[tower_id][slot] != null:
		return false
	tower_sockets[tower_id][slot] = gem
	remove_gem_from_inventory(gem)
	EventBus.gem_socketed.emit(tower_id, slot, gem)
	return true

## Remove gem from a tower slot back to inventory.
func unsocket_gem(tower_id: int, slot: int) -> void:
	if tower_id not in tower_sockets:
		return
	var gem: GemResource = tower_sockets[tower_id][slot]
	if gem == null:
		return
	tower_sockets[tower_id][slot] = null
	inventory.append(gem)
	EventBus.gem_unsocketed.emit(tower_id, slot, gem)

## Swap gem between two slots (tower or inventory).
## Pass tower_id = -1 to mean "inventory".
func move_gem(from_tower: int, from_slot: int, to_tower: int, to_slot: int) -> void:
	var gem_a: GemResource = _get_socketed(from_tower, from_slot)
	var gem_b: GemResource = _get_socketed(to_tower, to_slot)
	_set_socketed(from_tower, from_slot, gem_b)
	_set_socketed(to_tower, to_slot, gem_a)
	EventBus.gem_moved.emit()

func _get_socketed(tower_id: int, slot: int) -> GemResource:
	if tower_id == -1:
		return inventory[slot] if slot < inventory.size() else null
	return tower_sockets.get(tower_id, [null, null, null])[slot]

func _set_socketed(tower_id: int, slot: int, gem: GemResource) -> void:
	if tower_id == -1:
		if gem == null:
			inventory.remove_at(slot)
		else:
			inventory[slot] = gem
	else:
		if tower_id not in tower_sockets:
			register_tower(tower_id)
		tower_sockets[tower_id][slot] = gem

# ---------------------------------------------------------------------------
# Combine
# ---------------------------------------------------------------------------

## Combine two matching gems in inventory into a higher-tier gem.
## Returns the new gem or null if invalid.
func combine(gem_a: GemResource, gem_b: GemResource) -> GemResource:
	if gem_a.gem_type != gem_b.gem_type:
		push_warning("GemManager.combine: type mismatch")
		return null
	if gem_a.tier != gem_b.tier:
		push_warning("GemManager.combine: tier mismatch")
		return null
	if not gem_a.can_combine():
		push_warning("GemManager.combine: already max tier")
		return null
	remove_gem_from_inventory(gem_a)
	remove_gem_from_inventory(gem_b)
	var result := gem_a.combine_with(gem_b)
	add_gem(result)
	EventBus.gem_combined.emit(result)
	return result

# ---------------------------------------------------------------------------
# Apply to tower (call after socketing or on wave start)
# ---------------------------------------------------------------------------

## Apply all socketed gems to a tower node.
## Resets to base stats first so gems are never double-counted.
func apply_to_tower(tower: Node) -> void:
	var tower_id := tower.get_instance_id()
	if tower_id not in tower_sockets:
		return
	if tower.has_method("reset_stats"):
		tower.reset_stats()
	for gem in tower_sockets[tower_id]:
		if gem == null:
			continue
		var key = gem.stat_key
		if tower.get(key) != null:
			tower.set(key, tower.get(key) + gem.stat_value)
	if tower.has_method("update_range_shape"):
		tower.update_range_shape()

# ---------------------------------------------------------------------------
# Run lifecycle
# ---------------------------------------------------------------------------

func clear_all() -> void:
	inventory.clear()
	tower_sockets.clear()
	EventBus.gems_cleared.emit()
