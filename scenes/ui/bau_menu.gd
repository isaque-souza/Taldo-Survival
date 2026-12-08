extends CanvasLayer

# Menu do baú: uma linha por recurso, com o que você carrega e o que está
# guardado, e botões de guardar e pegar. O mundo para enquanto está aberto.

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
	get_tree().paused = true

func close():
	hide()
	get_tree().paused = false

func _montar_lista():
	for filho in itens.get_children():
		itens.remove_child(filho)
		filho.queue_free()

	_botao(itens, "Guardar tudo", guardar_tudo)
	_dica("Na mochila cabem %d de cada recurso; no baú, sem limite.\nO que está no baú não se perde ao morrer." % Status.LIMITE_CARREGAR)
	itens.add_child(HSeparator.new())

	for tipo in Status.recursos:
		var comigo = Status.recursos[tipo]
		var guardado = Moradia.bau.get(tipo, 0)
		if comigo == 0 and guardado == 0:
			continue
		var linha = HBoxContainer.new()
		var label = Label.new()
		label.text = "%s: %d com você · %d no baú" % [Status.nome_recurso(tipo), comigo, guardado]
		label.add_theme_font_size_override("font_size", 18)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(label)
		_botao(linha, "Guardar", guardar.bind(tipo), comigo == 0)
		_botao(linha, "Pegar", pegar.bind(tipo), guardado == 0 or Status.espaco(tipo) == 0)
		itens.add_child(linha)

func _dica(t: String):
	var label = Label.new()
	label.text = t
	label.add_theme_font_size_override("font_size", 14)
	label.modulate = Color(1, 1, 1, 0.7)
	itens.add_child(label)

func _botao(pai: Container, t: String, acao: Callable, desativado: bool = false):
	var botao = Button.new()
	botao.text = t
	botao.disabled = desativado
	botao.add_theme_font_size_override("font_size", 18)
	botao.pressed.connect(acao)
	pai.add_child(botao)

func guardar(tipo: String):
	aviso_label.text = "Guardou %d %s" % [Moradia.guardar(tipo), Status.nome_recurso(tipo).to_lower()]
	_montar_lista()

func pegar(tipo: String):
	aviso_label.text = "Pegou %d %s" % [Moradia.pegar(tipo), Status.nome_recurso(tipo).to_lower()]
	_montar_lista()

func guardar_tudo():
	aviso_label.text = "Guardou %d itens" % Moradia.guardar_tudo()
	_montar_lista()

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
