extends Node2D

var unlock_wave: int = 1
var _locked: bool = false
var _bg: ColorRect
var _label: Label

func _ready() -> void:
	add_to_group("portals")
	_add_label()

func setup(p_unlock_wave: int) -> void:
	unlock_wave = p_unlock_wave
	if unlock_wave > 1:
		set_locked(true)

func set_locked(locked: bool) -> void:
	_locked = locked
	if locked:
		modulate = Color(0.5, 0.5, 0.5, 0.5)
		_label.text = "Vague %d" % unlock_wave
		_bg.color = Color(0.4, 0.4, 0.4, 0.7)
	else:
		modulate = Color.WHITE
		_label.text = "SPAWN"
		_bg.color = Color(0.9, 0.2, 0.2, 0.7)

func _add_label() -> void:
	_bg = ColorRect.new()
	_bg.color = Color(0.9, 0.2, 0.2, 0.7)
	_bg.size = Vector2(50, 20)
	_bg.position = Vector2(-25, -30)
	add_child(_bg)

	_label = Label.new()
	_label.text = "SPAWN"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.position = Vector2(-25, -32)
	_label.size = Vector2(50, 20)
	_label.add_theme_font_size_override("font_size", 10)
	_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(_label)
