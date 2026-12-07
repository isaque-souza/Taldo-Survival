extends Node

# A vida zerou: a cama faz a transição e o player acorda nela no dia seguinte
signal morreu
# Uma lápide apareceu ou foi recuperada (o nó Lapides redesenha o mapa)
signal lapides_mudaram
# Passou das 2:00 sem dormir: a cama cuida de levar o player de volta
signal desmaiou
# Mensagem curta para mostrar na tela (o HUD escuta)
signal aviso(texto: String)
# Os serviços do quadro mudaram (aceitou, concluiu, novo dia...)
signal servicos_mudaram

# Quanto cai por segundo
const FOME_POR_SEGUNDO = 0.2  # zera em ~8 min (antes 0.5: ~3 min)
# Energia cai pouco sozinha: quem gasta é o trabalho (coletar). Antes era 0.2
# e a energia acabava por volta das 7h, deixando o resto do dia sem nada a fazer.
const ENERGIA_POR_SEGUNDO = 0.03
# Coletar (energy_cost nas cenas): árvore 5, pedra 7, veio 9. Eram 8, 12 e 15,
# e jogando de verdade a energia acabava rápido demais (2026-12-07).

# Vida: com fome em 0 ela cai aos poucos (~2 min reais até morrer).
# Bem alimentado (fome acima de VIDA_REGEN_FOME), ela volta devagar sozinha.
const VIDA_MAX = 100.0
const DANO_FOME_POR_SEGUNDO = 0.8
const VIDA_REGEN_FOME = 50.0
const VIDA_REGEN_POR_SEGUNDO = 0.15
const VIDA_COCHILO = 20.0
# Ao morrer: acorda na cama no dia seguinte com isto de vida/energia/fome mínima
const VIDA_AO_RENASCER = 60.0
const ENERGIA_AO_RENASCER = 50.0
const FOME_AO_RENASCER = 40.0
# Dano do ataque: com espada ou no soco
const DANO_ESPADA = 20.0
const DANO_SOCO = 6.0

# Relógio: quantos minutos do jogo passam a cada segundo real
const MINUTOS_POR_SEGUNDO = 2.0
const HORA_ACORDAR = 6 * 60  # 6:00, em minutos
const HORA_PODE_DORMIR = 18 * 60  # a cama só aceita dormir a noite a partir das 18:00
# Antes das 18:00, com energia abaixo disso, a cama deixa cochilar:
# passa algumas horas, recupera parte da energia e o dia continua.
# (Antes dava para dormir de manhã e pular o dia inteiro gastando pouca fome.)
const ENERGIA_CANSADO = 20.0
const COCHILO_HORAS = 4
const COCHILO_ENERGIA = 30.0
const HORA_DESMAIO = 26 * 60  # 2:00 da madrugada do dia seguinte
const ENERGIA_AO_DESMAIAR = 50.0

# Arquivo de save, na pasta de dados do Godot (user://)
const SAVE_PATH = "user://save.json"

# Dormir: quanto de fome a noite custa
const FOME_AO_DORMIR = 20.0

# Quanto a loja paga por unidade
const PRECOS_VENDA = {
	"madeira": 4,
	"pedra": 6,
	"minerio": 30,  # vale a viagem e a energia extra do veio
	"gosma": 8,  # cai do slime
	"barra_ferro": 80,  # fornalha: 2 minérios ($60) + 1 madeira
	"tabua": 12,  # serraria: 3× a madeira
}

# Nome para mostrar na tela (o id fica sem acento)
const NOMES_RECURSOS = {
	"madeira": "Madeira",
	"pedra": "Pedra",
	"minerio": "Minério",
	"gosma": "Gosma",
	"barra_ferro": "Barra de ferro",
	"tabua": "Tábua",
}

# O que a Escola de Ofícios ensina: id -> nome, preço e o que destrava.
# Os ids batem com CONSTRUCOES e FERRAMENTAS, que dizem o que cada um destrava.
const CONHECIMENTOS = {
	"mesa_trabalho": {
		"nome": "Mesa de trabalho",
		"preco": 20,
		"descricao": "Construir com 6 madeiras (tecla B, clique para colocar)",
	},
	"machado_pedra": {
		"nome": "Machado de pedra",
		"preco": 40,
		"descricao": "Fabricar na mesa de trabalho com 5 madeiras e 3 pedras",
	},
	"picareta": {
		"nome": "Picareta",
		"preco": 80,
		"descricao": "Fabricar na mesa com 3 madeiras e 6 pedras. Minera minério",
	},
	"foice": {
		"nome": "Foice",
		"preco": 60,
		"descricao": "Fabricar na mesa com 2 madeiras e 4 pedras. Destrava capinar lotes",
	},
	"carroca": {
		"nome": "Carroça",
		"preco": 250,
		"descricao": "Fabricar na mesa com 20 madeiras e 8 pedras. Destrava entregas",
	},
	"espada_pedra": {
		"nome": "Espada de pedra",
		"preco": 70,
		"descricao": "Fabricar na mesa com 4 madeiras e 5 pedras. Destrava limpar praga",
	},
	"fornalha": {
		"nome": "Fornalha",
		"preco": 150,
		"descricao": "Construir com 15 pedras e 3 minérios (tecla B). Funde barras de ferro",
	},
	"serraria": {
		"nome": "Licença de serraria",
		"preco": 200,
		"descricao": "Construir com 25 madeiras e 10 pedras (tecla B). Madeira vira tábua; dá para contratar",
	},
}

