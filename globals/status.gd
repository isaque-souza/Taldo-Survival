extends Node

# Avisa quem estiver ouvindo (a tela de game over) que a fome zerou
signal morreu
# Passou das 2:00 sem dormir: a cama cuida de levar o player de volta
signal desmaiou
# Mensagem curta para mostrar na tela (o HUD escuta)
signal aviso(texto: String)

# Quanto cai por segundo
const FOME_POR_SEGUNDO = 0.2  # zera em ~8 min (antes 0.5: ~3 min)
const ENERGIA_POR_SEGUNDO = 0.2

# Relógio: quantos minutos do jogo passam a cada segundo real
const MINUTOS_POR_SEGUNDO = 2.0
const HORA_ACORDAR = 6 * 60  # 6:00, em minutos
const HORA_PODE_DORMIR = 18 * 60  # a cama só aceita a partir das 18:00...
const ENERGIA_CANSADO = 20.0  # ...ou se a energia estiver abaixo disso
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
}

var fome: float = 100.0
var energia: float = 100.0
var dinheiro: int = 0
var dia: int = 1
# Minutos desde a meia-noite do dia atual. Passa de 1440 depois da meia-noite
# (ex.: 1500 = 1:00 da madrugada), até você dormir.
var hora: float = HORA_ACORDAR
var morto: bool = false
var _desmaio_avisado: bool = false
# true quando a partida veio de um save (o player começa ao lado da cama)
var carregou_save: bool = false

# Inventário: tipo do recurso -> quantidade
var recursos: Dictionary = {
	"madeira": 0,
	"pedra": 0,
}

func _ready():
	carregar()

func _process(delta):
	if morto:
		return

	hora += MINUTOS_POR_SEGUNDO * delta
	fome -= FOME_POR_SEGUNDO * delta
	energia -= ENERGIA_POR_SEGUNDO * delta

	fome = clamp(fome, 0.0, 100.0)
	energia = clamp(energia, 0.0, 100.0)
	_checar_morte()

	if hora >= HORA_DESMAIO and not _desmaio_avisado and not morto:
		_desmaio_avisado = true
		desmaiou.emit()

func _checar_morte():
	if fome <= 0.0 and not morto:
		morto = true
		apagar_save()  # morreu: a próxima partida começa do zero
		morreu.emit()

# Tenta gastar energia. Retorna false se não tiver o suficiente.
func gastar_energia(quantidade: float) -> bool:
	if energia < quantidade:
		return false
	energia -= quantidade
	return true

func adicionar_recurso(tipo: String, quantidade: int = 1):
	recursos[tipo] = recursos.get(tipo, 0) + quantidade

# Vende todo o inventário. Retorna quanto ganhou.
func vender_tudo() -> int:
	var ganho = 0
	for tipo in recursos:
		ganho += recursos[tipo] * PRECOS_VENDA.get(tipo, 0)
		recursos[tipo] = 0
	dinheiro += ganho
	return ganho

# Tenta pagar. Retorna false se não tiver dinheiro.
func gastar_dinheiro(quantidade: int) -> bool:
	if dinheiro < quantidade:
		return false
	dinheiro -= quantidade
	return true

func comer(quanto_sacia: float):
	fome = clamp(fome + quanto_sacia, 0.0, 100.0)

func pode_dormir() -> bool:
	return hora >= HORA_PODE_DORMIR or energia < ENERGIA_CANSADO

# Passa a noite: energia cheia (ou só metade, se desmaiou),
# um pouco mais de fome e começa um novo dia
func dormir(foi_desmaio: bool = false):
	energia = ENERGIA_AO_DESMAIAR if foi_desmaio else 100.0
	fome = clamp(fome - FOME_AO_DORMIR, 0.0, 100.0)
	dia += 1
	hora = HORA_ACORDAR
	_desmaio_avisado = false
	_checar_morte()
	if not morto:
		salvar()

# Volta tudo ao começo para uma partida nova
func reiniciar():
	fome = 100.0
	energia = 100.0
	dinheiro = 0
	dia = 1
	hora = HORA_ACORDAR
	_desmaio_avisado = false
	carregou_save = false
	morto = false
	for tipo in recursos:
		recursos[tipo] = 0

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
		"dinheiro": dinheiro,
		"recursos": recursos,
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
	dinheiro = int(dados.get("dinheiro", 0))
	for tipo in recursos:
		recursos[tipo] = int(dados.get("recursos", {}).get(tipo, 0))
	hora = HORA_ACORDAR
	carregou_save = true

func apagar_save():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
