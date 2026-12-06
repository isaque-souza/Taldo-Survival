extends StaticBody2D

# Quadro de serviços: F perto dele abre o menu com os serviços do dia

@onready var menu = $JobBoardMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	# Sombra
	draw_rect(Rect2(-30, -4, 60, 10), Color("#3F5A30"))

	# Postes
	draw_rect(Rect2(-24, -44, 6, 46), Color("#6E4628"))
	draw_rect(Rect2(18, -44, 6, 46), Color("#6E4628"))

	# Quadro
	draw_rect(Rect2(-30, -62, 60, 36), Color("#8A5A32"))
	draw_rect(Rect2(-26, -58, 52, 28), Color("#C9A46A"))

	# Papéis presos
	draw_rect(Rect2(-22, -55, 14, 16), Color("#F2EAD3"))
	draw_rect(Rect2(-5, -56, 12, 14), Color("#F2EAD3"))
	draw_rect(Rect2(10, -54, 12, 18), Color("#F2EAD3"))
	draw_circle(Vector2(-15, -54), 1.5, Color("#B03A2E"))
	draw_circle(Vector2(1, -55), 1.5, Color("#B03A2E"))
	draw_circle(Vector2(16, -53), 1.5, Color("#B03A2E"))
