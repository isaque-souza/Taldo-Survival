extends Node

# O centro do jogo (autoload Status): necessidades, relógio, dinheiro,
# recursos, catálogos, combate e o save. Sistemas maiores ficam em autoloads
# próprios, que o Status chama no novo dia, no reiniciar e no save:
# Servicos (quadro de serviços), Moradia (aluguel e casa), Empresas (serraria).

# A vida zerou: a cama faz a transição e o player acorda nela no dia seguinte
signal morreu
# Uma lápide apareceu ou foi recuperada (o nó Lapides redesenha o mapa)
signal lapides_mudaram
# Passou das 2:00 sem dormir: a cama cuida de levar o player de volta
signal desmaiou
# Mensagem curta para mostrar na tela (o HUD escuta)
signal aviso(texto: String)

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
# Formato do save. Mudou o formato (renomeou ou mudou o sentido de uma chave)?
# Suba o número e ensine _migrar_save a converter o save antigo. Campo novo
# não precisa: basta ler com dados.get(chave, padrão).
const SAVE_VERSAO = 2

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

# Quanto de cada recurso cabe na mochila. O excesso não é coletado: o baú
# da casa (Moradia) guarda sem limite. 40 cobre a maior receita (casa: 30
# madeiras) e obriga a voltar para vender ou guardar no meio do dia.
const LIMITE_CARREGAR = 40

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
	# Baú: comprado na imobiliária (melhoria da casa), construído com B
	"bau": {
		"nome": "Baú",
		"cena": "res://scenes/world/bau.tscn",
		"custo": {"madeira": 10},
		"unica": true,
	},
	# Só uma serraria: o estoque, o caixa e o funcionário ficam em Empresas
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

# A Raiz Antiga foi derrotada: as colinas e a mina estão abertas
var raiz_derrotada: bool = false

# Ids dos conhecimentos já comprados na Escola de Ofícios
var conhecimentos: Array = []

# O que o jogador construiu no mapa: [{"id": "mesa_trabalho", "x": 0, "y": 0}, ...]
var construcoes: Array = []

# Ids das ferramentas que o jogador já fabricou (por enquanto não quebram)
var ferramentas: Array = []

# Onde você morreu e o que ficou lá: [{"x", "y", "recursos": {...}, "ferramentas": [...]}]
var lapides: Array = []

# Em cima da carroça (não vai para o save: a partida começa a pé)
var montado: bool = false

func _ready():
	# O relógio só anda com o mundo aberto (main.gd liga e desliga);
	# na tela inicial nada acontece
	set_process(false)
	carregar()
	Servicos.garantir_quadro()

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
	Servicos.garantir_quadro()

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

	Empresas.trabalhar(hora_antes, hora)
	Servicos.checar_prazo()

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
	Servicos.ao_morrer()
	lapides_mudaram.emit()
	morreu.emit()

# Pega de volta o que estava na lápide
func recuperar_lapide(lapide: Dictionary):
	if not lapide in lapides:
		return
	var sobrou = false
	for tipo in lapide.recursos.keys():
		lapide.recursos[tipo] -= adicionar_recurso(tipo, int(lapide.recursos[tipo]))
		if lapide.recursos[tipo] > 0:
			sobrou = true
		else:
			lapide.recursos.erase(tipo)
	for id in lapide.ferramentas:
		if not tem_ferramenta(id):
			ferramentas.append(id)
	lapide.ferramentas.clear()
	if sobrou:
		avisar("Mochila cheia: o resto continua na lápide")
	else:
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

# Quanto ainda cabe na mochila desse recurso
func espaco(tipo: String) -> int:
	return maxi(LIMITE_CARREGAR - recursos.get(tipo, 0), 0)

# Põe na mochila até o limite. Retorna quanto coube (o resto fica de fora).
func adicionar_recurso(tipo: String, quantidade: int = 1) -> int:
	var coube = mini(quantidade, espaco(tipo))
	recursos[tipo] = recursos.get(tipo, 0) + coube
	return coube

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
	match id:
		"casa": return Moradia.casa_comprada
		"bau": return Moradia.tem_melhoria("bau")
	return sabe(id)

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
	if espaco("barra_ferro") == 0:
		avisar("Mochila cheia de barras de ferro")
		return false
	if not gastar_energia(FUNDIR_ENERGIA):
		avisar("Cansado demais para fundir!")
		return false
	gastar_recursos(FUNDIR_CUSTO)
	adicionar_recurso("barra_ferro", 1)
	avisar("+1 Barra de ferro")
	return true