# O que dá para colocar no mapa no modo construção (tecla B).
# O id é o mesmo do conhecimento que destrava a construção.
const CONSTRUCOES = {
	"mesa_trabalho": {
		"nome": "Mesa de trabalho",
		"cena": "res://scenes/world/workbench.tscn",
		"custo": {"madeira": 6},
	},
	"fornalha": {
		"nome": "Fornalha",
		"cena": "res://scenes/world/furnace.tscn",
		"custo": {"pedra": 15, "minerio": 3},
	},
	# Casa própria: comprada na imobiliária (não na Escola), construída com B.
	# Ao ficar pronta, a cama muda para dentro dela e o aluguel acaba.
	"casa": {
		"nome": "Casa própria",
		"cena": "res://scenes/world/house.tscn",
		"custo": {"madeira": 30, "pedra": 20, "barra_ferro": 2},
		"unica": true,
	},
	# Só uma serraria: o estoque, o caixa e o funcionário ficam no Status
	"serraria": {
		"nome": "Serraria",
		"cena": "res://scenes/world/sawmill.tscn",
		"custo": {"madeira": 25, "pedra": 10},
		"unica": true,
	},
}

# Fornalha: cada uso funde isto numa barra de ferro
const FUNDIR_CUSTO = {"minerio": 2, "madeira": 1}
const FUNDIR_ENERGIA = 5.0
# Serraria: serrar na mão gasta energia por tábua
const SERRAR_ENERGIA = 3.0
# Funcionário: trabalha das 8:00 às 17:00 serrando a madeira do estoque e
# vendendo as tábuas; o dinheiro fica no caixa da serraria até você recolher.
# O salário é pago no começo de cada dia (do caixa e, se faltar, do seu bolso);
# sem dinheiro para pagar, ele vai embora.
const SALARIO_FUNCIONARIO = 40
const FUNCIONARIO_TABUAS_POR_HORA = 2.0
const FUNCIONARIO_ENTRADA = 8 * 60
const FUNCIONARIO_SAIDA = 17 * 60
# Moradia: a cama da cidade é alugada. A cada ALUGUEL_DIAS dias, de manhã,
# o aluguel sai do bolso. Sem dinheiro, vira dívida e cada manhã de atraso
# soma MULTA_ATRASO. Com DIAS_ATE_DESPEJO manhãs de atraso, você é despejado:
# a cama não deixa mais dormir (só desmaiar às 2:00) até pagar a dívida
# na imobiliária. A casa própria acaba com o aluguel.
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
# Prêmio por derrotar a Raiz Antiga
const RAIZ_PREMIO = 150

# O que a mesa de trabalho fabrica. O id é o mesmo do conhecimento que
# ensina a receita. O efeito de cada ferramenta fica em quem usa (ResourceNode).
const FERRAMENTAS = {
	"machado_pedra": {
		"nome": "Machado de pedra",
		"custo": {"madeira": 5, "pedra": 3},
		"efeito": "Árvore rende 2× e gasta menos energia",
	},
	"picareta": {
		"nome": "Picareta",
		"custo": {"madeira": 3, "pedra": 6},
		"efeito": "Pedra rende 2× com menos energia; minera veios de minério",
	},
	"foice": {
		"nome": "Foice",
		"custo": {"madeira": 2, "pedra": 4},
		"efeito": "Capina o mato dos lotes (serviço do quadro)",
	},
	"carroca": {
		"nome": "Carroça",
		"custo": {"madeira": 20, "pedra": 8},
		"efeito": "Tecla R: sobe e desce. Anda bem mais rápido; exigida nas entregas",
	},
	"espada_pedra": {
		"nome": "Espada de pedra",
		"custo": {"madeira": 4, "pedra": 5},
		"efeito": "Espaço ataca mais forte (sem ela é só um soco)",
	},
}

# Na carroça o player anda VELOCIDADE_CARROCA × mais rápido, mas não coleta
const VELOCIDADE_CARROCA = 1.8
# Puxar a carroça cansa: energia por pixel andado montado (~9 a 14 por entrega,
# ida e volta), para a entrega render parecido com coletar
const ENERGIA_CARROCA_POR_PIXEL = 0.003

