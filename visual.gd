
extends Node2D

func _draw():
	# Mochila
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-12, -1),
			Vector2(12, -1),
			Vector2(13, 13),
			Vector2(-13, 13)
		]),
		Color("#795333")
	)

	# Pernas
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-10, 7),
			Vector2(-2, 7),
			Vector2(-3, 19),
			Vector2(-10, 19)
		]),
		Color("#344C40")
	)

	draw_colored_polygon(
		PackedVector2Array([
			Vector2(2, 7),
			Vector2(10, 7),
			Vector2(10, 19),
			Vector2(3, 19)
		]),
		Color("#344C40")
	)

	# Botas
	draw_circle(Vector2(-7, 18), 5, Color("#49352C"))
	draw_circle(Vector2(7, 18), 5, Color("#49352C"))

	# Corpo e jaqueta
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-12, -7),
			Vector2(12, -7),
			Vector2(13, 9),
			Vector2(-13, 9)
		]),
		Color("#477B50")
	)

	# Cabeça
	draw_circle(
		Vector2(0, -16),
		11,
		Color("#D9A77F")
	)

	# Cabelo
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(-10, -17),
			Vector2(-8, -27),
			Vector2(5, -28),
			Vector2(11, -20),
			Vector2(8, -15),
			Vector2(-8, -15)
		]),
		Color("#573A2D")
	)

	# Rosto
	draw_circle(Vector2(-4, -17), 1.2, Color.BLACK)
	draw_circle(Vector2(4, -17), 1.2, Color.BLACK)
