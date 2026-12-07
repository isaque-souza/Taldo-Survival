extends CanvasLayer

# Menu do quadro de serviços: lista os serviços do dia (Servicos.servicos_do_dia).
# Encomenda: entrega aqui e recebe na hora. Capinar: aceita aqui e recebe
# quando cortar o último tufo do lote. Entrega: aceita aqui e recebe na
# caixa de correio do destino, se chegar até as 18:00.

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

	if Servicos.servicos_do_dia.is_empty():
		var vazio = Label.new()
		vazio.text = "Nenhum serviço hoje.\nVolte amanhã."
		vazio.add_theme_font_size_override("font_size", 18)
		vazio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		itens.add_child(vazio)

	for id in Servicos.servicos_do_dia:
		var info = Servicos.SERVICOS[id]
		var botao = Button.new()
		botao.add_theme_font_size_override("font_size", 20)
		var detalhe = Label.new()
		detalhe.add_theme_font_size_override("font_size", 14)
		detalhe.modulate = Color(1, 1, 1, 0.7)

		if info.tipo == "encomenda":
			botao.text = "%s  ($%d)" % [info.nome, info.pagamento]
			botao.pressed.connect(entregar.bind(id))
			detalhe.text = "Entregar aqui: " + Status.custo_texto(info.pede)
		elif id == Servicos.servico_ativo:
			botao.text = "%s  (em andamento)" % info.nome
			botao.disabled = true
			if info.tipo == "capinar":
				detalhe.text = "Faltam %d tufos de mato no lote. Paga $%d ao terminar" % [
					Servicos.mato_restante, info.pagamento]
			elif info.tipo == "praga":
				detalhe.text = "Faltam %d slimes (floresta a leste). Paga $%d ao terminar" % [
					Servicos.slimes_restantes, info.pagamento]
			else:
				detalhe.text = "Leve o pacote até: %s (siga a seta). Prazo: 18:00" % 					Servicos.NOMES_DESTINOS[info.destino]
		else:
			botao.text = "%s  ($%d)" % [info.nome, info.pagamento]
			botao.pressed.connect(aceitar.bind(id))
			botao.disabled = Servicos.servico_ativo != ""
			if info.tipo == "capinar":
				detalhe.text = "Aceitar e cortar o mato do lote (precisa de foice)"
			elif info.tipo == "praga":
				detalhe.text = "Derrotar %d slimes na floresta a leste" % Servicos.PRAGA_SLIMES
			else:
				detalhe.text = "Levar um pacote de carroça até as 18:00"
			if Servicos.servico_ativo != "":
				detalhe.text = "Termine o serviço em andamento primeiro"
		itens.add_child(botao)
		itens.add_child(detalhe)

	dinheiro_label.text = "Dinheiro: $%d" % Status.dinheiro

func entregar(id: String):
	var info = Servicos.SERVICOS[id]
	if Servicos.entregar_encomenda(id):
		aviso_label.text = "Entregue! +$%d" % info.pagamento
	else:
		aviso_label.text = "Falta: " + Status.custo_texto(info.pede)
	_montar_lista()

func aceitar(id: String):
	if Servicos.aceitar_servico(id):
		if Servicos.SERVICOS[id].tipo == "capinar":
			aviso_label.text = "Aceito! O mato apareceu no lote"
		elif Servicos.SERVICOS[id].tipo == "praga":
			aviso_label.text = "Aceito! Os slimes ficam na floresta a leste"
		else:
			aviso_label.text = "Aceito! Siga a seta até o destino"
	else:
		aviso_label.text = "Não dá para aceitar agora (prazo das 18:00)"
	_montar_lista()

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