# Serviços do quadro. Cada dia o quadro sorteia SERVICOS_POR_DIA deles,
# só entre os que o jogador já pode fazer (conhecimento em "exige").
# tipo "encomenda": entrega os recursos de "pede" no quadro e recebe na hora.
# tipo "capinar": aceita no quadro, corta todo o mato do lote e recebe ao terminar.
# tipo "entrega": aceita no quadro, leva o pacote até a caixa de correio
# "destino" até as 18:00 e recebe lá. Passou do prazo, o serviço falha.
# tipo "praga": aceita no quadro, derrota PRAGA_SLIMES slimes e recebe ao terminar.
# "exige" com id de ferramenta pede a ferramenta pronta; senão, o conhecimento.
# "colinas": true só aparece depois de derrotar a Raiz Antiga.
# O pagamento de encomenda fica acima do que a loja paga pelos mesmos recursos.
const SERVICOS_POR_DIA = 3
const SERVICOS = {
	"encomenda_madeira": {
		"nome": "Encomenda: 10 madeiras", "tipo": "encomenda", "exige": "",
		"pede": {"madeira": 10}, "pagamento": 55,  # loja: $40
	},
	"encomenda_pedra": {
		"nome": "Encomenda: 8 pedras", "tipo": "encomenda", "exige": "",
		"pede": {"pedra": 8}, "pagamento": 65,  # loja: $48
	},
	"encomenda_minerio": {
		"nome": "Encomenda: 3 minérios", "tipo": "encomenda", "exige": "picareta",
		"pede": {"minerio": 3}, "pagamento": 120,  # loja: $90
		"colinas": true,  # o minério só existe depois da Raiz Antiga
	},
	"capinar_lote": {
		"nome": "Capinar o lote", "tipo": "capinar", "exige": "foice",
		"pagamento": 70,
	},
	"entrega_leste": {
		"nome": "Entrega: sítio do leste", "tipo": "entrega", "exige": "carroca",
		"destino": "leste", "pagamento": 25,
	},
	"entrega_sul": {
		"nome": "Entrega: casa do sul", "tipo": "entrega", "exige": "carroca",
		"destino": "sul", "pagamento": 30,
	},
	"entrega_norte": {
		"nome": "Entrega: vila do norte", "tipo": "entrega", "exige": "carroca",
		"destino": "norte", "pagamento": 40,
	},
	"limpar_praga": {
		"nome": "Limpar a praga de slimes", "tipo": "praga", "exige": "espada_pedra",
		"pagamento": 90,
	},
}
const NOMES_DESTINOS = {"leste": "Sítio do leste", "sul": "Casa do sul", "norte": "Vila do norte"}
# Tufos de mato no lote e energia por tufo (8 × 3 = 24 de energia por serviço)
const MATO_TUFOS = 8
const MATO_ENERGIA = 3.0
const PRAGA_SLIMES = 4

var fome: float = 100.0
var energia: float = 100.0
var vida: float = VIDA_MAX
var dinheiro: int = 0
var dia: int = 1
# Minutos desde a meia-noite do dia atual. Passa de 1440 depois da meia-noite
# (ex.: 1500 = 1:00 da madrugada), até você dormir.
var hora: float = HORA_ACORDAR
var morto: bool = false
var _desmaio_avisado: bool = false
var _fome_avisada: bool = false
# true quando a partida veio de um save (o player começa ao lado da cama)
var carregou_save: bool = false

# Inventário: tipo do recurso -> quantidade
var recursos: Dictionary = {
	"madeira": 0,
	"pedra": 0,
	"minerio": 0,
	"gosma": 0,
	"barra_ferro": 0,
	"tabua": 0,
}

# Serraria: madeira deixada para o funcionário, dinheiro das tábuas que ele
# vendeu, se tem funcionário e quantas tábuas ele serrou hoje
var serraria_estoque: int = 0
var serraria_caixa: int = 0
var funcionario: bool = false
var tabuas_hoje: int = 0
var _serrar_progresso: float = 0.0

# Moradia: dia do próximo aluguel, quanto está devendo, há quantas manhãs,
# se foi despejado, se comprou a casa e se ela já está construída
var aluguel_dia: int = 1 + ALUGUEL_DIAS
var aluguel_valor: int = ALUGUEL  # quanto será a próxima cobrança
var divida: int = 0
var dias_atraso: int = 0
var despejado: bool = false
var casa_comprada: bool = false
var casa_construida: bool = false

# A Raiz Antiga foi derrotada: as colinas e a mina estão abertas
var raiz_derrotada: bool = false

# Ids dos conhecimentos já comprados na Escola de Ofícios
var conhecimentos: Array = []

# O que o jogador construiu no mapa: [{"id": "mesa_trabalho", "x": 0, "y": 0}, ...]
var construcoes: Array = []

# Ids das ferramentas que o jogador já fabricou (por enquanto não quebram)
var ferramentas: Array = []

# Ids dos serviços oferecidos hoje no quadro (os concluídos saem da lista)
var servicos_do_dia: Array = []
# Serviço aceito e ainda não terminado ("" = nenhum). Só capinar precisa aceitar.
var servico_ativo: String = ""
# Tufos de mato que faltam cortar no lote (0 = lote limpo)
var mato_restante: int = 0
# Slimes que faltam no serviço de limpar praga
var slimes_restantes: int = 0

