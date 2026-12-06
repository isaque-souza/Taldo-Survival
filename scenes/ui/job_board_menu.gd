extends CanvasLayer

# Menu do quadro de serviços: lista os serviços do dia (Status.servicos_do_dia).
# Encomenda: entrega aqui e recebe na hora. Capinar: aceita aqui e recebe
# quando cortar o último tufo do lote.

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
	get_tree().paused = true

func close():
	hide()
	get_tree().paused = false

func _montar_lista():
	for filho in itens.get_children():
		itens.remove_child(filho)
		filho.queue_free()

	if Status.servicos_do_dia.is_empty():
		var vazio = Label.new()
		vazio.text = "Nenhum serviço hoje.\nVolte amanhã."
		vazio.add_theme_font_size_override("font_size", 18)
		vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		itens.add_child(vazio)

	for id in Status.servicos_do_dia:
		var info = Status.SERVICOS[id]
		var botao = Button.new()
		botao.add_theme_font_size_override("font_size", 20)
		var detalhe = Label.new()
		detalhe.add_theme_font_size_override("font_size", 14)
		detalhe.modulate = Color(1, 1, 1, 0.7)

		if info.tipo == "encomenda":
			botao.text = "%s  ($%d)" % [info.nome, info.pagamento]
			botao.pressed.connect(entregar.bind(id))
			detalhe.text = "Entregar aqui: " + Status.custo_texto(info.pede)
		elif id == Status.servico_ativo:
			botao.text = "%s  (em andamento)" % info.nome
			botao.disabled = true
			detalhe.text = "Faltam %d tufos de mato no lote. Paga $%d ao terminar" % [
				Status.mato_restante, info.pagamento]
		else:
			botao.text = "%s  ($%d)" % [info.nome, info.pagamento]
			botao.pressed.connect(aceitar.bind(id))
			botao.disabled = Status.servico_ativo != ""
			detalhe.text = "Aceitar e cortar o mato do lote (precisa de foice)"
			if Status.servico_ativo != "":
				detalhe.text = "Termine o serviço em andamento primeiro"
		itens.add_child(botao)
		itens.add_child(detalhe)

	dinheiro_label.text = "Dinheiro: $%d" % Status.dinheiro

func entregar(id: String):
	var info = Status.SERVICOS[id]
	if Status.entregar_encomenda(id):
		aviso_label.text = "Entregue! +$%d" % info.pagamento
	else:
		aviso_label.text = "Falta: " + Status.custo_texto(info.pede)
	_montar_lista()

func aceitar(id: String):
	if Status.aceitar_servico(id):
		aviso_label.text = "Aceito! O mato apareceu no lote"
	_montar_lista()

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