# Começo de um dia novo (dormindo, desmaiando ou renascendo)
func _novo_dia():
	Empresas.novo_dia()
	Moradia.novo_dia()
	Servicos.novo_dia()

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
	Empresas.trabalhar(hora, fim)
	hora = fim
	fome = clamp(fome - FOME_POR_SEGUNDO * segundos, 0.0, 100.0)
	energia = clamp(energia + Moradia.energia_cochilo(), 0.0, 100.0)
	if fome > 0.0:
		vida = min(vida + VIDA_COCHILO, VIDA_MAX)

# Passa a noite: energia cheia (ou só metade, se desmaiou),
# um pouco mais de fome e começa um novo dia. Vida enche se não estiver faminto.
func dormir(foi_desmaio: bool = false):
	energia = ENERGIA_AO_DESMAIAR if foi_desmaio else 100.0
	if fome > 0.0:
		vida = VIDA_MAX
	fome = clamp(fome - Moradia.fome_ao_dormir(), 0.0, 100.0)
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
	lapides.clear()
	raiz_derrotada = false
	montado = false
	Empresas.reiniciar()
	Moradia.reiniciar()
	Servicos.reiniciar()  # por último: o quadro sorteia com base no que foi zerado acima

# Hora no formato "06:00", de 10 em 10 minutos como num relógio de jogo
func hora_texto() -> String:
	var minutos = int(hora) % (24 * 60)
	return "%02d:%02d" % [minutos / 60, (minutos % 60) / 10 * 10]

func avisar(texto: String):
	aviso.emit(texto)

# --- Save ---

func salvar():
	var dados = {
		"versao": SAVE_VERSAO,
		"dia": dia,
		"fome": fome,
		"energia": energia,
		"vida": vida,
		"dinheiro": dinheiro,
		"recursos": recursos,
		"conhecimentos": conhecimentos,
		"construcoes": construcoes,
		"ferramentas": ferramentas,
		"lapides": lapides,
		"raiz_derrotada": raiz_derrotada,
	}
	Servicos.salvar_em(dados)
	Moradia.salvar_em(dados)
	Empresas.salvar_em(dados)
	# Escreve num arquivo ao lado e só depois troca: se o jogo fechar no meio,
	# o save anterior continua inteiro
	var temporario = SAVE_PATH + ".tmp"
	var arquivo = FileAccess.open(temporario, FileAccess.WRITE)
	if arquivo == null:
		push_warning("Não deu para salvar: %s" % error_string(FileAccess.get_open_error()))
		return
	arquivo.store_string(JSON.stringify(dados, "	"))
	arquivo.close()
	DirAccess.rename_absolute(temporario, SAVE_PATH)

func carregar():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var dados = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(dados) != TYPE_DICTIONARY:
		push_warning("Save corrompido, começando do zero")
		return
	dados = _migrar_save(dados)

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
	Servicos.carregar_de(dados)
	Moradia.carregar_de(dados)  # depois do dia: save sem aluguel usa o dia salvo
	Empresas.carregar_de(dados)
	hora = HORA_ACORDAR
	carregou_save = true

# Converte um save de formato antigo para o atual, um passo de cada vez.
# Saves sem "versao" são da versão 1 (o campo existe desde ela).
func _migrar_save(dados: Dictionary) -> Dictionary:
	var versao = int(dados.get("versao", 1))
	if versao > SAVE_VERSAO:
		push_warning("Save de uma versão mais nova do jogo (%d > %d): carregando o que der" % [versao, SAVE_VERSAO])
	# 1 → 2: a serraria tinha chaves soltas; virou uma empresa em "empresas"
	if versao < 2:
		dados["empresas"] = {"serraria": {
			"estoque": dados.get("serraria_estoque", 0),
			"caixa": dados.get("serraria_caixa", 0),
			"funcionarios": 1 if dados.get("funcionario", false) else 0,
			"melhorias": [],
		}}
		versao = 2
	dados.versao = SAVE_VERSAO
	return dados

func apagar_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
