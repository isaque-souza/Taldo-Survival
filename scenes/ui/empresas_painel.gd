extends CanvasLayer

# Painel "Minhas empresas": Q abre e fecha (Esc também fecha). Mostra, sem
# precisar ir até lá, o estoque, o caixa e os funcionários de cada empresa
# construída. Só mostra: recolher o caixa e abastecer continuam sendo na empresa.

@onready var aviso_label: Label = %AvisoLabel
@onready var itens: VBoxContainer = %Itens
@onready var fechar_button: Button = %FecharButton

func _ready():
	hide()
	fechar_button.pressed.connect(close)

func _unhandled_input(event):
	if event.is_action_pressed("empresas"):
		if visible:
			close()
		elif not get_tree().paused:  # não abre por cima de outro menu
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()

func open():
	aviso_label.text = ""
	_montar_lista()
	show()
	get_tree().paused = true

func close():
	hide()
	get_tree().paused = false

func _construida(id: String) -> bool:
	for c in Status.construcoes:
		if c.id == id:
			return true
	return false

func _montar_lista():
	for filho in itens.get_children():
		itens.remove_child(filho)
		filho.queue_free()

	var alguma = false
	for id in Empresas.EMPRESAS:
		if not _construida(id):
			continue
		if alguma:
			itens.add_child(HSeparator.new())
		alguma = true
		var e = Empresas.info(id)
		var est = Empresas.estado(id)
		var saida = Status.nome_recurso(e.saida).to_lower()
		_texto(e.nome, 22)
		_texto("Caixa: $%d  ·  Estoque: %d %s" % [est.caixa, est.estoque, Status.nome_recurso(e.entrada).to_lower()])
		_texto("Funcionários: %d de %d  ·  Salários: $%d por dia" % [est.funcionarios, Empresas.vagas(id), Empresas.salarios(id)])
		if est.funcionarios > 0:
			var por_hora = Empresas.producao_por_hora(id)
			# 9 horas de trabalho por dia, vendendo cada unidade pelo preço da loja
			var por_dia = por_hora * (Empresas.HORA_SAIDA - Empresas.HORA_ENTRADA) / 60.0
			_texto("Hoje: %d %s  ·  Ritmo: %s por hora" % [est.feitos_hoje, _plural(saida, est.feitos_hoje), _num(por_hora)])
			_dica("Dia cheio: ~%d %s = $%d no caixa, antes dos salários" % [por_dia, _plural(saida, int(por_dia)), por_dia * Status.PRECOS_VENDA[e.saida]])
			if est.estoque == 0 and not Empresas.compra_entrada(id):
				_dica("Sem estoque: os funcionários estão parados")
		var compradas = []
		for m in est.melhorias:
			compradas.append(e.melhorias[m].nome)
		_dica("Melhorias: %s" % (", ".join(compradas) if not compradas.is_empty() else "nenhuma (compre no menu da empresa)"))

	if not alguma:
		_texto("Você ainda não tem empresa.")
		_dica("Compre a licença de serraria na Escola de Ofícios e construa com B.")

# "8" em vez de "8.0"; meio-termo como 2.5 continua com a casa decimal
func _num(x: float) -> String:
	return str(int(x)) if is_equal_approx(x, roundf(x)) else "%.1f" % x

# Plural só da primeira palavra: "tábua" → "tábuas", "barra de ferro" → "barras de ferro"
func _plural(nome: String, n: int) -> String:
	if n == 1:
		return nome
	var partes = nome.split(" ", true, 1)
	partes[0] += "s"
	return " ".join(partes)

func _texto(t: String, tamanho: int = 18):
	var label = Label.new()
	label.text = t
	label.add_theme_font_size_override("font_size", tamanho)
	itens.add_child(label)

func _dica(t: String):
	var label = Label.new()
	label.text = t
	label.add_theme_font_size_override("font_size", 14)
	label.modulate = Color(1, 1, 1, 0.7)
	itens.add_child(label)
