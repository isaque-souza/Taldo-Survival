extends Node

# Empresas do jogador (autoload Empresas). Cada empresa é uma entrada do
# catálogo EMPRESAS: o funcionário pega `entrada` do estoque, transforma em
# `saida` e vende para o caixa. Empresa nova (mineradora, ferraria) só precisa
# de uma entrada nova aqui, uma construção em Status.CONSTRUCOES e uma cena.
#
# Funcionários trabalham das 8:00 às 17:00. O salário é pago no começo de cada
# dia (do caixa e, se faltar, do seu bolso); sem dinheiro, eles vão embora.
#
# Melhorias são compradas no menu da empresa. O efeito fica em dados:
#   "producao": multiplica o que cada funcionário produz por hora
#   "vagas": funcionários a mais que a empresa comporta
#   "compra_entrada": sem estoque, o funcionário compra a entrada com o caixa

const HORA_ENTRADA = 8 * 60
const HORA_SAIDA = 17 * 60

const EMPRESAS = {
	"serraria": {
		"nome": "Serraria",
		"entrada": "madeira",
		"saida": "tabua",
		# 2 tábuas/h × 9h = 18 tábuas = $216/dia por funcionário, se tiver madeira
		"por_hora": 2.0,
		"salario": 40,
		"energia_na_mao": 3.0,  # serrar 1 madeira você mesmo
		# A loja paga $4 pela madeira; o fornecedor cobra $5. Comprando, cada
		# tábua ($12) ainda rende $7: menos que abastecer você mesmo, mas sem parar.
		"preco_entrada": 5,
		"melhorias": {
			"fornecedor": {
				"nome": "Fornecedor de madeira", "preco": 500,
				"descricao": "Sem madeira no estoque, o funcionário compra com o caixa ($5 cada)",
				"efeito": {"compra_entrada": true},
			},
			"galpao": {
				"nome": "Galpão maior", "preco": 600,
				"descricao": "Cabe mais um funcionário",
				"efeito": {"vagas": 1},
			},
			"segunda_serra": {
				"nome": "Segunda serra", "preco": 800,
				"descricao": "Cada funcionário serra o dobro por hora",
				"efeito": {"producao": 2.0},
			},
		},
	},
}

# Estado de cada empresa: id -> {estoque, caixa, funcionarios, melhorias,
# feitos_hoje, progresso, avisou_falta}. Só os quatro primeiros vão para o save.
var empresas: Dictionary = {}

func _ready():
	reiniciar()

func _estado_novo() -> Dictionary:
	return {"estoque": 0, "caixa": 0, "funcionarios": 0, "melhorias": [],
		"feitos_hoje": 0, "progresso": 0.0, "avisou_falta": false}

func estado(id: String) -> Dictionary:
	return empresas[id]

func info(id: String) -> Dictionary:
	return EMPRESAS[id]

# --- Melhorias ---

func tem_melhoria(id: String, melhoria: String) -> bool:
	return melhoria in empresas[id].melhorias

func comprar_melhoria(id: String, melhoria: String) -> bool:
	if tem_melhoria(id, melhoria):
		return false
	if not Status.gastar_dinheiro(EMPRESAS[id].melhorias[melhoria].preco):
		return false
	empresas[id].melhorias.append(melhoria)
	return true

# Soma ou multiplica o efeito de todas as melhorias compradas
func _efeito(id: String, chave: String, padrao):
	var valor = padrao
	for m in empresas[id].melhorias:
		var efeito = EMPRESAS[id].melhorias[m].efeito
		if not efeito.has(chave):
			continue
		match typeof(padrao):
			TYPE_FLOAT: valor *= efeito[chave]
			TYPE_INT: valor += efeito[chave]
			TYPE_BOOL: valor = valor or efeito[chave]
	return valor

func vagas(id: String) -> int:
	return 1 + _efeito(id, "vagas", 0)

func producao_por_hora(id: String) -> float:
	return EMPRESAS[id].por_hora * _efeito(id, "producao", 1.0) * empresas[id].funcionarios

func compra_entrada(id: String) -> bool:
	return _efeito(id, "compra_entrada", false)

func salarios(id: String) -> int:
	return EMPRESAS[id].salario * empresas[id].funcionarios

# --- Ações do jogador (menu da empresa) ---

# Transforma 1 entrada do inventário em 1 saída, gastando energia
func produzir_na_mao(id: String) -> bool:
	var e = EMPRESAS[id]
	if Status.recursos.get(e.entrada, 0) < 1:
		Status.avisar("Sem %s" % Status.nome_recurso(e.entrada).to_lower())
		return false
	if Status.espaco(e.saida) == 0:
		Status.avisar("Mochila cheia de %s" % Status.nome_recurso(e.saida).to_lower())
		return false
	if not Status.gastar_energia(e.energia_na_mao):
		Status.avisar("Cansado demais!")
		return false
	Status.recursos[e.entrada] -= 1
	Status.adicionar_recurso(e.saida, 1)
	return true

# Deixa toda a entrada do inventário no estoque
func depositar(id: String) -> int:
	var tipo = EMPRESAS[id].entrada
	var qtd = Status.recursos.get(tipo, 0)
	Status.recursos[tipo] = 0
	empresas[id].estoque += qtd
	empresas[id].avisou_falta = false
	return qtd

# Pega de volta o estoque, o quanto couber na mochila
func retirar(id: String) -> int:
	var qtd = Status.adicionar_recurso(EMPRESAS[id].entrada, empresas[id].estoque)
	empresas[id].estoque -= qtd
	return qtd

