extends StaticBody2D

# Mesa de trabalho: construída pelo jogador no modo construção (tecla B).
# Fabricar ferramentas nela é o próximo passo da v0.3.

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	Status.avisar("Mesa de trabalho: fabricar ferramentas vem em breve")

func _draw():
	# Sombra
	draw_rect(Rect2(-24, -4, 48, 8), Color("#3F5A30"))

	# Pernas
	draw_rect(Rect2(-20, -20, 5, 20), Color("#6E4628"))
	draw_rect(Rect2(15, -20, 5, 20), Color("#6E4628"))

	# Tampo
	draw_rect(Rect2(-24, -28, 48, 10), Color("#B07A48"))
	draw_line(Vector2(-24, -18), Vector2(24, -18), Color("#6E4628"), 2.0)

	# Ferramentas em cima: martelo e serrote
	draw_rect(Rect2(-16, -33, 12, 3), Color("#8A8A8A"))
	draw_rect(Rect2(-11, -36, 3, 4), Color("#5C3A20"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(4, -29), Vector2(18, -29), Vector2(18, -34),
	]), Color("#B8B8B8"))
