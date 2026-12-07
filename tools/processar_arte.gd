extends SceneTree

# Converte arte gerada por IA (imagem grande, "pixels" de ~10–40 px, fundo
# branco ou xadrez pintado) em pixel art de verdade para o jogo:
#   1. tira o fundo: pinta de transparente tudo o que é claro e sem cor
#      e está ligado à borda da imagem (o contorno escuro segura o desenho);
#   2. corta a folha numa grade de quadros (colunas × linhas);
#   3. reduz cada quadro dividindo pelo tamanho do "pixel" da imagem,
#      pegando a cor que mais aparece no miolo de cada bloco.
# Todos os quadros saem com o mesmo tamanho e a mesma posição relativa
# (a união do conteúdo de todos), para a animação não tremer.
#
# Uso (veja a lista ITENS no fim):
#   ORIGEM=~/Downloads Godot --headless --path . -s tools/processar_arte.gd
#   SO=slime  → processa só os itens cujo destino contém "slime"

const LIMIAR_SATURACAO = 0.16
const LIMIAR_CLARO = 0.70

func _init():
	var origem = OS.get_environment("ORIGEM")
	var so = OS.get_environment("SO")
	for item in ITENS:
		if so != "" and not so in item.destino:
			continue
		_processar(origem.path_join(item.arquivo), item)
	quit()

var _so_alfa := false  # imagem já veio com fundo transparente: não mexe nos claros

func _processar(caminho: String, item: Dictionary):
	var img = Image.load_from_file(caminho)
	if img == null:
		push_error("Não abriu: " + caminho)
		return
	img.convert(Image.FORMAT_RGBA8)
	_so_alfa = img.get_pixel(0, 0).a < 0.5
	if not item.get("manter_fundo", false):  # cenário: o céu claro não é fundo
		_tirar_fundo(img)
	if item.get("brancos_presos", false):
		_tirar_brancos_presos(img)

	# Células: a grade cols × linhas da folha inteira, ou "regioes"
	# ([x, y, w, h] cada) quando a imagem tem vários itens soltos
	var celulas: Array[Rect2i] = []
	var cols: int
	var linhas: int
	if item.has("regioes"):
		for r in item.regioes:
			celulas.append(Rect2i(r[0], r[1], r[2], r[3]))
		cols = celulas.size()
		linhas = 1
	else:
		cols = item.cols
		linhas = item.linhas
		var cel = Vector2(img.get_width() / float(cols), img.get_height() / float(linhas))
		for l in linhas:
			for c in cols:
				celulas.append(Rect2i(int(c * cel.x), int(l * cel.y), int(cel.x), int(cel.y)))

	# Conteúdo de cada célula, relativo ao canto dela
	var conteudos: Array[Rect2] = []
	var uniao := Rect2()
	var maior := Vector2.ZERO
	for cel in celulas:
		var r = _conteudo(img, cel)
		r.position -= Vector2(cel.position)
		conteudos.append(r)
		if r.size != Vector2.ZERO:
			uniao = r if uniao.size == Vector2.ZERO else uniao.merge(r)
			maior = maior.max(r.size)

	# Grade: mesma janela (a união) em todo quadro, para a animação não tremer.
	# Regiões soltas: cada item centrado embaixo num quadro do tamanho do maior.
	var p: float = item.pixel
	var janela = uniao.size if not item.has("regioes") else maior
	var quadro = Vector2i(ceili(janela.x / p), ceili(janela.y / p))
	var saida = Image.create(quadro.x * cols, quadro.y * linhas, false, Image.FORMAT_RGBA8)
	for i in celulas.size():
		var canto: Vector2
		if item.has("regioes"):
			var r = conteudos[i]
			canto = Vector2(celulas[i].position) + r.position + Vector2((r.size.x - janela.x) / 2, r.size.y - janela.y)
		else:
			canto = Vector2(celulas[i].position) + uniao.position
		var c = i % cols
		var l = i / cols
		for y in quadro.y:
			for x in quadro.x:
				saida.set_pixel(c * quadro.x + x, l * quadro.y + y, _amostra(img, canto + Vector2(x, y) * p, p))

	var destino = ProjectSettings.globalize_path("res://" + item.destino)
	DirAccess.make_dir_recursive_absolute(destino.get_base_dir())
	saida.save_png(destino)
	print("%s: quadro %dx%d, folha %dx%d" % [item.destino, quadro.x, quadro.y, saida.get_width(), saida.get_height()])

