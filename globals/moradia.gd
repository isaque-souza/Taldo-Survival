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

# Dia do próximo aluguel, quanto está devendo, há quantas manhãs,
# se foi despejado, se comprou a casa e se ela já está construída
var aluguel_dia: int = 1 + ALUGUEL_DIAS
var aluguel_valor: int = ALUGUEL  # quanto será a próxima cobrança
var divida: int = 0
var dias_atraso: int = 0
var despejado: bool = false
var casa_comprada: bool = false
var casa_construida: bool = false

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
	return FOME_AO_DORMIR_EM_CASA if casa_construida else Status.FOME_AO_DORMIR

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

func salvar_em(dados: Dictionary):
	dados.aluguel_dia = aluguel_dia
	dados.aluguel_valor = aluguel_valor
	dados.divida = divida
	dados.dias_atraso = dias_atraso
	dados.despejado = despejado
	dados.casa_comprada = casa_comprada
	dados.casa_construida = casa_construida

func carregar_de(dados: Dictionary):
	# Save de antes do aluguel: o primeiro vence uma semana depois do dia salvo
	aluguel_dia = int(dados.get("aluguel_dia", Status.dia + ALUGUEL_DIAS))
	aluguel_valor = int(dados.get("aluguel_valor", ALUGUEL))
	divida = int(dados.get("divida", 0))
	dias_atraso = int(dados.get("dias_atraso", 0))
	despejado = bool(dados.get("despejado", false))
	casa_comprada = bool(dados.get("casa_comprada", false))
	casa_construida = bool(dados.get("casa_construida", false))
