extends Node2D

# Lote cercado na cidade. Quando o serviço "capinar_lote" é aceito,
# aparecem Servicos.MATO_TUFOS tufos de mato para cortar com a foice.

const LARGURA = 200.0
const ALTURA = 110.0
const MATO_SCRIPT = preload("res://scenes/world/mato.gd")

var _tufos: Array = []

func _ready():
	# Tufos numa grade 4 × 2, com um pouco de variação para não ficar certinho
	var rng = RandomNumberGenerator.new()
	rng.seed = 7
	for i in Servicos.MATO_TUFOS:
		var tufo = Node2D.new()
		tufo.set_script(MATO_SCRIPT)
		var col = i % 4
		var lin = i / 4
		tufo.position = Vector2(
			-LARGURA / 2 + 32 + col * 45 + rng.randf_range(-6, 6),
			-ALTURA / 2 + 38 + lin * 42 + rng.randf_range(-5, 5))
		add_child(tufo)
		_tufos.append(tufo)
	Servicos.servicos_mudaram.connect(_sincronizar)
	_sincronizar()

# Mostra os primeiros mato_restante tufos. Ao cortar um, o próprio tufo se
# esconde: aí a contagem já bate e não mexe em nada.
func _sincronizar():
	var visiveis = _tufos.filter(func(t): return t.visible).size()
	if visiveis == Servicos.mato_restante:
		return
	for i in _tufos.size():
		_tufos[i].visible = i < Servicos.mato_restante

func _draw():
	var r = Rect2(-LARGURA / 2, -ALTURA / 2, LARGURA, ALTURA)
	# Terra
	draw_rect(r, Color("#8C7350"))
	draw_rect(r.grow(-6), Color("#9C8259"))
	# Cerca: postes nos cantos e no meio de cada lado, com tábuas ligando
	var cor = Color("#6E4628")
	draw_rect(r, cor, false, 3.0)
	for x in [r.position.x, r.position.x + r.size.x / 2, r.end.x]:
		for y in [r.position.y, r.end.y]:
			draw_rect(Rect2(x - 3, y - 8, 6, 12), cor)
	for y in [r.position.y + r.size.y / 2]:
		for x in [r.position.x, r.end.x]:
			draw_rect(Rect2(x - 3, y - 8, 6, 12), cor)
	# Placa
	draw_rect(Rect2(-24, -ALTURA / 2 - 20, 48, 14), Color("#E8D9A8"))
	draw_string(ThemeDB.fallback_font, Vector2(-17, -ALTURA / 2 - 9), "LOTE",
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, cor)
