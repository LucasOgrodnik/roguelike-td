## GemDropHighlight.gd
## Cercle lumineux affiché sur une tour quand on survole avec une gemme en drag.
extends Node2D

func _draw() -> void:
	draw_arc(Vector2.ZERO, 22.0, 0, TAU, 32, Color(0.784, 0.573, 0.165, 0.85), 2.5, true)
	draw_arc(Vector2.ZERO, 26.0, 0, TAU, 32, Color(0.784, 0.573, 0.165, 0.30), 1.5, true)
