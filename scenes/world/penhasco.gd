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

func _draw():
	var r = Rect2(-tamanho / 2.0, tamanho)
	draw_rect(r, Color("#5E5A52"))
	draw_rect(r.grow(-8), Color("#76705F"))
	# Faixas de pedra a cada 48px, alternando o tom
	var vertical = tamanho.y >= tamanho.x
	var comprimento = tamanho.y if vertical else tamanho.x
	var passos = int(comprimento / 48.0)
	for i in passos:
		if i % 2 == 0:
			continue
		var faixa: Rect2
		if vertical:
			faixa = Rect2(r.position.x + 8, r.position.y + i * 48, tamanho.x - 16, 48)
		else:
			faixa = Rect2(r.position.x + i * 48, r.position.y + 8, 48, tamanho.y - 16)
		draw_rect(faixa, Color("#6A6556"))
	draw_rect(r, Color("#3E3B35"), false, 3.0)
