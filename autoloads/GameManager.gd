extends Node

enum State { MAIN_MENU, PLACING, WAVE_ACTIVE, REWARD, GAME_OVER }

# Nombre max de manches par difficulté
const MAX_WAVES := { 1: 40, 2: 60, 3: 80 }

# Noms des difficultés
const DIFFICULTY_NAMES := { 1: "Normal", 2: "Difficile", 3: "Enfer" }

# Thèmes visuels — un par tranche de 20 manches
# map_color  : modulate du TileMap
# enemy_color: modulate du conteneur d'ennemis
# accent     : couleur d'accent pour l'annonce
const PHASE_THEMES := [
	{
		"name":        "Les Humains",
		"map_color":   Color(1.00, 1.00, 1.00),
		"enemy_color": Color(1.00, 1.00, 1.00),
		"accent":      Color(0.78, 0.57, 0.16),
	},
	{
		"name":        "Les Squelettes",
		"map_color":   Color(0.82, 0.80, 0.73),
		"enemy_color": Color(0.92, 0.88, 0.78),
		"accent":      Color(0.80, 0.76, 0.64),
	},
	{
		"name":        "Les Orcs",
		"map_color":   Color(0.62, 0.76, 0.50),
		"enemy_color": Color(0.50, 0.82, 0.35),
		"accent":      Color(0.45, 0.72, 0.22),
	},
	{
		"name":        "Les Vampires",
		"map_color":   Color(0.52, 0.38, 0.62),
		"enemy_color": Color(0.72, 0.20, 0.35),
		"accent":      Color(0.70, 0.15, 0.22),
	},
]

var state: State = State.MAIN_MENU
var gold: int = 100
var base_health: int = 20
var current_wave: int = 0
var run_seed: int = 0
var difficulty: int = 1

# Ordre aléatoire des thèmes pour ce run (indices dans PHASE_THEMES)
var phase_order: Array = [0, 1, 2, 3]

func get_max_waves() -> int:
	return MAX_WAVES.get(difficulty, 40)

# Retourne le slot de phase (0-3) selon la vague actuelle
func get_current_phase() -> int:
	if current_wave <= 0:
		return 0
	return (current_wave - 1) / 20

# Retourne le dictionnaire de thème pour un slot donné (via l'ordre aléatoire)
func get_phase_theme(slot: int) -> Dictionary:
	var idx = phase_order[clamp(slot, 0, phase_order.size() - 1)]
	return PHASE_THEMES[idx]

func start_run() -> void:
	run_seed = randi()
	gold = 100
	base_health = 20
	current_wave = 0
	state = State.PLACING
	# Mélange l'ordre des thèmes pour ce run
	phase_order = [0, 1, 2, 3]
	phase_order.shuffle()
	GemManager.clear_all()
	get_tree().change_scene_to_file("res://scenes/game/GameWorld.tscn")

func add_gold(amount: int) -> void:
	gold += amount
	EventBus.gold_changed.emit(gold)

func spend_gold(amount: int) -> bool:
	if gold < amount:
		return false
	gold -= amount
	EventBus.gold_changed.emit(gold)
	return true

func damage_base(amount: int) -> void:
	base_health -= amount
	EventBus.base_health_changed.emit(base_health)
	if base_health <= 0:
		EventBus.run_ended.emit(false)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.run_ended.connect(_on_run_ended)

func _on_run_ended(victory: bool) -> void:
	MetaProgression.record_run(victory, current_wave)
	state = State.GAME_OVER
