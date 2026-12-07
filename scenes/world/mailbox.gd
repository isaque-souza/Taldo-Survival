extends StaticBody2D

const TEX = preload("res://art/predios/caixa_correio.png")

# Caixa de correio de um destino de entrega. F nela entrega o pacote, se a
# entrega ativa for para cá.

@export var destino: String = ""

func _ready():
	add_to_group("interactables")
	add_to_group("caixas_correio")

func can_interact() -> bool:
	return true

func interact():
	if not Servicos.entregar_pacote(destino):
		Status.avisar(Servicos.NOMES_DESTINOS.get(destino, destino) + ": nada para entregar aqui")

func _draw():
	var r = Arte.desenhar(self, TEX, 3.0, 4.0)
	var nome = Servicos.NOMES_DESTINOS.get(destino, destino)
	draw_string(ThemeDB.fallback_font, Vector2(-40, r.position.y - 4), nome,
		HORIZONTAL_ALIGNMENT_CENTER, 80, 12, Color("#F2EAD3"))
