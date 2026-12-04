
extends StaticBody2D

func _draw():
	# Tronco
	draw_rect(
		Rect2(-7, -30, 14, 30),
		Color("#795333")
	)

	# Copa principal
	draw_circle(
		Vector2(0, -40),
		34,
		Color("#245C35")
	)

	# Folhagem iluminada
	draw_circle(
		Vector2(-12, -49),
		21,
		Color("#39834A")
	)

	draw_circle(
		Vector2(12, -45),
		20,
		Color("#4D9852")
	)

	# Detalhe de luz
	draw_circle(
		Vector2(-8, -56),
		9,
		Color("#70AD60")
	)