# Onde você morreu e o que ficou lá: [{"x", "y", "recursos": {...}, "ferramentas": [...]}]
var lapides: Array = []

# Em cima da carroça (não vai para o save: a partida começa a pé)
var montado: bool = false

func _ready():
	# O relógio só anda com o mundo aberto (main.gd liga e desliga);
	# na tela inicial nada acontece
	set_process(false)
	carregar()
	if servicos_do_dia.is_empty() and servico_ativo == "":
		sortear_servicos()

func tem_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

# "dia 12, $340", lido do arquivo (o Status pode estar no meio de outra partida)
func resumo_save() -> String:
	if not tem_save():
		return ""
	var dados = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(dados) != TYPE_DICTIONARY:
		return ""
	return "dia %d, $%d" % [int(dados.get("dia", 1)), int(dados.get("dinheiro", 0))]

# Tela inicial: "Novo jogo" apaga o save e começa do zero
func novo_jogo():
	apagar_save()
	reiniciar()

# Tela inicial: "Continuar" volta para a última noite salva
# (o que aconteceu depois dela, sem dormir, não conta)
func continuar_jogo():
	reiniciar()
	carregar()
	if servicos_do_dia.is_empty() and servico_ativo == "":
		sortear_servicos()

func _process(delta):
	if morto:
		return

	var hora_antes = hora
	hora += MINUTOS_POR_SEGUNDO * delta
	fome -= FOME_POR_SEGUNDO * delta
	energia -= ENERGIA_POR_SEGUNDO * delta

	fome = clamp(fome, 0.0, 100.0)
	energia = clamp(energia, 0.0, 100.0)
	if fome <= 0.0:
		if not _fome_avisada:
			_fome_avisada = true
			avisar("Faminto! Você está perdendo vida")
		receber_dano(DANO_FOME_POR_SEGUNDO * delta)
	else:
		_fome_avisada = false
		if fome >= VIDA_REGEN_FOME:
			vida = min(vida + VIDA_REGEN_POR_SEGUNDO * delta, VIDA_MAX)
	if morto:
		return

	_funcionario_trabalhar(hora_antes, hora)

	if hora >= HORA_PODE_DORMIR and servico_ativo != "" and SERVICOS[servico_ativo].tipo == "entrega":
		_falhar_entrega()

	if hora >= HORA_DESMAIO and not _desmaio_avisado and not morto:
		_desmaio_avisado = true
		desmaiou.emit()

func receber_dano(quantidade: float):
	if morto:
		return
	vida = max(vida - quantidade, 0.0)
	if vida <= 0.0:
		_morrer()

# Tudo que carregava (recursos e ferramentas) fica numa lápide onde morreu.
# O dinheiro e os conhecimentos ficam com você.
func _morrer():
	morto = true
	montado = false
	var player = get_tree().get_first_node_in_group("player")
	var pos = player.global_position if player else Vector2.ZERO
	var guardado = {}
	for tipo in recursos:
		if recursos[tipo] > 0:
			guardado[tipo] = recursos[tipo]
		recursos[tipo] = 0
	if not guardado.is_empty() or not ferramentas.is_empty():
		lapides.append({"x": pos.x, "y": pos.y, "recursos": guardado, "ferramentas": ferramentas.duplicate()})
	ferramentas.clear()
	# Serviço com prazo ou que exige ferramenta não sobrevive à morte
	if servico_ativo != "" and SERVICOS[servico_ativo].tipo in ["entrega", "praga"]:
		servicos_do_dia.erase(servico_ativo)
		servico_ativo = ""
	lapides_mudaram.emit()
	morreu.emit()

# Pega de volta o que estava na lápide
func recuperar_lapide(lapide: Dictionary):
	if not lapide in lapides:
		return
	for tipo in lapide.recursos:
		adicionar_recurso(tipo, int(lapide.recursos[tipo]))
	for id in lapide.ferramentas:
		if not tem_ferramenta(id):
			ferramentas.append(id)
	lapides.erase(lapide)
	avisar("Itens recuperados da lápide")
	lapides_mudaram.emit()

# Depois da morte: acorda na cama no dia seguinte (quem chama é a SleepScreen)
func renascer():
	vida = VIDA_AO_RENASCER
	energia = ENERGIA_AO_RENASCER
	fome = max(fome, FOME_AO_RENASCER)
	dia += 1
	hora = HORA_ACORDAR
	_desmaio_avisado = false
	morto = false
	_novo_dia()
	salvar()

# Tenta gastar energia. Retorna false se não tiver o suficiente.
func gastar_energia(quantidade: float) -> bool:
	if energia < quantidade:
		return false
	energia -= quantidade
	return true

func adicionar_recurso(tipo: String, quantidade: int = 1):
	recursos[tipo] = recursos.get(tipo, 0) + quantidade

