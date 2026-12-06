extends StaticBody2D

# Escola de Ofícios: F perto da porta abre o menu de conhecimentos

@onready var menu = $SchoolMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	# Sombra
	draw_rect(Rect2(-52, -4, 104, 12), Color("#3F5A30"))

	# Paredes
	draw_rect(Rect2(-48, -60, 96, 60), Color("#C9B48A"))

	# Telhado
	draw_colored_polygon(PackedVector2Array([
		Vector2(-58, -58), Vector2(58, -58), Vector2(0, -96),
	]), Color("#8E3B2E"))

	# Porta
	draw_rect(Rect2(-10, -30, 20, 30), Color("#6E4628"))
	draw_circle(Vector2(5, -15), 2, Color("#E8D9A8"))

	# Janelas
	draw_rect(Rect2(-38, -44, 18, 14), Color("#9CC3D5"))
	draw_rect(Rect2(20, -44, 18, 14), Color("#9CC3D5"))

	# Placa
	draw_rect(Rect2(-34, -76, 68, 16), Color("#E8D9A8"))
	draw_string(ThemeDB.fallback_font, Vector2(-29, -63), "ESCOLA",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#6E4628"))
