extends ResourceNode

# Veio de minério: pedra escura com pontos alaranjados. Só sai com picareta
# (exige_ferramenta na cena).

func _draw():
	# Sombra
	draw_colored_polygon(PackedVector2Array([
		Vector2(-24, 0), Vector2(-15, -8), Vector2(14, -8),
		Vector2(26, 0), Vector2(15, 11), Vector2(-16, 11),
	]), Color("#3A3F3B"))

	# Corpo, mais escuro que a pedra comum
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25, -6), Vector2(-15, -27), Vector2(6, -32),
		Vector2(25, -14), Vector2(22, 9), Vector2(-11, 16), Vector2(-27, 5),
	]), Color("#55595C"))

	# Iluminação
	draw_colored_polygon(PackedVector2Array([
		Vector2(-15, -9), Vector2(-12, -23), Vector2(5, -29),
		Vector2(10, -15), Vector2(-3, -6),
	]), Color("#7C8285"))

	# Pontos de minério
	for p in [Vector2(-12, -14), Vector2(8, -20), Vector2(14, -2), Vector2(-4, 4), Vector2(-18, -1)]:
		draw_circle(p, 3.5, Color("#C8752E"))
		draw_circle(p + Vector2(-1, -1), 1.5, Color("#F2B35E"))