# Vende até `quantidade` unidades de um recurso (menos, se não tiver tudo).
# Retorna quanto ganhou.
func vender(tipo: String, quantidade: int) -> int:
	var vendidos = mini(quantidade, recursos.get(tipo, 0))
	var ganho = vendidos * PRECOS_VENDA.get(tipo, 0)
	recursos[tipo] -= vendidos
	dinheiro += ganho
	return ganho

# Tenta pagar. Retorna false se não tiver dinheiro.
func gastar_dinheiro(quantidade: int) -> bool:
	if dinheiro < quantidade:
		return false
	dinheiro -= quantidade
	return true

# custo: {"madeira": 6, "pedra": 2, ...}
func tem_recursos(custo: Dictionary) -> bool:
	for tipo in custo:
		if recursos.get(tipo, 0) < custo[tipo]:
			return false
	return true

# Tira os recursos do inventário. Retorna false (e não tira nada) se faltar.
func gastar_recursos(custo: Dictionary) -> bool:
	if not tem_recursos(custo):
		return false
	for tipo in custo:
		recursos[tipo] -= custo[tipo]
	return true

# "6 madeira, 3 pedra"
func custo_texto(custo: Dictionary) -> String:
	var partes = []
	for tipo in custo:
		partes.append("%d %s" % [custo[tipo], nome_recurso(tipo).to_lower()])
	return ", ".join(partes)

func nome_recurso(tipo: String) -> String:
	return NOMES_RECURSOS.get(tipo, tipo)

func sabe(id: String) -> bool:
	return id in conhecimentos

# Construções do modo B: a casa vem da imobiliária, o resto da Escola
func pode_construir(id: String) -> bool:
	return casa_comprada if id == "casa" else sabe(id)

# Tenta comprar um conhecimento. Retorna false se já sabe ou falta dinheiro.
func aprender(id: String) -> bool:
	if sabe(id) or not gastar_dinheiro(CONHECIMENTOS[id].preco):
		return false
	conhecimentos.append(id)
	return true

func tem_ferramenta(id: String) -> bool:
	return id in ferramentas

# Fabrica na mesa: precisa saber a receita, não ter a ferramenta e ter os materiais
func fabricar(id: String) -> bool:
	if not sabe(id) or tem_ferramenta(id):
		return false
	if not gastar_recursos(FERRAMENTAS[id].custo):
		return false
	ferramentas.append(id)
	return true

# --- Serviços ---

func pode_fazer_servico(id: String) -> bool:
	if SERVICOS[id].get("colinas", false) and not raiz_derrotada:
		return false
	var exige = SERVICOS[id].exige
	if exige == "":
		return true
	return tem_ferramenta(exige) if FERRAMENTAS.has(exige) else sabe(exige)

# --- Colinas ---

func derrotar_raiz():
	if raiz_derrotada:
		return
	raiz_derrotada = true
	dinheiro += RAIZ_PREMIO
	avisar("A Raiz Antiga caiu! +$%d. As colinas estão abertas" % RAIZ_PREMIO)

# Fornalha: 2 minérios + 1 madeira viram 1 barra de ferro
func fundir() -> bool:
	if not tem_recursos(FUNDIR_CUSTO):
		avisar("Fundir precisa de " + custo_texto(FUNDIR_CUSTO))
		return false
	if not gastar_energia(FUNDIR_ENERGIA):
		avisar("Cansado demais para fundir!")
		return false
	gastar_recursos(FUNDIR_CUSTO)
	adicionar_recurso("barra_ferro", 1)
	avisar("+1 Barra de ferro")
	return true

# --- Serraria ---

# Serra 1 madeira do inventário em 1 tábua, gastando energia
func serrar() -> bool:
	if recursos.madeira < 1:
		avisar("Sem madeira para serrar")
		return false
	if not gastar_energia(SERRAR_ENERGIA):
		avisar("Cansado demais para serrar!")
		return false
	recursos.madeira -= 1
	adicionar_recurso("tabua", 1)
	return true

# Deixa toda a madeira do inventário no estoque do funcionário
func depositar_madeira() -> int:
	var qtd = recursos.madeira
	recursos.madeira = 0
	serraria_estoque += qtd
	return qtd

# Pega de volta a madeira do estoque
func retirar_madeira() -> int:
	var qtd = serraria_estoque
	serraria_estoque = 0
	adicionar_recurso("madeira", qtd)
	return qtd

func recolher_caixa() -> int:
	var qtd = serraria_caixa
	serraria_caixa = 0
	dinheiro += qtd
	return qtd

# Contrata pagando o primeiro dia na hora
func contratar() -> bool:
	if funcionario or not gastar_dinheiro(SALARIO_FUNCIONARIO):
		return false
	funcionario = true
	return true

func demitir():
	funcionario = false
	_serrar_progresso = 0.0

func funcionario_trabalhando() -> bool:
	return funcionario and hora >= FUNCIONARIO_ENTRADA and hora < FUNCIONARIO_SAIDA

