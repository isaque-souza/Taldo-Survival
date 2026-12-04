extends StaticBody2D

# Balcão da loja: E perto dele vende tudo e abre o menu de comida

@onready var menu = $ShopMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	var ganho = Status.vender_tudo()
	menu.open(ganho)

func _draw():
	# Sombra
	draw_rect(Rect2(-42, -4, 84, 12), Color("#3F5A30"))

	# Corpo do balcão
	draw_rect(Rect2(-40, -30, 80, 30), Color("#8A5A35"))

	# Tampo
	draw_rect(Rect2(-44, -36, 88, 8), Color("#B07A48"))

	# Tábuas da frente
	draw_line(Vector2(-13, -28), Vector2(-13, 0), Color("#6E4628"), 2.0)
	draw_line(Vector2(13, -28), Vector2(13, 0), Color("#6E4628"), 2.0)

	# Placa
	draw_rect(Rect2(-22, -62, 44, 20), Color("#E8D9A8"))
	draw_line(Vector2(-14, -42), Vector2(-14, -36), Color("#6E4628"), 2.0)
	draw_line(Vector2(14, -42), Vector2(14, -36), Color("#6E4628"), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(-17, -47), "LOJA",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#6E4628"))
