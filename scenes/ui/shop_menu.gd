extends CanvasLayer

# O que a loja vende: nome, preço e quanto tira de fome
const COMIDAS = [
	{"nome": "Pão", "preco": 5, "sacia": 15},
	{"nome": "Marmita", "preco": 15, "sacia": 50},
]

@onready var venda_label: Label = %VendaLabel
@onready var dinheiro_label: Label = %DinheiroLabel
@onready var aviso_label: Label = %AvisoLabel
@onready var itens: VBoxContainer = %Itens
@onready var fechar_button: Button = %FecharButton

func _ready():
	hide()
	fechar_button.pressed.connect(close)

	# Cria um botão para cada comida da lista
	for comida in COMIDAS:
		var botao = Button.new()
		botao.text = "%s  ($%d, +%d fome)" % [comida.nome, comida.preco, comida.sacia]
		botao.add_theme_font_size_override("font_size", 20)
		botao.pressed.connect(comprar.bind(comida))
		itens.add_child(botao)

func open(ganho: int):
	if ganho > 0:
		venda_label.text = "Você vendeu tudo por $%d." % ganho
	else:
		venda_label.text = "Nada para vender."
	aviso_label.text = ""
	_atualizar_dinheiro()
	show()
	get_tree().paused = true  # o mundo para enquanto o menu está aberto

func close():
	hide()
	get_tree().paused = false

func comprar(comida: Dictionary):
	if Status.gastar_dinheiro(comida.preco):
		Status.comer(comida.sacia)
		aviso_label.text = "Comeu: " + comida.nome
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_atualizar_dinheiro()

func _atualizar_dinheiro():
	dinheiro_label.text = "Dinheiro: $%d" % Status.dinheiro

func _unhandled_input(event):
	# Esc fecha o menu
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