# O relógio andou de `de` até `ate` (minutos): na parte que cai no horário
# de trabalho, serra FUNCIONARIO_TABUAS_POR_HORA tábuas por hora enquanto
# houver madeira no estoque, e vende cada uma para o caixa. Funciona igual
# andando aos poucos (_process) ou pulando horas de uma vez (cochilo).
func _funcionario_trabalhar(de: float, ate: float):
	if not funcionario or serraria_estoque <= 0:
		return
	var minutos = min(ate, FUNCIONARIO_SAIDA) - max(de, FUNCIONARIO_ENTRADA)
	if minutos <= 0.0:
		return
	_serrar_progresso += FUNCIONARIO_TABUAS_POR_HORA * minutos / 60.0
	while _serrar_progresso >= 1.0 and serraria_estoque > 0:
		_serrar_progresso -= 1.0
		serraria_estoque -= 1
		serraria_caixa += PRECOS_VENDA.tabua
		tabuas_hoje += 1
		if serraria_estoque == 0:
			avisar("Serraria: acabou a madeira do estoque")

# Novo dia: resumo de ontem e salário de hoje (caixa primeiro, depois o bolso)
func _pagar_funcionario():
	if tabuas_hoje > 0:
		avisar("Serraria: ontem foram %d tábuas (+$%d no caixa)" % [tabuas_hoje, tabuas_hoje * PRECOS_VENDA.tabua])
	tabuas_hoje = 0
	_serrar_progresso = 0.0
	if not funcionario:
		return
	var do_caixa = mini(serraria_caixa, SALARIO_FUNCIONARIO)
	var falta = SALARIO_FUNCIONARIO - do_caixa
	if dinheiro < falta:
		demitir()
		avisar("Sem dinheiro para o salário: o funcionário foi embora")
		return
	serraria_caixa -= do_caixa
	dinheiro -= falta

# --- Moradia ---

# Começo de um dia novo (dormindo, desmaiando ou renascendo)
func _novo_dia():
	_pagar_funcionario()
	_cobrar_aluguel()
	sortear_servicos()

func _cobrar_aluguel():
	if casa_construida:
		return
	if divida > 0:
		dias_atraso += 1
		divida += MULTA_ATRASO
		if dias_atraso >= DIAS_ATE_DESPEJO and not despejado:
			despejado = true
			avisar("Despejado! Pague $%d na imobiliária para voltar a dormir na cama" % divida)
		elif not despejado:
			avisar("Aluguel atrasado: deve $%d (despejo em %d dias)" % [divida, DIAS_ATE_DESPEJO - dias_atraso])
	if dia < aluguel_dia:
		return
	aluguel_dia += ALUGUEL_DIAS
	var valor = aluguel_valor
	aluguel_valor += ALUGUEL_AUMENTO
	if divida == 0 and gastar_dinheiro(valor):
		avisar("Aluguel pago: -$%d (o próximo será $%d)" % [valor, aluguel_valor])
		return
	divida += valor
	if dias_atraso == 0:
		avisar("Sem dinheiro para o aluguel: deve $%d" % divida)

# Paga tudo o que deve na imobiliária e volta a poder dormir
func pagar_divida() -> bool:
	if divida == 0 or not gastar_dinheiro(divida):
		return false
	divida = 0
	dias_atraso = 0
	despejado = false
	return true

func comprar_casa() -> bool:
	if casa_comprada or divida > 0 or not gastar_dinheiro(CASA_PRECO):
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
	avisar("Casa própria! Acabou o aluguel")

# "Aluguel: $100 no dia 8", para o HUD
func moradia_texto() -> String:
	if casa_construida:
		return "Casa própria"
	if despejado:
		return "Despejado! Deve $%d" % divida
	if divida > 0:
		return "Aluguel atrasado: $%d" % divida
	return "Aluguel: $%d no dia %d" % [aluguel_valor, aluguel_dia]

# Sobe ou desce da carroça. Retorna false se não tiver carroça.
func alternar_carroca() -> bool:
	if not montado and not tem_ferramenta("carroca"):
		return false
	if not montado and energia <= 1.0:
		avisar("Cansado demais para puxar a carroça")
		return true
	montado = not montado
	return true

# Gasta a energia de andar `distancia` pixels na carroça. Sem energia, desce.
func puxar_carroca(distancia: float):
	if not montado:
		return
	energia = max(energia - distancia * ENERGIA_CARROCA_POR_PIXEL, 0.0)
	if energia <= 0.0:
		montado = false
		avisar("Cansado demais: desceu da carroça")

# Novo dia: sorteia os serviços entre os liberados. O ativo continua na lista.
func sortear_servicos():
	var livres = []
	for id in SERVICOS:
		if pode_fazer_servico(id) and id != servico_ativo:
			livres.append(id)
	livres.shuffle()
	servicos_do_dia.clear()
	if servico_ativo != "":
		servicos_do_dia.append(servico_ativo)
	for id in livres:
		if servicos_do_dia.size() >= SERVICOS_POR_DIA:
			break
		servicos_do_dia.append(id)
	servicos_mudaram.emit()

