extends StaticBody2D

# Imobiliária: F perto da porta abre o menu de moradia
# (aluguel, dívida e comprar a casa própria)

@onready var menu = $RealtyMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	# Sombra
	draw_rect(Rect2(-48, -4, 96, 12), Color("#3F5A30"))

	# Paredes
	draw_rect(Rect2(-44, -56, 88, 56), Color("#D8CFC0"))

	# Telhado reto com beiral
	draw_rect(Rect2(-50, -64, 100, 10), Color("#4F6B4A"))

	# Porta
	draw_rect(Rect2(-10, -30, 20, 30), Color("#4A3524"))
	draw_circle(Vector2(5, -15), 2, Color("#E8D9A8"))

	# Vitrine com casinhas à venda
	draw_rect(Rect2(-38, -44, 22, 16), Color("#9CC3D5"))
	draw_rect(Rect2(16, -44, 22, 16), Color("#9CC3D5"))
	for x in [-27, 27]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 5, -33), Vector2(x + 5, -33), Vector2(x, -40),
		]), Color("#8E3B2E"))

	# Placa
	draw_rect(Rect2(-42, -82, 84, 16), Color("#E8D9A8"))
	draw_string(ThemeDB.fallback_font, Vector2(-38, -69), "IMÓVEIS",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#4F6B4A"))
