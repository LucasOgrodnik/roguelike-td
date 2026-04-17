extends CanvasLayer
signal reward_chosen

@onready var cards     = $CenterBox/VBox/Cards
@onready var title_lbl = $CenterBox/VBox/Title
@onready var title_sep = $CenterBox/VBox/TitleSep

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

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	title_lbl.text = "— CHOISIR UNE RELIQUE —"
	title_lbl.add_theme_color_override("font_color", C_AGED_GOLD)
	title_sep.add_theme_color_override("separator", C_RUST_BROWN)
	for card in cards.get_children():
		_apply_card_style(card)

func _make_card_sb(bg: Color, border: Color) -> StyleBoxFlat:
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
	s.content_margin_left   = 14
	s.content_margin_right  = 14
	s.content_margin_top    = 12
	s.content_margin_bottom = 12
	return s

func _apply_card_style(card: Button) -> void:
	var rust_dim := Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.5)
	card.add_theme_stylebox_override("normal",   _make_card_sb(C_STONE_MID,  rust_dim))
	card.add_theme_stylebox_override("hover",    _make_card_sb(C_STONE_LIGHT, C_AGED_GOLD))
	card.add_theme_stylebox_override("pressed",  _make_card_sb(C_STONE_DARK,  C_AGED_GOLD))
	card.add_theme_stylebox_override("disabled", _make_card_sb(Color(0.07, 0.06, 0.07), Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.2)))
	card.add_theme_stylebox_override("focus",    _make_card_sb(C_STONE_MID,  rust_dim))
	card.add_theme_color_override("font_color",          C_BONE_WHITE)
	card.add_theme_color_override("font_hover_color",    C_PALE_GOLD)
	card.add_theme_color_override("font_pressed_color",  C_PALE_GOLD)
	card.add_theme_color_override("font_disabled_color", Color(C_ASH_GRAY.r, C_ASH_GRAY.g, C_ASH_GRAY.b, 0.35))

func show_rewards() -> void:
	visible = true
	get_tree().paused = true
	var choices = _pick_three_gems()
	for i in range(3):
		_setup_card(cards.get_child(i), choices[i])
	_animate_in()

func _animate_in() -> void:
	var vbox = $CenterBox/VBox
	vbox.modulate.a = 0.0
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(vbox, "modulate:a", 1.0, 0.35)

func _pick_three_gems() -> Array:
	var pool: Array[GemResource] = []
	for type in GemResource.GemType.values():
		pool.append(GemResource.create(type, GemResource.GemTier.CRACKED))
		pool.append(GemResource.create(type, GemResource.GemTier.POLISHED))
	pool.shuffle()
	return pool.slice(0, 3)

func _setup_card(card: Button, gem: GemResource) -> void:
	card.disabled = false
	card.modulate = Color(1, 1, 1)
	_apply_card_style(card)

	var gem_color := GemResource.COLORS.get(gem.gem_type, C_AGED_GOLD) as Color
	var icon      := GemResource.ICONS.get(gem.gem_type, "?") as String
	var val       := gem.stat_value
	var unit      := _unit_label(gem)
	var fmt_val   := "%d" % val if val >= 1 else "+%.0f%%" % (val * 100)

	card.text = "%s  %s\n\n%s %s" % [icon, gem.display_name, fmt_val, unit]
	card.add_theme_font_size_override("font_size", 13)
	card.add_theme_color_override("font_color",       gem_color.lerp(C_BONE_WHITE, 0.35))
	card.add_theme_color_override("font_hover_color", C_PALE_GOLD)

	for sig in ["pressed", "mouse_entered", "mouse_exited"]:
		var cb_map = {"pressed": _on_card_chosen, "mouse_entered": _on_card_hover, "mouse_exited": _on_card_unhover}
		if card.is_connected(sig, cb_map[sig]):
			card.disconnect(sig, cb_map[sig])

	card.pressed.connect(_on_card_chosen.bind(gem, card))
	card.mouse_entered.connect(_on_card_hover.bind(card))
	card.mouse_exited.connect(_on_card_unhover.bind(card))

func _unit_label(gem: GemResource) -> String:
	match gem.gem_type:
		GemResource.GemType.RUBY:       return "dégâts"
		GemResource.GemType.SAPPHIRE:   return "attk/s"
		GemResource.GemType.EMERALD:    return "portée"
		GemResource.GemType.TOPAZ:      return "crit"
		GemResource.GemType.AMETHYST:   return "slow"
		GemResource.GemType.TOURMALINE: return "rebonds"
		GemResource.GemType.CITRINE:    return "tirs"
		GemResource.GemType.ONYX:       return "sec brûlure"
		GemResource.GemType.ZIRCON:     return "chaînes"
	return ""

func _on_card_hover(card: Button) -> void:
	card.pivot_offset = card.size / 2.0
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.04, 1.04), 0.1)

func _on_card_unhover(card: Button) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.1)

func _on_card_chosen(gem: GemResource, card: Button) -> void:
	for c in cards.get_children():
		c.disabled = true
		if c != card:
			c.modulate = Color(1, 1, 1, 0.25)
	card.modulate = Color(1.15, 1.0, 0.65)
	GemManager.add_gem(gem)
	await get_tree().create_timer(0.6).timeout
	get_tree().paused = false
	visible = false
	reward_chosen.emit()