func _fundo(c: Color) -> bool:
	if _so_alfa:
		return c.a < 0.5
	return c.a < 0.5 or (c.s < LIMIAR_SATURACAO and c.v > LIMIAR_CLARO)

# Preenchimento a partir das bordas: só some o fundo ligado à borda
func _tirar_fundo(img: Image):
	var w = img.get_width()
	var h = img.get_height()
	var visto = PackedByteArray()
	visto.resize(w * h)
	var pilha: Array[int] = []
	for x in w:
		pilha.append(x)
		pilha.append((h - 1) * w + x)
	for y in h:
		pilha.append(y * w)
		pilha.append(y * w + w - 1)
	while not pilha.is_empty():
		var i = pilha.pop_back()
		if visto[i]:
			continue
		visto[i] = 1
		var x = i % w
		var y = i / w
		if not _fundo(img.get_pixel(x, y)):
			continue
		img.set_pixel(x, y, Color(0, 0, 0, 0))
		if x > 0: pilha.append(i - 1)
		if x < w - 1: pilha.append(i + 1)
		if y > 0: pilha.append(i - w)
		if y < h - 1: pilha.append(i + w)

# Fundo branco cercado pelo desenho (entre raízes, braço e corpo...): o
# preenchimento da borda não chega lá. Some só mancha grande, para não
# apagar brilhos pequenos.
const MANCHA_MINIMA = 300

func _tirar_brancos_presos(img: Image):
	var w = img.get_width()
	var h = img.get_height()
	var visto = PackedByteArray()
	visto.resize(w * h)
	for inicio in w * h:
		if visto[inicio]:
			continue
		var c0 = img.get_pixel(inicio % w, inicio / w)
		if not (c0.a > 0.5 and _fundo(c0)):
			continue
		var mancha: Array[int] = []
		var pilha: Array[int] = [inicio]
		while not pilha.is_empty():
			var i = pilha.pop_back()
			if visto[i]:
				continue
			visto[i] = 1
			var x = i % w
			var y = i / w
			var c = img.get_pixel(x, y)
			if not (c.a > 0.5 and _fundo(c)):
				continue
			mancha.append(i)
			if x > 0: pilha.append(i - 1)
			if x < w - 1: pilha.append(i + 1)
			if y > 0: pilha.append(i - w)
			if y < h - 1: pilha.append(i + w)
		if mancha.size() >= MANCHA_MINIMA:
			for i in mancha:
				img.set_pixel(i % w, i / w, Color(0, 0, 0, 0))

func _conteudo(img: Image, r: Rect2i) -> Rect2:
	var sub = img.get_region(r)
	var u = sub.get_used_rect()
	return Rect2(Vector2(r.position + u.position), Vector2(u.size))

# Cor mais comum no miolo do bloco (metade central), ou transparente
func _amostra(img: Image, canto: Vector2, p: float) -> Color:
	var contagem = {}
	var soma = {}
	var de = canto + Vector2(p, p) * 0.25
	var ate = canto + Vector2(p, p) * 0.75
	for y in range(int(de.y), int(ate.y) + 1):
		for x in range(int(de.x), int(ate.x) + 1):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var c = img.get_pixel(x, y)
			var chave = -1 if c.a < 0.5 else (c.r8 >> 4) << 8 | (c.g8 >> 4) << 4 | (c.b8 >> 4)
			contagem[chave] = contagem.get(chave, 0) + 1
			soma[chave] = soma.get(chave, Color(0, 0, 0, 0)) + c
	var melhor = -1
	var n = 0
	for k in contagem:
		if contagem[k] > n:
			n = contagem[k]
			melhor = k
	if melhor == -1 or n == 0:
		return Color(0, 0, 0, 0)
	var media: Color = soma[melhor] / n
	media.a = 1.0
	return media

