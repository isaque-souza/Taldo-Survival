extends StaticBody2D

# Serraria: construída no modo construção (tecla B) depois de comprar a
# licença na Escola. F perto dela abre o menu: serrar na mão, deixar madeira
# no estoque, contratar o funcionário e recolher o caixa.

@onready var menu = $SawmillMenu

const TEX = preload("res://art/predios/serraria.png")
const TEX_FUNCIONARIO = preload("res://art/player/funcionario.png")
const QUADRO_FUNCIONARIO = Vector2(17, 22)

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _process(_delta):
	queue_redraw()  # o funcionário respira

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)

	# Funcionários: em pé do lado de fora do galpão, respirando (2 quadros),
	# um ao lado do outro e fora de compasso
	var tam = QUADRO_FUNCIONARIO * 2.0  # 2×, como o player
	for i in Empresas.estado("serraria").funcionarios:
		var quadro = int(Time.get_ticks_msec() / 600 + i) % 2
		draw_texture_rect_region(TEX_FUNCIONARIO, Rect2(Vector2(62 + i * 30 - tam.x / 2, 4 - tam.y), tam),
			Rect2(Vector2(quadro * QUADRO_FUNCIONARIO.x, 0), QUADRO_FUNCIONARIO))
