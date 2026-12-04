extends CanvasLayer

# O "%" pega o nó pelo nome único na cena, não importa onde ele esteja
@onready var fome_bar: ProgressBar = %FomeBar
@onready var energia_bar: ProgressBar = %EnergiaBar
@onready var dinheiro_label: Label = %DinheiroLabel
@onready var stone_label: Label = %StoneLabel

func _ready():
	var player = get_tree().get_first_node_in_group("player")

	if player:
		player.stones_changed.connect(update_stones)

func _process(_delta):
	# Lê o Status (autoload) todo frame e atualiza a tela
	fome_bar.value = Status.fome
	energia_bar.value = Status.energia
	dinheiro_label.text = "Dinheiro: $" + str(Status.dinheiro)

func update_stones(amount: int):
	stone_label.text = "Pedras: " + str(amount)
