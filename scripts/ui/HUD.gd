## HUD.gd
extends CanvasLayer

@onready var gold_label    = $StatPanel/VBox/GoldLabel
@onready var hp_label      = $StatPanel/VBox/HPLabel
@onready var wave_label    = $StatPanel/VBox/WaveLabel
@onready var tower_buttons = $TowerButtons

var tower_paths = [
	{"path": "res://scenes/entities/heroes/ArcherHero.tscn",  "label": "Archer"},
	{"path": "res://scenes/entities/heroes/MageHero.tscn",    "label": "Mage"},
	{"path": "res://scenes/entities/heroes/WarriorHero.tscn", "label": "Guerrier"},
]

var _gem_screen: CanvasLayer = null

# ─── Palette Dark Fantasy ────────────────────────────────────────────────────
const C_STONE_DARK  := Color(0.102, 0.102, 0.122)
const C_STONE_MID   := Color(0.145, 0.145, 0.188)
const C_STONE_LIGHT := Color(0.208, 0.208, 0.247)
const C_PARCH_DARK  := Color(0.165, 0.125, 0.094)
const C_RUST_BROWN  := Color(0.361, 0.227, 0.118)
const C_AGED_GOLD   := Color(0.784, 0.573, 0.165)
const C_PALE_GOLD   := Color(0.910, 0.788, 0.478)
const C_BONE_WHITE  := Color(0.831, 0.788, 0.659)
const C_ASH_GRAY    := Color(0.541, 0.502, 0.439)
const C_BLOOD_DIM   := Color(0.545, 0.102, 0.102, 0.8)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.gold_changed.connect(_on_gold_changed)
	EventBus.base_health_changed.connect(_on_hp_changed)
	EventBus.wave_started.connect(_on_wave_started)
	_apply_panel_style()
	_setup_buttons()
	_setup_gem_sidebar()
	_setup_menu_button()
	_refresh()

func _apply_panel_style() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(C_PARCH_DARK.r, C_PARCH_DARK.g, C_PARCH_DARK.b, 0.92)
	sb.border_color = C_RUST_BROWN
	sb.border_width_left   = 1
	sb.border_width_right  = 1
	sb.border_width_top    = 1
	sb.border_width_bottom = 1
	sb.corner_radius_top_left     = 2
	sb.corner_radius_top_right    = 2
	sb.corner_radius_bottom_left  = 2
	sb.corner_radius_bottom_right = 2
	sb.content_margin_left   = 8
	sb.content_margin_right  = 8
	sb.content_margin_top    = 6
	sb.content_margin_bottom = 6
	$StatPanel.add_theme_stylebox_override("panel", sb)
	gold_label.add_theme_color_override("font_color", C_AGED_GOLD)
	hp_label.add_theme_color_override("font_color", C_BONE_WHITE)
	wave_label.add_theme_color_override("font_color", C_ASH_GRAY)

func _make_btn_sb(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left   = 1
	s.border_width_right  = 1
	s.border_width_top    = 1
	s.border_width_bottom = 1
	s.corner_radius_top_left     = 2
	s.corner_radius_top_right    = 2
	s.corner_radius_bottom_left  = 2
	s.corner_radius_bottom_right = 2
	s.content_margin_left   = 8
	s.content_margin_right  = 8
	s.content_margin_top    = 4
	s.content_margin_bottom = 4
	return s

func _apply_tower_btn_style(btn: Button, affordable: bool) -> void:
	var rust_dim := Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.5)
	if affordable:
		btn.add_theme_stylebox_override("normal",  _make_btn_sb(C_STONE_MID,   rust_dim))
		btn.add_theme_color_override("font_color", C_BONE_WHITE)
	else:
		btn.add_theme_stylebox_override("normal", _make_btn_sb(Color(0.08, 0.04, 0.04), Color(C_BLOOD_DIM.r, C_BLOOD_DIM.g, C_BLOOD_DIM.b, 0.4)))
		btn.add_theme_color_override("font_color", C_BLOOD_DIM)

