extends CanvasLayer

# O "%" pega o nó pelo nome único na cena, não importa onde ele esteja
@onready var dia_label: Label = %DiaLabel
@onready var fome_bar: ProgressBar = %FomeBar
@onready var energia_bar: ProgressBar = %EnergiaBar
@onready var dinheiro_label: Label = %DinheiroLabel
@onready var madeira_label: Label = %MadeiraLabel
@onready var stone_label: Label = %StoneLabel
@onready var minerio_label: Label = %MinerioLabel
@onready var aviso_label: Label = %AvisoLabel
@onready var ferramenta_label: Label = %FerramentaLabel

const AVISO_TEMPO = 2.0
var _aviso_tween: Tween

func _ready():
	aviso_label.modulate.a = 0.0
	Status.aviso.connect(_mostrar_aviso)

# Mostra a mensagem, espera um pouco e some devagar
func _mostrar_aviso(texto: String):
	aviso_label.text = texto
	aviso_label.modulate.a = 1.0
	if _aviso_tween:
		_aviso_tween.kill()  # aviso novo substitui o anterior
	_aviso_tween = create_tween()
	_aviso_tween.tween_interval(AVISO_TEMPO)
	_aviso_tween.tween_property(aviso_label, "modulate:a", 0.0, 0.5)

func _process(_delta):
	# Lê o Status (autoload) todo frame e atualiza a tela
	dia_label.text = "Dia %d · %s" % [Status.dia, Status.hora_texto()]
	fome_bar.value = Status.fome
	energia_bar.value = Status.energia
	dinheiro_label.text = "Dinheiro: $" + str(Status.dinheiro)
	madeira_label.text = "Madeira: " + str(Status.recursos["madeira"])
	stone_label.text = "Pedras: " + str(Status.recursos["pedra"])
	minerio_label.text = "Minério: " + str(Status.recursos["minerio"])

	var nomes = Status.ferramentas.map(func(id): return Status.FERRAMENTAS[id].nome)
	ferramenta_label.text = "Ferramentas: " + (", ".join(nomes) if nomes else "nenhuma")
