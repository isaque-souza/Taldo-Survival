
extends StaticBody2D

# O que este recurso dá quando coletado
@export var resource_type: String = "pedra"

func _ready():
	add_to_group("resources")

func _draw():
	# Sombra
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-20, 0),
			Vector2(-13, -8),
			Vector2(12, -8),
			Vector2(23, 0),
			Vector2(13, 10),
			Vector2(-14, 10)
		]),
		Color("#454C46")
	)

	# Corpo da pedra
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-22, -7),
			Vector2(-13, -24),
			Vector2(5, -29),
			Vector2(22, -12),
			Vector2(19, 9),
			Vector2(-10, 15),
			Vector2(-24, 5)
		]),
		Color("#777F82")
	)

	# Iluminação
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-13, -8),
			Vector2(-10, -21),
			Vector2(5, -26),
			Vector2(9, -13),
			Vector2(-2, -5)
		]),
		Color("#AEB7B6")
	)

	# Detalhe
	draw_line(
		Vector2(4, -4),
		Vector2(15, 5),
		Color("#596366"),
		3.0
	)

func collect() -> String:
	queue_free()
	return resource_type
