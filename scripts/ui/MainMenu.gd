extends CanvasLayer

@onready var title_label:     Label         = $CenterBox/VBox/TitleLabel
@onready var best_wave_label: Label         = $CenterBox/VBox/BestWaveLabel
@onready var btn_easy:        Button        = $CenterBox/VBox/DiffRow/Easy
@onready var btn_medium:      Button        = $CenterBox/VBox/DiffRow/Medium
@onready var btn_hard:        Button        = $CenterBox/VBox/DiffRow/Hard
@onready var btn_play:        Button        = $CenterBox/VBox/PlayButton
@onready var vbox:            VBoxContainer = $CenterBox/VBox

var selected_difficulty := 1

# ─── Palette Dark Fantasy ────────────────────────────────────────────────────
const C_STONE_DARK  := Color(0.102, 0.102, 0.122)   # #1A1A1F
const C_STONE_MID   := Color(0.145, 0.145, 0.188)   # #252530
const C_STONE_LIGHT := Color(0.208, 0.208, 0.247)   # #35353F
const C_PARCH_DARK  := Color(0.165, 0.125, 0.094)   # #2A2018
const C_RUST_BROWN  := Color(0.361, 0.227, 0.118)   # #5C3A1E
const C_AGED_GOLD   := Color(0.784, 0.573, 0.165)   # #C8922A
const C_PALE_GOLD   := Color(0.910, 0.788, 0.478)   # #E8C97A
const C_BONE_WHITE  := Color(0.831, 0.788, 0.659)   # #D4C9A8
const C_ASH_GRAY    := Color(0.541, 0.502, 0.439)   # #8A8070
const C_DIFF_EASY   := Color(0.180, 0.478, 0.259)   # #2E7A42
const C_DIFF_MEDIUM := Color(0.627, 0.408, 0.125)   # #A06820
const C_DIFF_HARD   := Color(0.478, 0.122, 0.122)   # #7A1F1F

func _ready() -> void:
	_apply_styles()
	btn_easy.text   = "Normal\n40 manches"
	btn_medium.text = "Difficile\n60 manches"
	btn_hard.text   = "Enfer\n80 manches"
	btn_easy.pressed.connect(_select_difficulty.bind(1))
	btn_medium.pressed.connect(_select_difficulty.bind(2))
	btn_hard.pressed.connect(_select_difficulty.bind(3))
	btn_play.pressed.connect(_on_play)
	if MetaProgression.total_runs > 0:
		best_wave_label.visible = true
		best_wave_label.text = "Meilleure vague : %d" % MetaProgression.best_wave
	_select_difficulty(1)
	_animate_intro()

func _apply_styles() -> void:
	_style_diff_button(btn_easy,   C_DIFF_EASY)
	_style_diff_button(btn_medium, C_DIFF_MEDIUM)
	_style_diff_button(btn_hard,   C_DIFF_HARD)
	_style_play_button()

func _make_stylebox(bg: Color, border: Color, radius: int = 2, bw: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left   = bw
	s.border_width_right  = bw
	s.border_width_top    = bw
	s.border_width_bottom = bw
	s.corner_radius_top_left     = radius
	s.corner_radius_top_right    = radius
	s.corner_radius_bottom_left  = radius
	s.corner_radius_bottom_right = radius
	s.content_margin_left   = 12
	s.content_margin_right  = 12
	s.content_margin_top    = 6
	s.content_margin_bottom = 6
	return s

func _style_diff_button(btn: Button, accent: Color) -> void:
	var dim := Color(accent.r, accent.g, accent.b, 0.4)
	btn.add_theme_stylebox_override("normal",  _make_stylebox(C_STONE_MID,   dim))
	btn.add_theme_stylebox_override("hover",   _make_stylebox(C_STONE_LIGHT, accent))
	btn.add_theme_stylebox_override("pressed", _make_stylebox(C_STONE_DARK,  accent))
	btn.add_theme_stylebox_override("focus",   _make_stylebox(C_STONE_MID,   dim))
	btn.add_theme_color_override("font_color",         C_BONE_WHITE)
	btn.add_theme_color_override("font_hover_color",   C_PALE_GOLD)
	btn.add_theme_color_override("font_pressed_color", C_PALE_GOLD)

func _style_play_button() -> void:
	var gold_dim := Color(C_AGED_GOLD.r, C_AGED_GOLD.g, C_AGED_GOLD.b, 0.5)
	btn_play.add_theme_stylebox_override("normal",  _make_stylebox(C_PARCH_DARK,  C_AGED_GOLD))
	btn_play.add_theme_stylebox_override("hover",   _make_stylebox(C_STONE_MID,   C_PALE_GOLD))
	btn_play.add_theme_stylebox_override("pressed", _make_stylebox(C_STONE_DARK,  C_AGED_GOLD))
	btn_play.add_theme_stylebox_override("focus",   _make_stylebox(C_PARCH_DARK,  gold_dim))
	btn_play.add_theme_color_override("font_color",         C_PALE_GOLD)
	btn_play.add_theme_color_override("font_hover_color",   Color.WHITE)
	btn_play.add_theme_color_override("font_pressed_color", C_PALE_GOLD)

func _select_difficulty(d: int) -> void:
	selected_difficulty = d
	var accents := [C_DIFF_EASY, C_DIFF_MEDIUM, C_DIFF_HARD]
	var btns    := [btn_easy, btn_medium, btn_hard]
	for i in 3:
		var btn:    Button = btns[i]
		var accent: Color  = accents[i]
		if i + 1 == d:
			btn.add_theme_stylebox_override("normal", _make_stylebox(accent.darkened(0.35), accent))
			btn.add_theme_color_override("font_color", C_PALE_GOLD)
		else:
			var dim := Color(accent.r, accent.g, accent.b, 0.4)
			btn.add_theme_stylebox_override("normal", _make_stylebox(C_STONE_MID, dim))
			btn.add_theme_color_override("font_color", C_ASH_GRAY)

func _animate_intro() -> void:
	vbox.modulate.a = 0.0
	vbox.position.y += 20.0
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(vbox, "modulate:a",  1.0, 0.6)
	tween.parallel().tween_property(vbox, "position:y", vbox.position.y - 20.0, 0.6)

func _on_play() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(vbox, "modulate:a", 0.0, 0.25)
	await tween.finished
	GameManager.difficulty = selected_difficulty
	GameManager.start_run()
