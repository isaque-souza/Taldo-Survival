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

# Folha art/ui/icones.png (8 × 2 ícones): posição de cada item nela
const ICONES = preload("res://art/ui/icones.png")
const ICONE = Vector2(18, 17)
const ESCALA = 3.0
const POSICAO = {
	"madeira": 0, "pedra": 1, "minerio": 2, "gosma": 3, "barra_ferro": 4, "tabua": 5,
	"machado_pedra": 8, "picareta": 9, "foice": 10, "espada_pedra": 11, "carroca": 12,
}

# Recorte de um ícone da folha (também usado pelo HUD)
static func icone(indice: int) -> AtlasTexture:
	var t = AtlasTexture.new()
	t.atlas = ICONES
	t.region = Rect2(Vector2(indice % 8, indice / 8) * ICONE, ICONE)
	return t

func _draw():
	if item == "" or not item in POSICAO:
		return
	var i = POSICAO[item]
	var tam = ICONE * ESCALA
	var c = size / 2.0 - Vector2(0, 4)  # um pouco para cima, abre espaço para o número
	draw_texture_rect_region(ICONES, Rect2(c - tam / 2, tam),
		Rect2(Vector2(i % 8, i / 8) * ICONE, ICONE))

	if quantidade > 0:
		var fonte = ThemeDB.fallback_font
		var texto = str(quantidade)
		var largura = fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		var pos = Vector2(size.x - largura - 6, size.y - 6)
		draw_string_outline(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 4, Color.BLACK)
		draw_string(fonte, pos, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
