@tool
extends StaticBody2D

# Paredão de pedra que fecha as colinas. Ajuste "tamanho" no Inspector:
# a colisão e o desenho acompanham. A origem fica no centro.

@export var tamanho: Vector2 = Vector2(96, 480):
	set(valor):
		tamanho = valor
		_montar()
		queue_redraw()

func _ready():
	_montar()

func _montar():
	var shape = get_node_or_null("CollisionShape2D")
	if shape == null:
		shape = CollisionShape2D.new()
		shape.name = "CollisionShape2D"
		add_child(shape)
	var ret = RectangleShape2D.new()
	ret.size = tamanho
	shape.shape = ret

# Textura art/mundo/penhasco.png em 3×: a faixa de cima é grama, o resto
# é o paredão de terra. Repete a terra no retângulo todo e põe a grama só
# na borda de cima, para o paredão vertical não virar degraus.
const TEX = preload("res://art/mundo/penhasco.png")
const ESCALA = 3.0
const GRAMA = 7  # linhas de grama no topo da textura (a grama "escorre" até a 6)
static var _terra: ImageTexture
static var _grama: ImageTexture

func _texturas():
	if _terra:
		return
	var img = TEX.get_image()
	# Sem a coluna da borda de cada lado e sem a última linha: são contorno,
	# e repetidos virariam riscos escuros no meio do paredão
	var w = img.get_width() - 2
	_grama = ImageTexture.create_from_image(img.get_region(Rect2i(1, 0, w, GRAMA)))
	_terra = ImageTexture.create_from_image(img.get_region(Rect2i(1, GRAMA, w, img.get_height() - GRAMA - 1)))

func _draw():
	_texturas()
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var r = Rect2(-tamanho / 2.0, tamanho)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * ESCALA)
	var rr = Rect2(r.position / ESCALA, r.size / ESCALA)
	draw_texture_rect(_terra, rr, true)
	draw_texture_rect(_grama, Rect2(rr.position, Vector2(rr.size.x, GRAMA)), true)
	draw_set_transform(Vector2.ZERO)
	draw_rect(r, Color("#3E3B35"), false, 3.0)
