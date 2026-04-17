## GemScreen.gd
## Panneau contextuel affiché au clic sur une tour : stats + gemmes sockettées + inventaire.
extends CanvasLayer

# ─── Palette Dark Fantasy ────────────────────────────────────────────────────
const C_STONE_DARK  := Color(0.102, 0.102, 0.122)
const C_STONE_MID   := Color(0.145, 0.145, 0.188)
const C_STONE_LIGHT := Color(0.208, 0.208, 0.247)
const C_PARCH_DARK  := Color(0.165, 0.125, 0.094)
const C_PARCH_MID   := Color(0.239, 0.184, 0.118)
const C_RUST_BROWN  := Color(0.361, 0.227, 0.118)
const C_AGED_GOLD   := Color(0.784, 0.573, 0.165)
const C_PALE_GOLD   := Color(0.910, 0.788, 0.478)
const C_BONE_WHITE  := Color(0.831, 0.788, 0.659)
const C_ASH_GRAY    := Color(0.541, 0.502, 0.439)
const C_SHADOW_GRAY := Color(0.290, 0.271, 0.251)

# ─── Constantes visuelles ───────────────────────────────────────────────────
const SIDEBAR_WIDTH  := 200
const TIER_LABELS    := ["", "I", "II", "III"]
const DRAG_THRESHOLD := 6.0

# ─── État interne ────────────────────────────────────────────────────────────
var _selected_tower: Node      = null
var _selected_gem: GemResource = null
var _dragging: bool            = false
var _drag_gem: GemResource     = null
var _drag_preview: Label       = null
var _drag_start_pos: Vector2   = Vector2.ZERO
var _drag_pending: bool        = false
var _highlight_tower: Node     = null
var _highlight_circle: Node2D  = null

# ─── Références UI ───────────────────────────────────────────────────────────
var _panel: PanelContainer
var _tower_name_label: Label
var _stats_label: Label
var _sockets_container: HBoxContainer
var _inv_container: HFlowContainer
var _combine_btn: Button
var _status_label: Label
var _selected_label: Label
var _unsocket_btn: Button

# ─── Helpers StyleBox ────────────────────────────────────────────────────────
func _make_sb(bg: Color, border: Color, bw: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.border_width_left   = bw
	s.border_width_right  = bw
	s.border_width_top    = bw
	s.border_width_bottom = bw
	s.corner_radius_top_left     = 2
	s.corner_radius_top_right    = 2
	s.corner_radius_bottom_left  = 2
	s.corner_radius_bottom_right = 2
	s.content_margin_left   = 6
	s.content_margin_right  = 6
	s.content_margin_top    = 4
	s.content_margin_bottom = 4
	return s

func _style_small_btn(btn: Button, accent: Color) -> void:
	var dim := Color(accent.r, accent.g, accent.b, 0.4)
	btn.add_theme_stylebox_override("normal",   _make_sb(C_STONE_MID,   dim))
	btn.add_theme_stylebox_override("hover",    _make_sb(C_STONE_LIGHT, accent))
	btn.add_theme_stylebox_override("pressed",  _make_sb(C_STONE_DARK,  accent))
	btn.add_theme_stylebox_override("disabled", _make_sb(Color(0.07, 0.06, 0.07), Color(0.2, 0.17, 0.14, 0.3)))
	btn.add_theme_stylebox_override("focus",    _make_sb(C_STONE_MID,   dim))
	btn.add_theme_color_override("font_color",          C_ASH_GRAY)
	btn.add_theme_color_override("font_hover_color",    C_PALE_GOLD)
	btn.add_theme_color_override("font_pressed_color",  C_PALE_GOLD)
	btn.add_theme_color_override("font_disabled_color", Color(C_SHADOW_GRAY.r, C_SHADOW_GRAY.g, C_SHADOW_GRAY.b, 0.4))

func _style_socket_btn(btn: Button, gem: GemResource) -> void:
	var rust_dim := Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.5)
	btn.add_theme_stylebox_override("normal",  _make_sb(C_STONE_DARK,  rust_dim))
	btn.add_theme_stylebox_override("hover",   _make_sb(C_STONE_MID,   C_AGED_GOLD))
	btn.add_theme_stylebox_override("pressed", _make_sb(C_PARCH_DARK,  C_AGED_GOLD))
	btn.add_theme_stylebox_override("focus",   _make_sb(C_STONE_DARK,  rust_dim))
	if gem:
		var color := GemResource.COLORS.get(gem.gem_type, C_AGED_GOLD) as Color
		btn.add_theme_color_override("font_color",       color)
		btn.add_theme_color_override("font_hover_color", color.lightened(0.25))
	else:
		btn.add_theme_color_override("font_color",       C_SHADOW_GRAY)
		btn.add_theme_color_override("font_hover_color", C_ASH_GRAY)

