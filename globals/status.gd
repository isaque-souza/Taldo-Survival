extends Node

# Avisa quem estiver ouvindo (a tela de game over) que a fome zerou
signal morreu

# Quanto cai por segundo
const FOME_POR_SEGUNDO = 0.2  # zera em ~8 min (antes 0.5: ~3 min)
const ENERGIA_POR_SEGUNDO = 0.2

# Relógio: quantos minutos do jogo passam a cada segundo real
const MINUTOS_POR_SEGUNDO = 2.0
const HORA_ACORDAR = 6 * 60  # 6:00, em minutos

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

# Inventário: tipo do recurso -> quantidade
var recursos: Dictionary = {
	"madeira": 0,
	"pedra": 0,
}

func _process(delta):
	if morto:
		return

	hora += MINUTOS_POR_SEGUNDO * delta
	fome -= FOME_POR_SEGUNDO * delta
	energia -= ENERGIA_POR_SEGUNDO * delta

	fome = clamp(fome, 0.0, 100.0)
	energia = clamp(energia, 0.0, 100.0)
	_checar_morte()

func _checar_morte():
	if fome <= 0.0 and not morto:
		morto = true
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

# Passa a noite: energia cheia, um pouco mais de fome e começa um novo dia
func dormir():
	energia = 100.0
	fome = clamp(fome - FOME_AO_DORMIR, 0.0, 100.0)
	dia += 1
	hora = HORA_ACORDAR
	_checar_morte()

# Volta tudo ao começo para uma partida nova
func reiniciar():
	fome = 100.0
	energia = 100.0
	dinheiro = 0
	dia = 1
	hora = HORA_ACORDAR
	morto = false
	for tipo in recursos:
		recursos[tipo] = 0

# Hora no formato "06:00", de 10 em 10 minutos como num relógio de jogo
func hora_texto() -> String:
	var minutos = int(hora) % (24 * 60)
	return "%02d:%02d" % [minutos / 60, (minutos % 60) / 10 * 10]
