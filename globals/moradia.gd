extends Node

# Moradia (autoload Moradia): aluguel da cama da cidade e casa própria.
# A cada ALUGUEL_DIAS dias, de manhã, o aluguel sai do bolso. Sem dinheiro,
# vira dívida e cada manhã de atraso soma MULTA_ATRASO. Com DIAS_ATE_DESPEJO
# manhãs de atraso, você é despejado: a cama não deixa mais dormir (só
# desmaiar às 2:00) até pagar a dívida na imobiliária. A casa própria acaba
# com o aluguel.

const ALUGUEL = 100
# Reajuste a cada cobrança ($100, $200, $300...): a renda cresce muito depois
# da primeira empresa (robô: ~$300/dia a partir do dia 10) e um aluguel fixo
# deixava de pesar. Assim a pressão acompanha e a casa própria vira a saída.
const ALUGUEL_AUMENTO = 100
const ALUGUEL_DIAS = 7
const MULTA_ATRASO = 15
const DIAS_ATE_DESPEJO = 3
const CASA_PRECO = 3000
# Em casa você dorme melhor: a noite custa menos fome
const FOME_AO_DORMIR_EM_CASA = 10.0

# Melhorias da casa, compradas na imobiliária depois que ela fica pronta
const MELHORIAS_CASA = {
	"bau": {
		"nome": "Baú", "preco": 400,
		"descricao": "Construa com B (10 madeiras). Guarda recursos sem limite
e o que está nele não se perde ao morrer",
	},
	"cama_boa": {
		"nome": "Cama boa", "preco": 1200,
		"descricao": "Cochilo recupera %d de energia (em vez de %d)
e a noite custa só %d de fome",
	},
}
# Cama boa: energia é o que mais limita o dia (o robô cochila 2×/dia), então
# o cochilo rende mais. A noite cai de 10 para 5 de fome.
const COCHILO_ENERGIA_CAMA_BOA = 50.0
const FOME_AO_DORMIR_CAMA_BOA = 5.0

# Dia do próximo aluguel, quanto está devendo, há quantas manhãs,
# se foi despejado, se comprou a casa e se ela já está construída
var aluguel_dia: int = 1 + ALUGUEL_DIAS
var aluguel_valor: int = ALUGUEL  # quanto será a próxima cobrança
var divida: int = 0
var dias_atraso: int = 0
var despejado: bool = false
var casa_comprada: bool = false
var casa_construida: bool = false
# Ids das melhorias da casa já compradas
var melhorias: Array = []
# O que está guardado no baú: tipo do recurso -> quantidade (sem limite)
var bau: Dictionary = {}

func _cobrar_aluguel():
	if casa_construida:
		return
	if divida > 0:
		dias_atraso += 1
		divida += MULTA_ATRASO
		if dias_atraso >= DIAS_ATE_DESPEJO and not despejado:
			despejado = true
			Status.avisar("Despejado! Pague $%d na imobiliária para voltar a dormir na cama" % divida)
		elif not despejado:
			Status.avisar("Aluguel atrasado: deve $%d (despejo em %d dias)" % [divida, DIAS_ATE_DESPEJO - dias_atraso])
	if Status.dia < aluguel_dia:
		return
	aluguel_dia += ALUGUEL_DIAS
	var valor = aluguel_valor
	aluguel_valor += ALUGUEL_AUMENTO
	if divida == 0 and Status.gastar_dinheiro(valor):
		Status.avisar("Aluguel pago: -$%d (o próximo será $%d)" % [valor, aluguel_valor])
		return
	divida += valor
	if dias_atraso == 0:
		Status.avisar("Sem dinheiro para o aluguel: deve $%d" % divida)

# Paga tudo o que deve na imobiliária e volta a poder dormir
func pagar_divida() -> bool:
	if divida == 0 or not Status.gastar_dinheiro(divida):
		return false
	divida = 0
	dias_atraso = 0
	despejado = false
	return true

func comprar_casa() -> bool:
	if casa_comprada or divida > 0 or not Status.gastar_dinheiro(CASA_PRECO):
		return false
	casa_comprada = true
	return true