func _style_inv_btn(btn: Button, gem: GemResource, selected: bool) -> void:
	var gem_color := GemResource.COLORS.get(gem.gem_type, C_AGED_GOLD) as Color
	var border    := C_AGED_GOLD if selected else Color(C_RUST_BROWN.r, C_RUST_BROWN.g, C_RUST_BROWN.b, 0.5)
	var bg        := C_PARCH_DARK if selected else C_STONE_DARK
	btn.add_theme_stylebox_override("normal",  _make_sb(bg,           border))
	btn.add_theme_stylebox_override("hover",   _make_sb(C_STONE_MID,  C_AGED_GOLD))
	btn.add_theme_stylebox_override("pressed", _make_sb(C_PARCH_DARK, C_AGED_GOLD))
	btn.add_theme_stylebox_override("focus",   _make_sb(bg,           border))
	btn.add_theme_color_override("font_color",       gem_color)
	btn.add_theme_color_override("font_hover_color", gem_color.lightened(0.2))

# ─── Entrée ──────────────────────────────────────────────────────────────────
func _input(event: InputEvent) -> void:
	if not _panel.visible:
		return

	if _drag_pending and event is InputEventMouseMotion:
		if event.global_position.distance_to(_drag_start_pos) > DRAG_THRESHOLD:
			_drag_pending = false
			_begin_drag()

	if _dragging and event is InputEventMouseMotion:
		if _drag_preview:
			_drag_preview.global_position = event.global_position + Vector2(8, -30)
		_update_highlight(event.global_position)

	if (_dragging or _drag_pending) and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			if _dragging:
				_drop_gem(event.global_position)
			else:
				_drag_pending = false
				_on_gem_clicked(_drag_gem)

func _update_highlight(screen_pos: Vector2) -> void:
	var tower = _find_tower_at(screen_pos)
	if tower != _highlight_tower:
		_clear_highlight()
		_highlight_tower = tower
		if tower:
			_show_highlight(tower)

func _show_highlight(tower: Node) -> void:
	if _highlight_circle:
		_highlight_circle.queue_free()
	_highlight_circle = Node2D.new()
	_highlight_circle.z_index = 50
	tower.add_child(_highlight_circle)
	_highlight_circle.set_script(preload("res://scripts/ui/GemDropHighlight.gd"))

func _clear_highlight() -> void:
	_highlight_tower = null
	if _highlight_circle and is_instance_valid(_highlight_circle):
		_highlight_circle.queue_free()
	_highlight_circle = null

func _find_tower_at(screen_pos: Vector2) -> Node:
	var camera = get_viewport().get_camera_2d()
	if not camera:
		return null
	var world_pos = _screen_to_world(screen_pos, camera)
	var best_tower: Node = null
	var best_dist := 40.0
	for tower in get_tree().get_nodes_in_group("towers"):
		var d = tower.global_position.distance_to(world_pos)
		if d < best_dist:
			best_dist = d
			best_tower = tower
	return best_tower

func _drop_gem(screen_pos: Vector2) -> void:
	if not _drag_gem:
		_end_drag()
		return
	var target_tower = _find_tower_at(screen_pos)
	if not target_tower and _selected_tower:
		target_tower = _selected_tower
	if target_tower:
		var tower_id = target_tower.get_instance_id()
		GemManager.register_tower(tower_id)
		var sockets: Array = GemManager.tower_sockets.get(tower_id, [null, null, null])
		var socketed := false
		for i in range(3):
			if sockets[i] == null:
				var ok = GemManager.socket_gem(tower_id, i, _drag_gem)
				if ok:
					GemManager.apply_to_tower(target_tower)
					_status_label.text = "%s → %s" % [_drag_gem.display_name, target_tower.name]
					socketed = true
				break
		if not socketed:
			_status_label.text = "Emplacements pleins"
	else:
		_status_label.text = ""
	_end_drag()
	_refresh()

func _screen_to_world(screen_pos: Vector2, camera: Camera2D) -> Vector2:
	var viewport_size = get_viewport().get_visible_rect().size
	var offset = screen_pos - viewport_size / 2.0
	return camera.global_position + offset / camera.zoom

