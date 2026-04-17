## GemResource.gd
## A socketed gem that can be attached to towers and combined into higher tiers.
class_name GemResource
extends Resource

enum GemType {
	RUBY,       # damage
	SAPPHIRE,   # fire_rate
	EMERALD,    # range
	TOPAZ,      # crit_chance
	AMETHYST,   # slow_amount
	TOURMALINE, # bounce_count  — projectile ricoche sur un ennemi supplémentaire
	CITRINE,    # extra_shots   — tire plusieurs projectiles simultanément
	ONYX,       # burn_duration — projectile enflamme l'ennemi (dégâts/sec)
	ZIRCON,     # chain_count   — projectile électrique qui se propage
}

enum GemTier {
	CRACKED    = 1,  # base drop
	POLISHED   = 2,  # 2x Cracked combined
	FLAWLESS   = 3,  # 2x Polished combined (max)
}

static var COLORS := {
	GemType.RUBY:       Color(0.95, 0.25, 0.25),
	GemType.SAPPHIRE:   Color(0.20, 0.50, 1.00),
	GemType.EMERALD:    Color(0.15, 0.80, 0.35),
	GemType.TOPAZ:      Color(1.00, 0.70, 0.10),
	GemType.AMETHYST:   Color(0.70, 0.25, 1.00),
	GemType.TOURMALINE: Color(0.10, 0.85, 0.75),
	GemType.CITRINE:    Color(1.00, 0.50, 0.05),
	GemType.ONYX:       Color(1.00, 0.25, 0.00),
	GemType.ZIRCON:     Color(0.55, 0.85, 1.00),
}

static var ICONS := {
	GemType.RUBY:       "♦",
	GemType.SAPPHIRE:   "◈",
	GemType.EMERALD:    "◆",
	GemType.TOPAZ:      "★",
	GemType.AMETHYST:   "✦",
	GemType.TOURMALINE: "↺",
	GemType.CITRINE:    "⁕",
	GemType.ONYX:       "✺",
	GemType.ZIRCON:     "⚡",
}

@export var gem_type: GemType = GemType.RUBY
@export var tier: GemTier = GemTier.CRACKED

## Human-readable label shown in UI
var display_name: String:
	get: return "%s %s" % [GemTier.keys()[tier - 1].capitalize(), GemType.keys()[gem_type].capitalize()]

## Stat key applied to towers
var stat_key: String:
	get:
		match gem_type:
			GemType.RUBY:       return "damage"
			GemType.SAPPHIRE:   return "fire_rate"
			GemType.EMERALD:    return "range"
			GemType.TOPAZ:      return "crit_chance"
			GemType.AMETHYST:   return "slow_amount"
			GemType.TOURMALINE: return "bounce_count"
			GemType.CITRINE:    return "extra_shots"
			GemType.ONYX:       return "burn_duration"
			GemType.ZIRCON:     return "chain_count"
		return ""

## Bonus value scaled by tier
var stat_value: float:
	get: return _base_value() * tier

func _base_value() -> float:
	match gem_type:
		GemType.RUBY:       return 5.0    # +5 / +10 / +15 damage
		GemType.SAPPHIRE:   return 0.05   # +5% / +10% / +15% fire_rate
		GemType.EMERALD:    return 10.0   # +10 / +20 / +30 range
		GemType.TOPAZ:      return 0.04   # +4% / +8% / +12% crit_chance
		GemType.AMETHYST:   return 0.10   # +10% / +20% / +30% slow
		GemType.TOURMALINE: return 1.0    # +1 / +2 / +3 rebonds
		GemType.CITRINE:    return 1.0    # +1 / +2 / +3 projectiles supplémentaires
		GemType.ONYX:       return 2.0    # +2 / +4 / +6 secondes de brûlure
		GemType.ZIRCON:     return 1.0    # +1 / +2 / +3 chaînes électriques
	return 0.0

## Create a gem of a specific type and tier (factory helper)
static func create(type: GemType, t: GemTier = GemTier.CRACKED) -> GemResource:
	var g := GemResource.new()
	g.gem_type = type
	g.tier = t
	return g

## Returns true if this gem can be combined (tier < FLAWLESS)
func can_combine() -> bool:
	return tier < GemTier.FLAWLESS

## Returns a new gem one tier higher (caller must handle removing 2 source gems)
func combine_with(other: GemResource) -> GemResource:
	assert(other.gem_type == gem_type, "Cannot combine different gem types")
	assert(other.tier == tier,         "Cannot combine different gem tiers")
	assert(can_combine(),              "Gem is already at max tier")
	return GemResource.create(gem_type, tier + 1 as GemTier)