# arquivo (em ORIGEM) → destino (no projeto). pixel = tamanho do "pixel" da
# imagem grande; maior que o real reduz mais (ex.: toco, para combinar com a árvore).
const ITENS = [
	{"arquivo": "Folha de sprites do aventureiro pixelado.png", "destino": "art/player/player_walk.png", "cols": 4, "linhas": 4, "pixel": 12.7},
	{"arquivo": "Folha de Sprites do Herói Aventureiro.png", "destino": "art/player/player_acoes.png", "cols": 4, "linhas": 4, "pixel": 12.7},
	{"arquivo": "Sprites de Carpinteiro em Pixel Art.png", "destino": "art/player/funcionario.png", "cols": 2, "linhas": 1, "pixel": 39.0},
	{"arquivo": "Sprite de limo verde em quatro quadros.png", "destino": "art/mobs/slime.png", "cols": 4, "linhas": 1, "pixel": 30.0},
	{"arquivo": "Folha de Sprites da Raiz Antiga.png", "destino": "art/mobs/raiz_antiga.png", "cols": 2, "linhas": 1, "pixel": 16.0, "brancos_presos": true},
	{"arquivo": "Eclosão de Raiz em Pixel Art.png", "destino": "art/mobs/raiz_ataque.png", "cols": 3, "linhas": 1, "pixel": 25.0},
	{"arquivo": "Árvore Pixelada com Relva.png", "destino": "art/mundo/arvore.png", "cols": 1, "linhas": 1, "pixel": 40.0},
	{"arquivo": "Tronco Cortado com Relva e Aparas.png", "destino": "art/mundo/toco.png", "cols": 1, "linhas": 1, "pixel": 75.0},
	# Folha com vários itens soltos (regiões achadas pelo contorno de cada um;
	# as etiquetas de texto do ChatGPT ficam de fora)
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/mundo/arbusto.png", "pixel": 7.5, "regioes": [[40, 60, 128, 96]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/mundo/pedra.png", "pixel": 7.5, "regioes": [[236, 52, 124, 104]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/mundo/veio_minerio.png", "pixel": 7.5, "regioes": [[432, 52, 128, 104]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/mundo/mato.png", "pixel": 7.5, "regioes": [[620, 40, 130, 120], [748, 40, 112, 120]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/mundo/lapide.png", "pixel": 7.5, "regioes": [[916, 36, 140, 124]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/mundo/penhasco.png", "pixel": 7.5, "regioes": [[1112, 32, 384, 124]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/loja.png", "pixel": 7.5, "regioes": [[20, 284, 376, 334]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/escola.png", "pixel": 7.5, "regioes": [[418, 252, 364, 360]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/imobiliaria.png", "pixel": 7.5, "regioes": [[798, 340, 292, 270]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/casa.png", "pixel": 7.5, "regioes": [[1106, 236, 396, 376]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/cama.png", "pixel": 7.5, "regioes": [[30, 690, 128, 236]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/quadro.png", "pixel": 7.5, "regioes": [[196, 690, 176, 236]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/caixa_correio.png", "pixel": 7.5, "regioes": [[414, 690, 120, 236]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/mesa.png", "pixel": 7.5, "regioes": [[576, 690, 172, 236]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/fornalha.png", "pixel": 7.5, "regioes": [[770, 690, 176, 236]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/serraria.png", "pixel": 7.5, "regioes": [[956, 680, 284, 246]]},
	{"arquivo": "Folha de Sprites Pixel Art para Jogo.png", "destino": "art/predios/carroca.png", "pixel": 7.5, "regioes": [[1250, 690, 262, 236]]},
	{"arquivo": "Grelha de Ícones Pixel Art de Recursos-1.png", "destino": "art/ui/icones.png", "cols": 8, "linhas": 2, "pixel": 14.0},
	{"arquivo": "Aldeia Pixelada ao Pôr do Sol-1.png", "destino": "art/ui/fundo_titulo.png", "cols": 1, "linhas": 1, "pixel": 3.4833, "manter_fundo": true},
	{"arquivo": "Taldo Survival_ Vila ao Entardecer-5.png", "destino": "art/ui/logo.png", "pixel": 3.8125, "regioes": [[348, 632, 976, 292]]},
]