func _begin_drag() -> void:
	_dragging = true
	_drag_preview = Label.new()
	var color = GemResource.COLORS.get(_drag_gem.gem_type, Color.WHITE)
	_drag_preview.text = GemResource.ICONS.get(_drag_gem.gem_type, "?")
	_drag_preview.add_theme_font_size_override("font_size", 28)
	_drag_preview.add_theme_color_override("font_color", color)
	_drag_preview.modulate.a = 0.75
	_drag_preview.z_index = 100
	_drag_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_drag_preview)

func _end_drag() -> void:
	_dragging = false
	_drag_pending = false
	_drag_gem = null
	_clear_highlight()
	if _drag_preview:
		_drag_preview.queue_free()
		_drag_preview = null

# ─── Cycle de vie ────────────────────────────────────────────────────────────
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build_ui()
	_panel.visible = false
	EventBus.gem_added.connect(_refresh)
	EventBus.gem_socketed.connect(_refresh_all)
	EventBus.gem_unsocketed.connect(_refresh_all)
	EventBus.gem_combined.connect(_refresh)
	EventBus.tower_selected.connect(_on_tower_selected)

func _on_tower_selected(tower: Node) -> void:
	if tower == null:
		_close()
		return
	_selected_tower = tower
	_panel.visible = true
	_refresh()

func _close() -> void:
	_panel.visible = false
	_selected_tower = null
	_selected_gem = null
	_end_drag()

# ─── Construction UI ─────────────────────────────────────────────────────────
func _build_ui() -> void:
	_panel = PanelContainer.new()

	# Fond parchemin sombre avec bordure rouille à gauche
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(C_PARCH_DARK.r, C_PARCH_DARK.g, C_PARCH_DARK.b, 0.96)
	sb.border_color = C_RUST_BROWN
	sb.border_width_left   = 2
	sb.border_width_right  = 0
	sb.border_width_top    = 0
	sb.border_width_bottom = 0
	sb.corner_radius_top_left    = 2
	sb.corner_radius_bottom_left = 2
	sb.content_margin_left   = 10
	sb.content_margin_right  = 10
	sb.content_margin_top    = 10
	sb.content_margin_bottom = 10
	_panel.add_theme_stylebox_override("panel", sb)

	_panel.anchor_left   = 1.0
	_panel.anchor_right  = 1.0
	_panel.anchor_top    = 0.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left   = -SIDEBAR_WIDTH
	_panel.offset_right  = 0
	_panel.offset_top    = 0
	_panel.offset_bottom = 0
	add_child(_panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 5)
	_panel.add_child(root)

	# ── Nom de la tour ──
	_tower_name_label = Label.new()
	_tower_name_label.add_theme_font_size_override("font_size", 13)
	_tower_name_label.add_theme_color_override("font_color", C_AGED_GOLD)
	_tower_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_tower_name_label)

	var sep1 := HSeparator.new()
	sep1.add_theme_color_override("separator", C_RUST_BROWN)
	root.add_child(sep1)

	# ── Stats ──
	_stats_label = Label.new()
	_stats_label.add_theme_font_size_override("font_size", 10)
	_stats_label.add_theme_color_override("font_color", C_BONE_WHITE)
	_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_stats_label)

	var sep2 := HSeparator.new()
	sep2.add_theme_color_override("separator", C_RUST_BROWN)
	root.add_child(sep2)

	# ── Gemmes sockettées ──
	var sockets_title := Label.new()
	sockets_title.text = "RELIQUES ÉQUIPÉES"
	sockets_title.add_theme_font_size_override("font_size", 9)
	sockets_title.add_theme_color_override("font_color", C_RUST_BROWN)
	sockets_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(sockets_title)

	_sockets_container = HBoxContainer.new()
	_sockets_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_sockets_container.add_theme_constant_override("separation", 5)
	root.add_child(_sockets_container)

	_unsocket_btn = Button.new()
	_unsocket_btn.text = "✕ Retirer"
	_unsocket_btn.add_theme_font_size_override("font_size", 9)
	_unsocket_btn.disabled = true
	_style_small_btn(_unsocket_btn, C_RUST_BROWN)
	_unsocket_btn.pressed.connect(_on_unsocket_pressed)
	root.add_child(_unsocket_btn)

	var sep3 := HSeparator.new()
	sep3.add_theme_color_override("separator", C_RUST_BROWN)
	root.add_child(sep3)

	# ── Inventaire ──
	var inv_label := Label.new()
	inv_label.text = "INVENTAIRE"
	inv_label.add_theme_font_size_override("font_size", 9)
	inv_label.add_theme_color_override("font_color", C_RUST_BROWN)
	inv_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(inv_label)

	_selected_label = Label.new()
	_selected_label.add_theme_font_size_override("font_size", 9)
	_selected_label.add_theme_color_override("font_color", C_PALE_GOLD)
	_selected_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_selected_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_selected_label)

	var inv_scroll := ScrollContainer.new()
	inv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(inv_scroll)

	_inv_container = HFlowContainer.new()
	_inv_container.add_theme_constant_override("h_separation", 4)
	_inv_container.add_theme_constant_override("v_separation", 4)
	_inv_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inv_scroll.add_child(_inv_container)

	_combine_btn = Button.new()
	_combine_btn.text = "⟳ Fusionner"
	_combine_btn.add_theme_font_size_override("font_size", 10)
	_combine_btn.disabled = true
	_style_small_btn(_combine_btn, C_AGED_GOLD)
	_combine_btn.pressed.connect(_on_combine_pressed)
	root.add_child(_combine_btn)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 9)
	_status_label.add_theme_color_override("font_color", C_ASH_GRAY)
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_status_label)

