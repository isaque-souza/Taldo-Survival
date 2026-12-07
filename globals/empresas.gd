extends Node

# Empresas do jogador (autoload Empresas). Por enquanto só a serraria;
# na v1.2 isto vira um sistema genérico (estoque, caixa, funcionários, melhorias).

# Serrar na mão gasta energia por tábua
const SERRAR_ENERGIA = 3.0
# Funcionário: trabalha das 8:00 às 17:00 serrando a madeira do estoque e
# vendendo as tábuas; o dinheiro fica no caixa da serraria até você recolher.
# O salário é pago no começo de cada dia (do caixa e, se faltar, do seu bolso);
# sem dinheiro para pagar, ele vai embora.
const SALARIO_FUNCIONARIO = 40
const FUNCIONARIO_TABUAS_POR_HORA = 2.0
const FUNCIONARIO_ENTRADA = 8 * 60
const FUNCIONARIO_SAIDA = 17 * 60

# Madeira deixada para o funcionário, dinheiro das tábuas que ele
# vendeu, se tem funcionário e quantas tábuas ele serrou hoje
var serraria_estoque: int = 0
var serraria_caixa: int = 0
var funcionario: bool = false
var tabuas_hoje: int = 0
var _serrar_progresso: float = 0.0

# Serra 1 madeira do inventário em 1 tábua, gastando energia
func serrar() -> bool:
	if Status.recursos.madeira < 1:
		Status.avisar("Sem madeira para serrar")
		return false
	if not Status.gastar_energia(SERRAR_ENERGIA):
		Status.avisar("Cansado demais para serrar!")
		return false
	Status.recursos.madeira -= 1
	Status.adicionar_recurso("tabua", 1)
	return true

# Deixa toda a madeira do inventário no estoque do funcionário
func depositar_madeira() -> int:
	var qtd = Status.recursos.madeira
	Status.recursos.madeira = 0
	serraria_estoque += qtd
	return qtd

# Pega de volta a madeira do estoque
func retirar_madeira() -> int:
	var qtd = serraria_estoque
	serraria_estoque = 0
	Status.adicionar_recurso("madeira", qtd)
	return qtd

func recolher_caixa() -> int:
	var qtd = serraria_caixa
	serraria_caixa = 0
	Status.dinheiro += qtd
	return qtd

# Contrata pagando o primeiro dia na hora
func contratar() -> bool:
	if funcionario or not Status.gastar_dinheiro(SALARIO_FUNCIONARIO):
		return false
	funcionario = true
	return true

func demitir():
	funcionario = false
	_serrar_progresso = 0.0

func funcionario_trabalhando() -> bool:
	return funcionario and Status.hora >= FUNCIONARIO_ENTRADA and Status.hora < FUNCIONARIO_SAIDA

# O relógio andou de `de` até `ate` (minutos): na parte que cai no horário
# de trabalho, serra FUNCIONARIO_TABUAS_POR_HORA tábuas por hora enquanto
# houver madeira no estoque, e vende cada uma para o caixa. Funciona igual
# andando aos poucos (_process) ou pulando horas de uma vez (cochilo).
func trabalhar(de: float, ate: float):
	if not funcionario or serraria_estoque <= 0:
		return
	var minutos = min(ate, FUNCIONARIO_SAIDA) - max(de, FUNCIONARIO_ENTRADA)
	if minutos <= 0.0:
		return
	_serrar_progresso += FUNCIONARIO_TABUAS_POR_HORA * minutos / 60.0
	while _serrar_progresso >= 1.0 and serraria_estoque > 0:
		_serrar_progresso -= 1.0
		serraria_estoque -= 1
		serraria_caixa += Status.PRECOS_VENDA.tabua
		tabuas_hoje += 1
		if serraria_estoque == 0:
			Status.avisar("Serraria: acabou a madeira do estoque")

# Novo dia: resumo de ontem e salário de hoje (caixa primeiro, depois o bolso)
func _pagar_funcionario():
	if tabuas_hoje > 0:
		Status.avisar("Serraria: ontem foram %d tábuas (+$%d no caixa)" % [tabuas_hoje, tabuas_hoje * Status.PRECOS_VENDA.tabua])
	tabuas_hoje = 0
	_serrar_progresso = 0.0
	if not funcionario:
		return
	var do_caixa = mini(serraria_caixa, SALARIO_FUNCIONARIO)
	var falta = SALARIO_FUNCIONARIO - do_caixa
	if Status.dinheiro < falta:
		demitir()
		Status.avisar("Sem dinheiro para o salário: o funcionário foi embora")
		return
	serraria_caixa -= do_caixa
	Status.dinheiro -= falta

# --- Ciclo do jogo (quem chama é o Status) ---

func novo_dia():
	_pagar_funcionario()

func reiniciar():
	serraria_estoque = 0
	serraria_caixa = 0
	funcionario = false
	tabuas_hoje = 0
	_serrar_progresso = 0.0

func salvar_em(dados: Dictionary):
	dados.serraria_estoque = serraria_estoque
	dados.serraria_caixa = serraria_caixa
	dados.funcionario = funcionario

func carregar_de(dados: Dictionary):
	serraria_estoque = int(dados.get("serraria_estoque", 0))
	serraria_caixa = int(dados.get("serraria_caixa", 0))
	funcionario = bool(dados.get("funcionario", false))
