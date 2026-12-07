extends StaticBody2D

# Serraria: construída no modo construção (tecla B) depois de comprar a
# licença na Escola. F perto dela abre o menu: serrar na mão, deixar madeira
# no estoque, contratar o funcionário e recolher o caixa.

@onready var menu = $SawmillMenu

const TEX_FUNCIONARIO = preload("res://art/player/funcionario.png")
const QUADRO_FUNCIONARIO = Vector2(17, 22)

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _process(_delta):
	queue_redraw()  # a lâmina gira e a pilha de toras muda com o estoque

func _draw():
	# Sombra
	draw_rect(Rect2(-40, -4, 80, 10), Color("#3F5A30"))

	# Galpão aberto: postes e telhado
	draw_rect(Rect2(-38, -56, 5, 56), Color("#6E4628"))
	draw_rect(Rect2(33, -56, 5, 56), Color("#6E4628"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-46, -54), Vector2(46, -54), Vector2(36, -70), Vector2(-36, -70),
	]), Color("#8E5A32"))
	draw_line(Vector2(-46, -54), Vector2(46, -54), Color("#5C3A20"), 2.0)

	# Bancada da serra
	draw_rect(Rect2(-26, -20, 52, 8), Color("#B07A48"))
	draw_rect(Rect2(-22, -12, 4, 12), Color("#6E4628"))
	draw_rect(Rect2(18, -12, 4, 12), Color("#6E4628"))

	# Lâmina circular (gira quando o funcionário está trabalhando)
	var centro = Vector2(0, -24)
	draw_circle(centro, 9, Color("#B8BEC1"))
	var giro = Time.get_ticks_msec() / 80.0 if Status.funcionario_trabalhando() and Status.serraria_estoque > 0 else 0.0
	for i in 6:
		var a = giro + i * TAU / 6.0
		draw_line(centro + Vector2.from_angle(a) * 4, centro + Vector2.from_angle(a) * 10, Color("#7C8285"), 2.0)
	draw_circle(centro, 2.5, Color("#5E5A52"))

	# Pilha de toras do estoque (até 3 aparecem)
	for i in mini(Status.serraria_estoque, 3):
		var p = Vector2(-30 + i * 9, -4 - (i % 2) * 6)
		draw_circle(p, 5, Color("#C9A26B"))
		draw_arc(p, 2.5, 0, TAU, 10, Color("#8A6238"), 1.0)

	# Funcionário: em pé ao lado da bancada, respirando (2 quadros)
	if Status.funcionario:
		var tam = QUADRO_FUNCIONARIO * 2.0  # 2×, como o player
		var quadro = int(Time.get_ticks_msec() / 600) % 2
		draw_texture_rect_region(TEX_FUNCIONARIO, Rect2(Vector2(30 - tam.x / 2, 2 - tam.y), tam),
			Rect2(Vector2(quadro * QUADRO_FUNCIONARIO.x, 0), QUADRO_FUNCIONARIO))