# ─── Rafraîchissement ────────────────────────────────────────────────────────
func _refresh(_arg1 = null, _arg2 = null, _arg3 = null) -> void:
	_refresh_tower_info()
	_refresh_sockets()
	_refresh_inventory()
	_refresh_combine_btn()
	_refresh_unsocket_btn()

func _refresh_all(_a = null, _b = null, _c = null) -> void:
	_refresh()

func _refresh_tower_info() -> void:
	if not _selected_tower or not is_instance_valid(_selected_tower):
		_tower_name_label.text = ""
		_stats_label.text = ""
		return
	_tower_name_label.text = "⛫  %s" % _selected_tower.name
	var lines: Array[String] = []
	if _selected_tower.get("damage") != null:
		lines.append("Dégâts : %d" % _selected_tower.damage)
	if _selected_tower.get("fire_rate") != null:
		lines.append("Cadence : %.1f/s" % _selected_tower.fire_rate)
	if _selected_tower.get("range") != null:
		lines.append("Portée : %.0f" % _selected_tower.range)
	if _selected_tower.get("crit_chance") != null and _selected_tower.crit_chance > 0:
		lines.append("Critique : %.0f%%" % (_selected_tower.crit_chance * 100))
	if _selected_tower.get("slow_amount") != null and _selected_tower.slow_amount > 0:
		lines.append("Ralenti : %.0f%%" % (_selected_tower.slow_amount * 100))
	if _selected_tower.get("slow_factor") != null:
		lines.append("Facteur : %.0f%%" % (_selected_tower.slow_factor * 100))
	if _selected_tower.get("aoe_radius") != null:
		lines.append("Rayon AoE : %.0f" % _selected_tower.aoe_radius)
	if _selected_tower.get("damage_bonus") != null:
		lines.append("Bonus : +%d" % _selected_tower.damage_bonus)
	if _selected_tower.get("bounce_count") != null and _selected_tower.bounce_count > 0:
		lines.append("↺ Rebonds : %d" % _selected_tower.bounce_count)
	if _selected_tower.get("extra_shots") != null and _selected_tower.extra_shots > 0:
		lines.append("⁕ Tirs : +%d" % _selected_tower.extra_shots)
	if _selected_tower.get("burn_duration") != null and _selected_tower.burn_duration > 0:
		lines.append("✺ Brûlure : %.0fs" % _selected_tower.burn_duration)
	if _selected_tower.get("chain_count") != null and _selected_tower.chain_count > 0:
		lines.append("⚡ Chaînes : %d" % _selected_tower.chain_count)
	_stats_label.text = "\n".join(lines)

func _refresh_sockets() -> void:
	for c in _sockets_container.get_children():
		c.queue_free()
	if not _selected_tower or not is_instance_valid(_selected_tower):
		return
	var tower_id = _selected_tower.get_instance_id()
	var sockets = GemManager.tower_sockets.get(tower_id, [null, null, null])
	for i in range(GemManager.MAX_SOCKETS):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(48, 48)
		var gem: GemResource = sockets[i] if i < sockets.size() else null
		_style_socket_btn(btn, gem)
		if gem:
			btn.text = "%s\n%s" % [GemResource.ICONS.get(gem.gem_type, "?"), TIER_LABELS[gem.tier]]
			btn.add_theme_font_size_override("font_size", 14)
			btn.tooltip_text = gem.display_name
			btn.pressed.connect(_on_socket_clicked.bind(i, gem))
		else:
			btn.text = "○"
			btn.add_theme_font_size_override("font_size", 14)
			btn.tooltip_text = "Emplacement vide"
		_sockets_container.add_child(btn)

