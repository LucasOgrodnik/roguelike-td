extends CanvasLayer

@onready var title_label  = $CenterBox/Panel/VBox/TitleLabel
@onready var title_sep    = $CenterBox/Panel/VBox/TitleSep
@onready var wave_label   = $CenterBox/Panel/VBox/WaveLabel
@onready var restart_btn  = $CenterBox/Panel/VBox/Buttons/RestartButton
@onready var menu_btn     = $CenterBox/Panel/VBox/Buttons/MenuButton
@onready var panel        = $CenterBox/Panel

# ─── Palette Dark Fantasy ────────────────────────────────────────────────────
const C_STONE_DARK  := Color(0.102, 0.102, 0.122)
const C_STONE_MID   := Color(0.145, 0.145, 0.188)
const C_STONE_LIGHT := Color(0.208, 0.208, 0.247)
const C_RUST_BROWN  := Color(0.361, 0.227, 0.118)
const C_AGED_GOLD   := Color(0.784, 0.573, 0.165)
const C_PALE_GOLD   := Color(0.910, 0.788, 0.478)
const C_BONE_WHITE  := Color(0.831, 0.788, 0.659)
const C_ASH_GRAY    := Color(0.541, 0.502, 0.439)
const C_VICTORY     := Color(0.784, 0.706, 0.125)   # or terni sobre
const C_DEFEAT      := Color(0.545, 0.102, 0.102)   # sang séché

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_apply_styles()
	restart_btn.pressed.connect(_on_restart)
	menu_btn.pressed.connect(_on_menu)
	EventBus.run_ended.connect(_on_run_ended)

func _apply_styles() -> void:
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = C_STONE_DARK
	panel_sb.border_color = C_RUST_BROWN
	panel_sb.border_width_left   = 2
	panel_sb.border_width_right  = 2
	panel_sb.border_width_top    = 2
	panel_sb.border_width_bottom = 2
	panel_sb.corner_radius_top_left     = 2
	panel_sb.corner_radius_top_right    = 2
	panel_sb.corner_radius_bottom_left  = 2
	panel_sb.corner_radius_bottom_right = 2
	panel_sb.content_margin_left   = 32
	panel_sb.content_margin_right  = 32
	panel_sb.content_margin_top    = 28
	panel_sb.content_margin_bottom = 28
	panel.add_theme_stylebox_override("panel", panel_sb)

	title_sep.add_theme_color_override("separator", C_RUST_BROWN)
	wave_label.add_theme_color_override("font_color", C_ASH_GRAY)

	_style_button(restart_btn, C_AGED_GOLD, true)
	_style_button(menu_btn,    C_RUST_BROWN, false)

func _make_stylebox(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left   = 2
	s.border_width_right  = 2
	s.border_width_top    = 2
	s.border_width_bottom = 2
	s.corner_radius_top_left     = 2
	s.corner_radius_top_right    = 2
	s.corner_radius_bottom_left  = 2
	s.corner_radius_bottom_right = 2
	s.content_margin_left   = 12
	s.content_margin_right  = 12
	s.content_margin_top    = 8
	s.content_margin_bottom = 8
	return s

func _style_button(btn: Button, accent: Color, primary: bool) -> void:
	var dim := Color(accent.r, accent.g, accent.b, 0.4)
	var bg   := C_STONE_MID if primary else C_STONE_DARK
	btn.add_theme_stylebox_override("normal",  _make_stylebox(bg,            dim))
	btn.add_theme_stylebox_override("hover",   _make_stylebox(C_STONE_LIGHT, accent))
	btn.add_theme_stylebox_override("pressed", _make_stylebox(C_STONE_DARK,  accent))
	btn.add_theme_stylebox_override("focus",   _make_stylebox(bg,            dim))
	btn.add_theme_color_override("font_color",         C_BONE_WHITE)
	btn.add_theme_color_override("font_hover_color",   C_PALE_GOLD)
	btn.add_theme_color_override("font_pressed_color", C_PALE_GOLD)

func _on_run_ended(victory: bool) -> void:
	visible = true
	get_tree().paused = true
	_animate_in()
	if victory:
		title_label.text = "VICTOIRE"
		title_label.add_theme_color_override("font_color", C_VICTORY)
	else:
		title_label.text = "DÉFAITE"
		title_label.add_theme_color_override("font_color", C_DEFEAT)
	wave_label.text = "Vague atteinte : %d" % GameManager.current_wave

func _animate_in() -> void:
	panel.modulate.a = 0.0
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, 0.4)

func _on_restart() -> void:
	get_tree().paused = false
	GameManager.start_run()

func _on_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
