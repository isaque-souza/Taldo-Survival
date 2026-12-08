extends CanvasLayer

# Menu da imobiliária: situação do aluguel, pagar a dívida e comprar a casa
# própria. O mundo para enquanto está aberto.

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

	_texto("Dinheiro: $%d" % Status.dinheiro)
	itens.add_child(HSeparator.new())

	if Moradia.casa_construida:
		_texto("Você mora na casa própria. Sem aluguel!")
		itens.add_child(HSeparator.new())
		_texto("Melhorias da casa")
		for id in Moradia.MELHORIAS_CASA:
			var m = Moradia.MELHORIAS_CASA[id]
			if Moradia.tem_melhoria(id):
				_texto("✓ %s" % m.nome)
			else:
				_botao("%s  ($%d)" % [m.nome, m.preco], comprar_melhoria.bind(id), Status.dinheiro < m.preco)
			_dica(Moradia.descricao_melhoria(id))
		return

	# Aluguel
	_texto(Moradia.moradia_texto())
	if Moradia.divida > 0:
		_botao("Pagar a dívida ($%d)" % Moradia.divida, pagar, Status.dinheiro < Moradia.divida)
		if Moradia.despejado:
			_dica("Despejado: a cama só volta a funcionar depois de pagar.")
		else:
			_dica("Cada manhã de atraso soma $%d. Com %d manhãs, despejo." % [Moradia.MULTA_ATRASO, Moradia.DIAS_ATE_DESPEJO])
	else:
		_dica("O aluguel sai do seu bolso a cada %d dias, de manhã,\ne sobe $%d a cada cobrança. A casa própria acaba com ele." % [Moradia.ALUGUEL_DIAS, Moradia.ALUGUEL_AUMENTO])

	# Casa própria
	itens.add_child(HSeparator.new())
	if Moradia.casa_comprada:
		_texto("Casa comprada!")
		_dica("Construa com B: %s.\nPronta, o aluguel acaba e você dorme lá." % Status.custo_texto(Status.CONSTRUCOES.casa.custo))
	else:
		_botao("Comprar a casa própria ($%d)" % Moradia.CASA_PRECO, comprar,
			Status.dinheiro < Moradia.CASA_PRECO or Moradia.divida > 0)
		_dica("Depois de comprar, construa com B onde quiser (%s).\nSem aluguel, e a noite em casa custa menos fome." % Status.custo_texto(Status.CONSTRUCOES.casa.custo))

func _texto(t: String):
	var label = Label.new()
	label.text = t
	label.add_theme_font_size_override("font_size", 18)
	itens.add_child(label)

func _dica(t: String):
	var label = Label.new()
	label.text = t
	label.add_theme_font_size_override("font_size", 14)
	label.modulate = Color(1, 1, 1, 0.7)
	itens.add_child(label)

func _botao(t: String, acao: Callable, desativado: bool = false):
	var botao = Button.new()
	botao.text = t
	botao.disabled = desativado
	botao.add_theme_font_size_override("font_size", 20)
	botao.pressed.connect(acao)
	itens.add_child(botao)

func pagar():
	aviso_label.text = "Dívida paga!" if Moradia.pagar_divida() else "Dinheiro insuficiente!"
	_montar_lista()

func comprar():
	if Moradia.comprar_casa():
		aviso_label.text = "Casa comprada! Agora construa com B"
	elif Moradia.divida > 0:
		aviso_label.text = "Pague a dívida do aluguel primeiro"
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_montar_lista()

func comprar_melhoria(id: String):
	if Moradia.comprar_melhoria(id):
		var nome = Moradia.MELHORIAS_CASA[id].nome
		aviso_label.text = ("Comprou: %s! Construa com B" if id == "bau" else "Comprou: %s!") % nome
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_montar_lista()

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
