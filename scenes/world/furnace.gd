extends StaticBody2D

# Fornalha: construída no modo construção (tecla B).
# F perto dela funde minério com madeira numa barra de ferro (Status.fundir).

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	Status.fundir()

func _draw():
	# Sombra
	draw_rect(Rect2(-24, -4, 48, 8), Color("#3F5A30"))
	# Corpo de pedra
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, 0), Vector2(-18, -40), Vector2(18, -40), Vector2(22, 0),
	]), Color("#6E6A62"))
	draw_rect(Rect2(-16, -36, 32, 6), Color("#858075"))
	draw_rect(Rect2(-14, -22, 32, 5), Color("#5E5A52"))
	# Chaminé
	draw_rect(Rect2(4, -56, 10, 18), Color("#5E5A52"))
	# Boca com fogo
	draw_rect(Rect2(-10, -16, 20, 14), Color("#2B1A0C"))
	draw_circle(Vector2(0, -6), 6, Color("#E67E22"))
	draw_circle(Vector2(0, -5), 3, Color("#F7DC6F"))
