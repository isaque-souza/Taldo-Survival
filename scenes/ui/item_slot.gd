extends Panel

# Um quadradinho do inventário: desenha o ícone do item e a quantidade.
# item = "" deixa o slot vazio.

const TAMANHO = Vector2(72, 72)

var item: String = ""
var quantidade: int = 0  # 0 = não mostra número (ferramentas)

func _init():
	custom_minimum_size = TAMANHO
	mouse_filter = Control.MOUSE_FILTER_PASS  # para o tooltip aparecer

func configurar(novo_item: String, nova_quantidade: int, nome: String):
	item = novo_item
	quantidade = nova_quantidade
	tooltip_text = nome
	queue_redraw()

func _draw():
	if item == "":
		return
	var c = size / 2.0 - Vector2(0, 4)  # centro do ícone, um pouco para cima
	match item:
		"madeira": _tora(c)
		"pedra": _pedra(c, Color("#777F82"), Color("#AEB7B6"), false)
		"minerio": _pedra(c, Color("#55595C"), Color("#7C8285"), true)
		"machado_pedra": _machado(c)
		"picareta": _picareta(c)
		"espada_pedra": _espada(c)
		"gosma": _gosma(c)
		"barra_ferro": _barra(c)
		"tabua": _tabua(c)

	if quantidade > 0:
		var fonte = ThemeDB.fallback_font
		var texto = str(quantidade)
		var largura = fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		var pos = Vector2(size.x - largura - 6, size.y - 6)
		draw_string_outline(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color.BLACK)
		draw_string(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)

# --- Ícones (desenhados em código, como o resto do jogo) ---

func _barra(c: Vector2):
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-20, 8), c + Vector2(-12, -6), c + Vector2(20, -6), c + Vector2(14, 8),
	]), Color("#6F7478"))
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-12, -6), c + Vector2(-6, -12), c + Vector2(24, -12), c + Vector2(20, -6),
	]), Color("#B4BABD"))
	draw_line(c + Vector2(-8, 1), c + Vector2(12, 1), Color("#8E9498"), 2.0)

func _tabua(c: Vector2):
	# Duas tábuas empilhadas
	for dy in [4, -6]:
		draw_rect(Rect2(c + Vector2(-22, dy - 4), Vector2(44, 9)), Color("#D2A36A"))
		draw_line(c + Vector2(-22, dy + 5), c + Vector2(22, dy + 5), Color("#9C7040"), 2.0)
		draw_line(c + Vector2(-12, dy), c + Vector2(8, dy), Color("#B88A55"), 1.0)

func _tora(c: Vector2):
	draw_rect(Rect2(c + Vector2(-20, -9), Vector2(34, 18)), Color("#795333"))
	draw_line(c + Vector2(-20, -3), c + Vector2(12, -3), Color("#5C3A20"), 2.0)
	draw_line(c + Vector2(-20, 4), c + Vector2(12, 4), Color("#5C3A20"), 2.0)
	draw_circle(c + Vector2(14, 0), 9, Color("#C9A26B"))
	draw_arc(c + Vector2(14, 0), 5, 0, TAU, 16, Color("#8A6238"), 1.5)

func _pedra(c: Vector2, cor: Color, luz: Color, com_minerio: bool):
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-18, 6), c + Vector2(-11, -12), c + Vector2(4, -16),
		c + Vector2(18, -6), c + Vector2(16, 10), c + Vector2(-8, 14),
	]), cor)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-10, 0), c + Vector2(-8, -10), c + Vector2(3, -13), c + Vector2(6, -5),
	]), luz)
	if com_minerio:
		for p in [Vector2(-6, 4), Vector2(7, -6), Vector2(9, 6)]:
			draw_circle(c + p, 3.5, Color("#C8752E"))
			draw_circle(c + p + Vector2(-1, -1), 1.5, Color("#F2B35E"))

func _machado(c: Vector2):
	draw_line(c + Vector2(-12, 16), c + Vector2(10, -14), Color("#8A6238"), 4.0)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(4, -18), c + Vector2(18, -12), c + Vector2(14, 0), c + Vector2(4, -8),
	]), Color("#8A8F92"))

func _espada(c: Vector2):
	draw_line(c + Vector2(-14, 14), c + Vector2(-6, 6), Color("#8A6238"), 5.0)
	draw_line(c + Vector2(-12, 2), c + Vector2(-2, 12), Color("#5C3A20"), 4.0)
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(-8, 4), c + Vector2(14, -18), c + Vector2(18, -18), c + Vector2(18, -14), c + Vector2(-4, 8),
	]), Color("#9AA0A3"))

func _gosma(c: Vector2):
	draw_set_transform(c + Vector2(0, 6), 0, Vector2(1.4, 1))
	draw_circle(Vector2.ZERO, 11, Color("#5FBF4A"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(c + Vector2(-6, 2), 3, Color(1, 1, 1, 0.5))

func _picareta(c: Vector2):
	draw_line(c + Vector2(-10, 16), c + Vector2(6, -10), Color("#8A6238"), 4.0)
	draw_polyline(PackedVector2Array([
		c + Vector2(-14, -8), c + Vector2(-4, -16), c + Vector2(8, -16), c + Vector2(18, -6),
	]), Color("#8A8F92"), 5.0)
