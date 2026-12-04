
extends StaticBody2D

func _draw():
	# Sombra
	draw_circle(
		Vector2(0, -2),
		22,
		Color("#315C36")
	)

	# Folhagem principal
	draw_circle(
		Vector2(0, -15),
		20,
		Color("#286B3D")
	)

	# Folhas laterais
	draw_circle(
		Vector2(-13, -13),
		13,
		Color("#39834A")
	)

	draw_circle(
		Vector2(13, -13),
		13,
		Color("#4B9853")
	)

	# Folhas iluminadas
	draw_circle(
		Vector2(-7, -23),
		9,
		Color("#70AD60")
	)

	draw_circle(
		Vector2(9, -22),
		8,
		Color("#5BA85B")
	)
