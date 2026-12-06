extends StaticBody2D

# Caixa de correio de um destino de entrega. F nela entrega o pacote, se a
# entrega ativa for para cá.

@export var destino: String = ""

func _ready():
	add_to_group("interactables")
	add_to_group("caixas_correio")

func can_interact() -> bool:
	return true

func interact():
	if not Status.entregar_pacote(destino):
		Status.avisar(Status.NOMES_DESTINOS.get(destino, destino) + ": nada para entregar aqui")

func _draw():
	draw_rect(Rect2(-14, -2, 28, 8), Color("#3F5A30"))  # sombra
	draw_rect(Rect2(-3, -30, 6, 32), Color("#6E4628"))  # poste
	draw_rect(Rect2(-14, -46, 28, 18), Color("#2F5D8A"))  # caixa
	draw_rect(Rect2(-14, -46, 28, 5), Color("#3E78AD"))
	draw_rect(Rect2(10, -52, 3, 12), Color("#B03A2E"))  # bandeirinha
	draw_rect(Rect2(10, -52, 8, 5), Color("#B03A2E"))
	var nome = Status.NOMES_DESTINOS.get(destino, destino)
	draw_string(ThemeDB.fallback_font, Vector2(-40, -58), nome,
		HORIZONTAL_ALIGNMENT_CENTER, 80, 12, Color("#F2EAD3"))
