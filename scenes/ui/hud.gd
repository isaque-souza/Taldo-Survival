extends CanvasLayer

# O "%" pega o nó pelo nome único na cena, não importa onde ele esteja
@onready var dia_label: Label = %DiaLabel
@onready var fome_bar: ProgressBar = %FomeBar
@onready var energia_bar: ProgressBar = %EnergiaBar
@onready var dinheiro_label: Label = %DinheiroLabel
@onready var madeira_label: Label = %MadeiraLabel
@onready var stone_label: Label = %StoneLabel

func _process(_delta):
	# Lê o Status (autoload) todo frame e atualiza a tela
	dia_label.text = "Dia %d · %s" % [Status.dia, Status.hora_texto()]
	fome_bar.value = Status.fome
	energia_bar.value = Status.energia
	dinheiro_label.text = "Dinheiro: $" + str(Status.dinheiro)
	madeira_label.text = "Madeira: " + str(Status.recursos["madeira"])
	stone_label.text = "Pedras: " + str(Status.recursos["pedra"])
