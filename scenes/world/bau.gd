extends StaticBody2D

# Baú: melhoria da casa comprada na imobiliária e construída com B.
# F perto dele abre o menu de guardar e pegar recursos (Moradia.bau).
# Desenhado em código até ganhar sprite (art/ARTE.md).

@onready var menu = $BauMenu

const MADEIRA = Color("#8B5A2B")
const MADEIRA_ESCURA = Color("#5C3A1A")
const FERRO = Color("#B0B0B0")

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	# Origem no pé: o baú fica de x -20 a 20 e sobe 28px
	draw_rect(Rect2(-20, -28, 40, 28), MADEIRA)
	draw_rect(Rect2(-20, -28, 40, 10), MADEIRA_ESCURA)  # tampa
	draw_rect(Rect2(-20, -28, 40, 28), Color.BLACK, false, 2.0)
	draw_line(Vector2(-20, -18), Vector2(20, -18), Color.BLACK, 2.0)
	draw_rect(Rect2(-4, -21, 8, 8), FERRO)  # fechadura
	draw_rect(Rect2(-14, -28, 4, 28), FERRO)  # cintas
	draw_rect(Rect2(10, -28, 4, 28), FERRO)