# Encomenda: entrega os recursos e recebe na hora
func entregar_encomenda(id: String) -> bool:
	if not id in servicos_do_dia or not gastar_recursos(SERVICOS[id].pede):
		return false
	_concluir(id)
	return true

# Capinar e entrega: aceita no quadro. Um serviço aceito por vez.
# Entrega só antes das 18:00, que é o prazo.
func aceitar_servico(id: String) -> bool:
	if servico_ativo != "" or not id in servicos_do_dia or not pode_fazer_servico(id):
		return false
	var tipo = SERVICOS[id].tipo
	if tipo == "entrega" and hora >= HORA_PODE_DORMIR:
		return false
	servico_ativo = id
	if tipo == "capinar":
		mato_restante = MATO_TUFOS
	elif tipo == "praga":
		slimes_restantes = PRAGA_SLIMES
	servicos_mudaram.emit()
	return true

# Um tufo cortado. O último conclui o serviço e paga.
func cortar_mato():
	if servico_ativo != "capinar_lote" or mato_restante <= 0:
		return
	mato_restante -= 1
	if mato_restante == 0:
		_concluir(servico_ativo)
	else:
		servicos_mudaram.emit()

# Chegou na caixa de correio: se é o destino da entrega ativa, conclui
func entregar_pacote(destino: String) -> bool:
	if servico_ativo == "" or SERVICOS[servico_ativo].get("destino", "") != destino:
		return false
	_concluir(servico_ativo)
	return true

# Um slime derrotado conta para o serviço de praga, se estiver ativo
func matou_slime():
	if servico_ativo != "limpar_praga" or slimes_restantes <= 0:
		return
	slimes_restantes -= 1
	if slimes_restantes == 0:
		_concluir(servico_ativo)
	else:
		avisar("Praga: faltam %d slimes" % slimes_restantes)
		servicos_mudaram.emit()

func _falhar_entrega():
	avisar("Entrega atrasada: o serviço foi cancelado")
	servicos_do_dia.erase(servico_ativo)
	servico_ativo = ""
	servicos_mudaram.emit()

func _concluir(id: String):
	var pagamento = SERVICOS[id].pagamento
	dinheiro += pagamento
	servicos_do_dia.erase(id)
	if servico_ativo == id:
		servico_ativo = ""
	avisar("Serviço concluído: +$%d" % pagamento)
	servicos_mudaram.emit()

func comer(quanto_sacia: float):
	fome = clamp(fome + quanto_sacia, 0.0, 100.0)

func pode_dormir() -> bool:
	return hora >= HORA_PODE_DORMIR

func pode_cochilar() -> bool:
	return not pode_dormir() and energia < ENERGIA_CANSADO

# Cochilo: o relógio anda (sem passar das 18:00), a fome cai como se você
# estivesse acordado nessas horas e a energia sobe um pouco
func cochilar():
	var fim = min(hora + COCHILO_HORAS * 60, HORA_PODE_DORMIR)
	var segundos = (fim - hora) / MINUTOS_POR_SEGUNDO
	_funcionario_trabalhar(hora, fim)
	hora = fim
	fome = clamp(fome - FOME_POR_SEGUNDO * segundos, 0.0, 100.0)
	energia = clamp(energia + COCHILO_ENERGIA, 0.0, 100.0)
	if fome > 0.0:
		vida = min(vida + VIDA_COCHILO, VIDA_MAX)

# Passa a noite: energia cheia (ou só metade, se desmaiou),
# um pouco mais de fome e começa um novo dia. Vida enche se não estiver faminto.
func dormir(foi_desmaio: bool = false):
	energia = ENERGIA_AO_DESMAIAR if foi_desmaio else 100.0
	if fome > 0.0:
		vida = VIDA_MAX
	var custo_fome = FOME_AO_DORMIR_EM_CASA if casa_construida else FOME_AO_DORMIR
	fome = clamp(fome - custo_fome, 0.0, 100.0)
	dia += 1
	hora = HORA_ACORDAR
	_desmaio_avisado = false
	_novo_dia()
	salvar()

# Volta tudo ao começo para uma partida nova
func reiniciar():
	fome = 100.0
	energia = 100.0
	vida = VIDA_MAX
	dinheiro = 0
	dia = 1
	hora = HORA_ACORDAR
	_desmaio_avisado = false
	carregou_save = false
	morto = false
	for tipo in recursos:
		recursos[tipo] = 0
	conhecimentos.clear()
	construcoes.clear()
	ferramentas.clear()
	servico_ativo = ""
	mato_restante = 0
	slimes_restantes = 0
	lapides.clear()
	raiz_derrotada = false
	montado = false
	serraria_estoque = 0
	serraria_caixa = 0
	funcionario = false
	tabuas_hoje = 0
	_serrar_progresso = 0.0
	aluguel_dia = 1 + ALUGUEL_DIAS
	aluguel_valor = ALUGUEL
	divida = 0
	dias_atraso = 0
	despejado = false
	casa_comprada = false
	casa_construida = false
	sortear_servicos()

