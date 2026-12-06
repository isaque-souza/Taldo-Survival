extends CanvasLayer

# Menu da mesa de trabalho: fabrica as ferramentas cuja receita o jogador
# já aprendeu na Escola de Ofícios (Status.FERRAMENTAS)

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

func _montar_lista():
	for filho in itens.get_children():
		itens.remove_child(filho)
		filho.queue_free()

	var alguma = false
	for id in Status.FERRAMENTAS:
		if not Status.sabe(id):
			continue
		alguma = true
		var info = Status.FERRAMENTAS[id]
		var botao = Button.new()
		botao.add_theme_font_size_override("font_size", 20)
		if Status.tem_ferramenta(id):
			botao.text = "%s  (você já tem)" % info.nome
			botao.disabled = true
		else:
			botao.text = "%s  (%s)" % [info.nome, Status.custo_texto(info.custo)]
			botao.pressed.connect(fabricar.bind(id))
		itens.add_child(botao)

		var efeito = Label.new()
		efeito.text = info.efeito
		efeito.add_theme_font_size_override("font_size", 14)
		efeito.modulate = Color(1, 1, 1, 0.7)
		itens.add_child(efeito)

	if not alguma:
		var vazio = Label.new()
		vazio.text = "Nenhuma receita ainda.\nAprenda na Escola de Ofícios."
		vazio.add_theme_font_size_override("font_size", 18)
		vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		itens.add_child(vazio)

func fabricar(id: String):
	var info = Status.FERRAMENTAS[id]
	if Status.fabricar(id):
		aviso_label.text = "Fabricou: " + info.nome
	else:
		aviso_label.text = "Faltam materiais: " + Status.custo_texto(info.custo)
	_montar_lista()

func _unhandled_input(event):
	# Esc fecha o menu
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