func _refresh_inventory() -> void:
	for c in _inv_container.get_children():
		c.queue_free()
	if GemManager.inventory.is_empty():
		var lbl := Label.new()
		lbl.text = "— vide —"
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", C_SHADOW_GRAY)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_inv_container.add_child(lbl)
		return
	for gem in GemManager.inventory:
		_inv_container.add_child(_make_gem_button(gem))

func _make_gem_button(gem: GemResource) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(48, 48)
	btn.text = "%s\n%s" % [GemResource.ICONS.get(gem.gem_type, "?"), TIER_LABELS[gem.tier]]
	btn.add_theme_font_size_override("font_size", 14)
	var is_selected := (gem == _selected_gem)
	_style_inv_btn(btn, gem, is_selected)
	var val_str := ("+%.0f %s" % [gem.stat_value, gem.stat_key]) if gem.stat_value >= 1 \
		else ("+%.0f%% %s" % [gem.stat_value * 100, gem.stat_key])
	btn.tooltip_text = "%s\n%s" % [gem.display_name, val_str]
	btn.button_down.connect(_on_gem_button_down.bind(gem))
	return btn

func _refresh_combine_btn() -> void:
	if _selected_gem == null or _selected_gem.tier >= 3:
		_combine_btn.disabled = true
		_combine_btn.text = "⟳ Fusionner"
		return
	var matches := GemManager.find_matches(_selected_gem)
	_combine_btn.disabled = matches.is_empty()
	if not _combine_btn.disabled:
		_combine_btn.text = "⟳ → %s" % GemResource.GemTier.keys()[_selected_gem.tier].capitalize()

func _refresh_unsocket_btn() -> void:
	_unsocket_btn.disabled = (_selected_gem == null or not _is_gem_socketed(_selected_gem))

func _is_gem_socketed(gem: GemResource) -> bool:
	if not _selected_tower or not is_instance_valid(_selected_tower):
		return false
	var tower_id = _selected_tower.get_instance_id()
	var sockets = GemManager.tower_sockets.get(tower_id, [null, null, null])
	return gem in sockets

# ─── Handlers ────────────────────────────────────────────────────────────────
var _selected_socket_idx: int = -1

func _on_socket_clicked(slot: int, gem: GemResource) -> void:
	_selected_gem = gem
	_selected_socket_idx = slot
	var val_str := ("+%.0f %s" % [gem.stat_value, gem.stat_key]) if gem.stat_value >= 1 \
		else ("+%.0f%% %s" % [gem.stat_value * 100, gem.stat_key])
	_selected_label.text = "%s\n%s" % [gem.display_name, val_str]
	_refresh_unsocket_btn()
	_refresh_inventory()

func _on_unsocket_pressed() -> void:
	if not _selected_tower or _selected_socket_idx < 0:
		return
	var tower_id = _selected_tower.get_instance_id()
	GemManager.unsocket_gem(tower_id, _selected_socket_idx)
	GemManager.apply_to_tower(_selected_tower)
	_status_label.text = "Relique retirée"
	_selected_gem = null
	_selected_socket_idx = -1
	_selected_label.text = ""
	_refresh()

func _on_gem_button_down(gem: GemResource) -> void:
	_drag_gem = gem
	_drag_pending = true
	_drag_start_pos = get_viewport().get_mouse_position()

func _on_gem_clicked(gem: GemResource) -> void:
	if _selected_gem == gem:
		_selected_gem = null
		_selected_socket_idx = -1
		_selected_label.text = ""
	else:
		_selected_gem = gem
		_selected_socket_idx = -1
		var val_str := ("+%.0f %s" % [gem.stat_value, gem.stat_key]) if gem.stat_value >= 1 \
			else ("+%.0f%% %s" % [gem.stat_value * 100, gem.stat_key])
		_selected_label.text = "%s\n%s" % [gem.display_name, val_str]
	_refresh_combine_btn()
	_refresh_unsocket_btn()
	_refresh_inventory()

func _on_combine_pressed() -> void:
	if _selected_gem == null:
		return
	var matches := GemManager.find_matches(_selected_gem)
	if matches.is_empty():
		return
	var result := GemManager.combine(_selected_gem, matches[0])
	if result:
		_status_label.text = "→ %s !" % result.display_name
		_selected_gem = result
	_refresh()

## Appelé par le HUD pour toggler la visibilité (legacy compat)
func show_screen() -> void:
	_panel.visible = !_panel.visible
	if _panel.visible:
		_refresh()

func hide_screen() -> void:
	_close()