# Hora no formato "06:00", de 10 em 10 minutos como num relógio de jogo
func hora_texto() -> String:
	var minutos = int(hora) % (24 * 60)
	return "%02d:%02d" % [minutos / 60, (minutos % 60) / 10 * 10]

func avisar(texto: String):
	aviso.emit(texto)

# --- Save ---

func salvar():
	var dados = {
		"versao": 1,
		"dia": dia,
		"fome": fome,
		"energia": energia,
		"vida": vida,
		"dinheiro": dinheiro,
		"recursos": recursos,
		"conhecimentos": conhecimentos,
		"construcoes": construcoes,
		"ferramentas": ferramentas,
		"servicos_do_dia": servicos_do_dia,
		"servico_ativo": servico_ativo,
		"mato_restante": mato_restante,
		"slimes_restantes": slimes_restantes,
		"lapides": lapides,
		"raiz_derrotada": raiz_derrotada,
		"serraria_estoque": serraria_estoque,
		"serraria_caixa": serraria_caixa,
		"funcionario": funcionario,
		"aluguel_dia": aluguel_dia,
		"aluguel_valor": aluguel_valor,
		"divida": divida,
		"dias_atraso": dias_atraso,
		"despejado": despejado,
		"casa_comprada": casa_comprada,
		"casa_construida": casa_construida,
	}
	var arquivo = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	arquivo.store_string(JSON.stringify(dados, "\t"))

func carregar():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var dados = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(dados) != TYPE_DICTIONARY:
		push_warning("Save corrompido, começando do zero")
		return

	# O JSON guarda todo número como float: int() devolve os inteiros
	dia = int(dados.get("dia", 1))
	fome = dados.get("fome", 100.0)
	energia = dados.get("energia", 100.0)
	vida = dados.get("vida", VIDA_MAX)
	dinheiro = int(dados.get("dinheiro", 0))
	for tipo in recursos:
		recursos[tipo] = int(dados.get("recursos", {}).get(tipo, 0))
	# Saves antigos não têm a chave: começa sem conhecimento.
	# Ignora ids que não existem mais no catálogo.
	conhecimentos.clear()
	for id in dados.get("conhecimentos", []):
		if CONHECIMENTOS.has(id):
			conhecimentos.append(id)
	construcoes.clear()
	for c in dados.get("construcoes", []):
		if typeof(c) == TYPE_DICTIONARY and CONSTRUCOES.has(c.get("id")):
			construcoes.append({"id": c.id, "x": float(c.get("x", 0)), "y": float(c.get("y", 0))})
	ferramentas.clear()
	for id in dados.get("ferramentas", []):
		if FERRAMENTAS.has(id):
			ferramentas.append(id)
	servicos_do_dia.clear()
	for id in dados.get("servicos_do_dia", []):
		if SERVICOS.has(id):
			servicos_do_dia.append(id)
	servico_ativo = dados.get("servico_ativo", "")
	if not SERVICOS.has(servico_ativo):
		servico_ativo = ""
	if servico_ativo != "" and SERVICOS[servico_ativo].tipo == "entrega":
		servico_ativo = ""  # o save é feito ao dormir, depois do prazo: entrega não sobrevive
	mato_restante = int(dados.get("mato_restante", 0)) if servico_ativo == "capinar_lote" else 0
	slimes_restantes = int(dados.get("slimes_restantes", 0)) if servico_ativo == "limpar_praga" else 0
	lapides.clear()
	for l in dados.get("lapides", []):
		if typeof(l) != TYPE_DICTIONARY:
			continue
		var guardado = {}
		for tipo in l.get("recursos", {}):
			if recursos.has(tipo):
				guardado[tipo] = int(l.recursos[tipo])
		var ferr = []
		for id in l.get("ferramentas", []):
			if FERRAMENTAS.has(id):
				ferr.append(id)
		lapides.append({"x": float(l.get("x", 0)), "y": float(l.get("y", 0)), "recursos": guardado, "ferramentas": ferr})
	raiz_derrotada = bool(dados.get("raiz_derrotada", false))
	serraria_estoque = int(dados.get("serraria_estoque", 0))
	serraria_caixa = int(dados.get("serraria_caixa", 0))
	funcionario = bool(dados.get("funcionario", false))
	# Save de antes do aluguel: o primeiro vence uma semana depois do dia salvo
	aluguel_dia = int(dados.get("aluguel_dia", dia + ALUGUEL_DIAS))
	aluguel_valor = int(dados.get("aluguel_valor", ALUGUEL))
	divida = int(dados.get("divida", 0))
	dias_atraso = int(dados.get("dias_atraso", 0))
	despejado = bool(dados.get("despejado", false))
	casa_comprada = bool(dados.get("casa_comprada", false))
	casa_construida = bool(dados.get("casa_construida", false))
	hora = HORA_ACORDAR
	carregou_save = true

func apagar_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