# A casa ficou pronta no mapa: acaba o aluguel (e a dívida, se havia)
func mudar_para_casa():
	if casa_construida:
		return
	casa_construida = true
	divida = 0
	dias_atraso = 0
	despejado = false
	Status.avisar("Casa própria! Acabou o aluguel")

# Quanto de fome a noite custa, conforme onde você dorme
func fome_ao_dormir() -> float:
	if tem_melhoria("cama_boa"):
		return FOME_AO_DORMIR_CAMA_BOA
	return FOME_AO_DORMIR_EM_CASA if casa_construida else Status.FOME_AO_DORMIR

func energia_cochilo() -> float:
	return COCHILO_ENERGIA_CAMA_BOA if tem_melhoria("cama_boa") else Status.COCHILO_ENERGIA

# --- Melhorias da casa ---

func tem_melhoria(id: String) -> bool:
	return id in melhorias

func descricao_melhoria(id: String) -> String:
	var d = MELHORIAS_CASA[id].descricao
	if id == "cama_boa":
		d = d % [COCHILO_ENERGIA_CAMA_BOA, Status.COCHILO_ENERGIA, FOME_AO_DORMIR_CAMA_BOA]
	return d

func comprar_melhoria(id: String) -> bool:
	if not casa_construida or tem_melhoria(id) or not Status.gastar_dinheiro(MELHORIAS_CASA[id].preco):
		return false
	melhorias.append(id)
	return true

# --- Baú ---

# Guarda tudo o que carrega desse recurso. Retorna quanto guardou.
func guardar(tipo: String) -> int:
	var qtd = Status.recursos.get(tipo, 0)
	Status.recursos[tipo] = 0
	bau[tipo] = bau.get(tipo, 0) + qtd
	return qtd

# Pega do baú o quanto couber na mochila. Retorna quanto pegou.
func pegar(tipo: String) -> int:
	var qtd = Status.adicionar_recurso(tipo, bau.get(tipo, 0))
	bau[tipo] = bau.get(tipo, 0) - qtd
	return qtd

func guardar_tudo() -> int:
	var total = 0
	for tipo in Status.recursos:
		total += guardar(tipo)
	return total

# "Aluguel: $100 no dia 8", para o HUD
func moradia_texto() -> String:
	if casa_construida:
		return "Casa própria"
	if despejado:
		return "Despejado! Deve $%d" % divida
	if divida > 0:
		return "Aluguel atrasado: $%d" % divida
	return "Aluguel: $%d no dia %d" % [aluguel_valor, aluguel_dia]

# --- Ciclo do jogo (quem chama é o Status) ---

func novo_dia():
	_cobrar_aluguel()

func reiniciar():
	aluguel_dia = 1 + ALUGUEL_DIAS
	aluguel_valor = ALUGUEL
	divida = 0
	dias_atraso = 0
	despejado = false
	casa_comprada = false
	casa_construida = false
	melhorias.clear()
	bau.clear()

func salvar_em(dados: Dictionary):
	dados.aluguel_dia = aluguel_dia
	dados.aluguel_valor = aluguel_valor
	dados.divida = divida
	dados.dias_atraso = dias_atraso
	dados.despejado = despejado
	dados.casa_comprada = casa_comprada
	dados.casa_construida = casa_construida
	dados.melhorias_casa = melhorias
	dados.bau = bau

func carregar_de(dados: Dictionary):
	# Save de antes do aluguel: o primeiro vence uma semana depois do dia salvo
	aluguel_dia = int(dados.get("aluguel_dia", Status.dia + ALUGUEL_DIAS))
	aluguel_valor = int(dados.get("aluguel_valor", ALUGUEL))
	divida = int(dados.get("divida", 0))
	dias_atraso = int(dados.get("dias_atraso", 0))
	despejado = bool(dados.get("despejado", false))
	casa_comprada = bool(dados.get("casa_comprada", false))
	casa_construida = bool(dados.get("casa_construida", false))
	melhorias.clear()
	for id in dados.get("melhorias_casa", []):
		if MELHORIAS_CASA.has(id):
			melhorias.append(id)
	bau.clear()
	var salvo = dados.get("bau", {})
	for tipo in Status.recursos:
		if int(salvo.get(tipo, 0)) > 0:
			bau[tipo] = int(salvo[tipo])