func recolher_caixa(id: String) -> int:
	var qtd = maxi(empresas[id].caixa - troco(id), 0)
	empresas[id].caixa -= qtd
	Status.dinheiro += qtd
	return qtd

# Com fornecedor, recolher deixa um pouco no caixa: a compra sai dele e, zerado,
# a empresa pararia até você abastecer. 4 compras bastam para recomeçar, porque
# cada unidade vendida já repõe mais do que custou (tábua $12, madeira $5).
func troco(id: String) -> int:
	return EMPRESAS[id].get("preco_entrada", 0) * 4 if compra_entrada(id) else 0

# Contrata pagando o primeiro dia na hora
func contratar(id: String) -> bool:
	var est = empresas[id]
	if est.funcionarios >= vagas(id) or not Status.gastar_dinheiro(EMPRESAS[id].salario):
		return false
	est.funcionarios += 1
	return true

func demitir(id: String):
	var est = empresas[id]
	est.funcionarios = max(est.funcionarios - 1, 0)
	if est.funcionarios == 0:
		est.progresso = 0.0

func trabalhando(id: String) -> bool:
	return empresas[id].funcionarios > 0 and Status.hora >= HORA_ENTRADA and Status.hora < HORA_SAIDA

# --- Produção ---

# O relógio andou de `de` até `ate` (minutos): na parte que cai no horário de
# trabalho, cada empresa produz conforme producao_por_hora enquanto houver
# entrada (ou caixa para comprar), e vende cada unidade para o caixa.
# Funciona igual andando aos poucos (_process) ou pulando horas (cochilo).
func trabalhar(de: float, ate: float):
	var minutos = min(ate, HORA_SAIDA) - max(de, HORA_ENTRADA)
	if minutos <= 0.0:
		return
	for id in empresas:
		_produzir(id, minutos)

func _produzir(id: String, minutos: float):
	var est = empresas[id]
	var e = EMPRESAS[id]
	if est.funcionarios == 0:
		return
	est.progresso += producao_por_hora(id) * minutos / 60.0
	while est.progresso >= 1.0:
		if est.estoque == 0 and not _comprar_entrada(id):
			est.progresso = 0.0  # parado não acumula: sem isso, ao abastecer sairia tudo de uma vez
			if not est.avisou_falta:
				est.avisou_falta = true
				Status.avisar("%s: acabou %s do estoque" % [e.nome, Status.nome_recurso(e.entrada).to_lower()])
			return
		est.progresso -= 1.0
		est.estoque -= 1
		est.caixa += Status.PRECOS_VENDA[e.saida]
		est.feitos_hoje += 1

func _comprar_entrada(id: String) -> bool:
	var est = empresas[id]
	var preco = EMPRESAS[id].get("preco_entrada", 0)
	if not compra_entrada(id) or est.caixa < preco:
		return false
	est.caixa -= preco
	est.estoque += 1
	return true

# Novo dia: resumo de ontem e salários de hoje (caixa primeiro, depois o bolso).
# Sem dinheiro para todos, vão embora até sobrar quem dá para pagar.
func _pagar(id: String):
	var est = empresas[id]
	var e = EMPRESAS[id]
	if est.feitos_hoje > 0:
		Status.avisar("%s: ontem foram %d %s (+$%d no caixa)" % [e.nome, est.feitos_hoje,
			Status.nome_recurso(e.saida).to_lower(), est.feitos_hoje * Status.PRECOS_VENDA[e.saida]])
	est.feitos_hoje = 0
	est.progresso = 0.0
	est.avisou_falta = false
	var saiu = false
	while est.funcionarios > 0 and est.caixa + Status.dinheiro < salarios(id):
		demitir(id)
		saiu = true
	if saiu:
		Status.avisar("%s: sem dinheiro para o salário, funcionário foi embora" % e.nome)
	var total = salarios(id)
	# Paga do caixa sem mexer no troco do fornecedor (se o bolso cobrir o resto)
	var do_caixa = mini(est.caixa, total)
	if Status.dinheiro >= total - mini(maxi(est.caixa - troco(id), 0), total):
		do_caixa = mini(maxi(est.caixa - troco(id), 0), total)
	est.caixa -= do_caixa
	Status.dinheiro -= total - do_caixa

# --- Ciclo do jogo (quem chama é o Status) ---

func novo_dia():
	for id in empresas:
		_pagar(id)

func reiniciar():
	empresas.clear()
	for id in EMPRESAS:
		empresas[id] = _estado_novo()

func salvar_em(dados: Dictionary):
	var salvo = {}
	for id in empresas:
		var est = empresas[id]
		salvo[id] = {"estoque": est.estoque, "caixa": est.caixa,
			"funcionarios": est.funcionarios, "melhorias": est.melhorias}
	dados.empresas = salvo

func carregar_de(dados: Dictionary):
	reiniciar()
	var salvo = dados.get("empresas", {})
	for id in salvo:
		if not EMPRESAS.has(id) or typeof(salvo[id]) != TYPE_DICTIONARY:
			continue
		var est = empresas[id]
		est.estoque = int(salvo[id].get("estoque", 0))
		est.caixa = int(salvo[id].get("caixa", 0))
		est.funcionarios = int(salvo[id].get("funcionarios", 0))
		for m in salvo[id].get("melhorias", []):
			if EMPRESAS[id].melhorias.has(m):
				est.melhorias.append(m)
		est.funcionarios = clampi(est.funcionarios, 0, vagas(id))
