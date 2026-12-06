extends CanvasLayer

# Menu da Escola de Ofícios: lista os conhecimentos à venda (Status.CONHECIMENTOS)

@onready var dinheiro_label: Label = %DinheiroLabel
@onready var aviso_label: Label = %AvisoLabel
@onready var itens: VBoxContainer = %Itens
@onready var fechar_button: Button = %FecharButton

func _ready():
	hide()
	fechar_button.pressed.connect(close)

func open():
	aviso_label.text = ""
	_montar_lista()
	show()
	get_tree().paused = true  # o mundo para enquanto o menu está aberto

func close():
	hide()
	get_tree().paused = false

# Refaz os botões toda vez, para refletir o que já foi aprendido
func _montar_lista():
	for filho in itens.get_children():
		itens.remove_child(filho)
		filho.queue_free()

	for id in Status.CONHECIMENTOS:
		var info = Status.CONHECIMENTOS[id]
		var botao = Button.new()
		botao.add_theme_font_size_override("font_size", 20)
		if Status.sabe(id):
			botao.text = "%s  (aprendido)" % info.nome
			botao.disabled = true
		else:
			botao.text = "%s  ($%d)" % [info.nome, info.preco]
			botao.pressed.connect(comprar.bind(id))
		itens.add_child(botao)

		var descricao = Label.new()
		descricao.text = info.descricao
		descricao.add_theme_font_size_override("font_size", 14)
		descricao.modulate = Color(1, 1, 1, 0.7)
		itens.add_child(descricao)

	dinheiro_label.text = "Dinheiro: $%d" % Status.dinheiro

func comprar(id: String):
	var info = Status.CONHECIMENTOS[id]
	if Status.aprender(id):
		aviso_label.text = "Aprendeu: " + info.nome
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_montar_lista()

func _unhandled_input(event):
	# Esc fecha o menu
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