func _setup_buttons() -> void:
	var rust_dim := Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.5)
	for i in range(tower_paths.size()):
		var data  = tower_paths[i]
		var scene = load(data["path"])
		var tmp   = scene.instantiate()
		var cost  = tmp.cost if tmp.get("cost") != null else 0
		tmp.free()
		var btn: Button = tower_buttons.get_child(i)
		btn.text = "%s\n%dg" % [data["label"], cost]
		btn.set_meta("cost", cost)
		btn.add_theme_stylebox_override("normal",  _make_btn_sb(C_STONE_MID,   rust_dim))
		btn.add_theme_stylebox_override("hover",   _make_btn_sb(C_STONE_LIGHT, C_AGED_GOLD))
		btn.add_theme_stylebox_override("pressed", _make_btn_sb(C_STONE_DARK,  C_RUST_BROWN))
		btn.add_theme_stylebox_override("focus",   _make_btn_sb(C_STONE_MID,   rust_dim))
		btn.add_theme_color_override("font_color",         C_BONE_WHITE)
		btn.add_theme_color_override("font_hover_color",   C_PALE_GOLD)
		btn.add_theme_color_override("font_pressed_color", C_PALE_GOLD)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(_select_tower.bind(scene, btn))

func _setup_gem_sidebar() -> void:
	_gem_screen = load("res://scripts/ui/GemScreen.gd").new()
	get_tree().root.add_child.call_deferred(_gem_screen)

func _setup_menu_button() -> void:
	var rust_dim := Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.5)
	var menu_btn := Button.new()
	menu_btn.text = "≡"
	menu_btn.anchor_left   = 1.0
	menu_btn.anchor_right  = 1.0
	menu_btn.offset_left   = -42.0
	menu_btn.offset_top    = 8.0
	menu_btn.offset_right  = -8.0
	menu_btn.offset_bottom = 36.0
	menu_btn.add_theme_stylebox_override("normal",  _make_btn_sb(C_STONE_MID,   rust_dim))
	menu_btn.add_theme_stylebox_override("hover",   _make_btn_sb(C_STONE_LIGHT, C_AGED_GOLD))
	menu_btn.add_theme_stylebox_override("pressed", _make_btn_sb(C_STONE_DARK,  C_RUST_BROWN))
	menu_btn.add_theme_stylebox_override("focus",   _make_btn_sb(C_STONE_MID,   rust_dim))
	menu_btn.add_theme_color_override("font_color",       C_BONE_WHITE)
	menu_btn.add_theme_color_override("font_hover_color", C_PALE_GOLD)
	menu_btn.add_theme_font_size_override("font_size", 16)
	menu_btn.pressed.connect(_on_menu_pressed)
	add_child(menu_btn)

func _select_tower(scene: PackedScene, _btn: Button) -> void:
	var placement = get_tree().get_first_node_in_group("placement_system")
	if placement:
		placement.select_tower(scene)

func _refresh() -> void:
	gold_label.text = "⚜ Or : %d"  % GameManager.gold
	hp_label.text   = "♥ Vie : %d" % GameManager.base_health
	var max_waves  := GameManager.get_max_waves()
	var phase_name : String = GameManager.get_phase_theme(GameManager.get_current_phase())["name"]
	wave_label.text = "☠ Vague : %d/%d  —  %s" % [GameManager.current_wave, max_waves, phase_name]
	_update_buttons(GameManager.gold)

func _update_buttons(gold: int) -> void:
	for btn in tower_buttons.get_children():
		var cost = btn.get_meta("cost", 0)
		_apply_tower_btn_style(btn, gold >= cost)

func _on_gold_changed(amount: int) -> void:
	gold_label.text = "⚜ Or : %d" % amount
	_update_buttons(amount)

func _on_hp_changed(hp: int) -> void:
	hp_label.text = "♥ Vie : %d" % hp

func _on_wave_started(wave: int) -> void:
	var max_waves := GameManager.get_max_waves()
	var phase_name: String = GameManager.get_phase_theme(GameManager.get_current_phase())["name"]
	wave_label.text = "☠ Vague : %d/%d  —  %s" % [wave, max_waves, phase_name]

func show_phase_announcement(phase: int) -> void:
	var theme: Dictionary = GameManager.get_phase_theme(phase)
	var label := Label.new()
	label.text = "— %s —" % theme["name"]
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", theme["accent"])
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
	label.anchors_preset       = Control.PRESET_CENTER
	label.set_anchor_and_offset(SIDE_LEFT,   0.5, -200)
	label.set_anchor_and_offset(SIDE_RIGHT,  0.5,  200)
	label.set_anchor_and_offset(SIDE_TOP,    0.5,  -30)
	label.set_anchor_and_offset(SIDE_BOTTOM, 0.5,   30)
	label.modulate.a = 0.0
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.4)
	tween.tween_interval(2.0)
	tween.tween_property(label, "modulate:a", 0.0, 0.6)
	tween.tween_callback(label.queue_free)

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
