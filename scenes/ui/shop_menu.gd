extends CanvasLayer

# O que a loja vende: nome, preço e quanto tira de fome
const COMIDAS = [
	{"nome": "Pão", "preco": 5, "sacia": 15},
	{"nome": "Marmita", "preco": 15, "sacia": 50},
]

# Botões de venda de cada recurso: texto -> quantidade (-1 = tudo)
const LOTES = [["1", 1], ["5", 5], ["Tudo", -1]]

@onready var dinheiro_label: Label = %DinheiroLabel
@onready var aviso_label: Label = %AvisoLabel
@onready var venda: VBoxContainer = %Venda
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

func open():
	aviso_label.text = ""
	_atualizar()
	show()
	get_tree().paused = true  # o mundo para enquanto o menu está aberto

func close():
	hide()
	get_tree().paused = false

# Uma linha por recurso: "Madeira: 7  ($4 cada)   [1] [5] [Tudo]"
func _montar_venda():
	for filho in venda.get_children():
		venda.remove_child(filho)
		filho.queue_free()

	for tipo in Status.PRECOS_VENDA:
		var tem = Status.recursos.get(tipo, 0)
		var linha = HBoxContainer.new()
		linha.add_theme_constant_override("separation", 6)

		var texto = Label.new()
		texto.text = "%s: %d  ($%d cada)" % [Status.nome_recurso(tipo), tem, Status.PRECOS_VENDA[tipo]]
		texto.add_theme_font_size_override("font_size", 18)
		texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(texto)

		for lote in LOTES:
			var botao = Button.new()
			botao.text = lote[0]
			botao.add_theme_font_size_override("font_size", 16)
			botao.custom_minimum_size.x = 44
			botao.disabled = tem == 0
			var quantidade = tem if lote[1] == -1 else lote[1]
			botao.pressed.connect(vender.bind(tipo, quantidade))
			linha.add_child(botao)

		venda.add_child(linha)

func vender(tipo: String, quantidade: int):
	var antes = Status.recursos.get(tipo, 0)
	var ganho = Status.vender(tipo, quantidade)
	var vendidos = antes - Status.recursos.get(tipo, 0)
	aviso_label.text = "Vendeu %d %s por $%d" % [vendidos, Status.nome_recurso(tipo).to_lower(), ganho]
	_atualizar()

func comprar(comida: Dictionary):
	if Status.gastar_dinheiro(comida.preco):
		Status.comer(comida.sacia)
		aviso_label.text = "Comeu: " + comida.nome
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_atualizar()

func _atualizar():
	dinheiro_label.text = "Dinheiro: $%d" % Status.dinheiro
	_montar_venda()

func _unhandled_input(event):
	# Esc fecha o menu
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
