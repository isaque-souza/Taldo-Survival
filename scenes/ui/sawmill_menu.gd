extends CanvasLayer

# Menu da serraria: serrar na mão, estoque de madeira para o funcionário,
# contratar/demitir, recolher o caixa e comprar melhorias. O mundo para enquanto está aberto.

const EMPRESA = "serraria"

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

	var e = Empresas.info(EMPRESA)
	var est = Empresas.estado(EMPRESA)
	_texto("Você tem: %d madeira, %d tábua  ·  Dinheiro: $%d" % [
		Status.recursos.madeira, Status.recursos.tabua, Status.dinheiro])
	_botao("Serrar 1 madeira  (%d de energia)" % e.energia_na_mao, serrar,
		Status.recursos.madeira < 1)
	_dica("Tábua vale $%d na loja; madeira, $%d" % [Status.PRECOS_VENDA.tabua, Status.PRECOS_VENDA.madeira])

	itens.add_child(HSeparator.new())
	_texto("Estoque: %d madeira  ·  Caixa: $%d" % [est.estoque, est.caixa])
	_botao("Deixar toda a madeira no estoque", depositar, Status.recursos.madeira < 1)
	_botao("Pegar a madeira do estoque", retirar, est.estoque < 1)
	var troco = Empresas.troco(EMPRESA)
	_botao("Recolher o caixa ($%d)" % maxi(est.caixa - troco, 0), recolher, est.caixa <= troco)
	if troco > 0:
		_dica("Ficam $%d no caixa para o fornecedor comprar madeira" % troco)

	itens.add_child(HSeparator.new())
	var vagas = Empresas.vagas(EMPRESA)
	_texto("Funcionários: %d de %d  (hoje: %d tábuas)" % [est.funcionarios, vagas, est.feitos_hoje])
	if est.funcionarios < vagas:
		_botao("Contratar  ($%d por dia)" % e.salario, contratar, Status.dinheiro < e.salario)
	if est.funcionarios > 0:
		_botao("Demitir um", demitir)
	var por_hora = Empresas.producao_por_hora(EMPRESA) if est.funcionarios > 0 else e.por_hora
	_dica("Das 8:00 às 17:00 serram %s tábuas por hora do estoque e vendem.
O salário sai do caixa (ou do seu bolso) a cada manhã." % (str(int(por_hora)) if is_equal_approx(por_hora, roundf(por_hora)) else "%.1f" % por_hora))

	itens.add_child(HSeparator.new())
	_texto("Melhorias")
	for id in e.melhorias:
		var m = e.melhorias[id]
		if Empresas.tem_melhoria(EMPRESA, id):
			_texto("✓ %s" % m.nome)
		else:
			_botao("%s  ($%d)" % [m.nome, m.preco], comprar_melhoria.bind(id), Status.dinheiro < m.preco)
		_dica(m.descricao)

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

func serrar():
	if Empresas.produzir_na_mao(EMPRESA):
		aviso_label.text = "+1 Tábua"
	else:
		aviso_label.text = "Cansado demais para serrar!" if Status.recursos.madeira > 0 else "Sem madeira"
	_montar_lista()

func depositar():
	aviso_label.text = "Deixou %d madeira no estoque" % Empresas.depositar(EMPRESA)
	_montar_lista()

func retirar():
	aviso_label.text = "Pegou %d madeira" % Empresas.retirar(EMPRESA)
	_montar_lista()

func recolher():
	aviso_label.text = "Recolheu $%d" % Empresas.recolher_caixa(EMPRESA)
	_montar_lista()

func contratar():
	if Empresas.contratar(EMPRESA):
		aviso_label.text = "Contratado! Primeiro dia pago: $%d" % Empresas.info(EMPRESA).salario
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_montar_lista()

func demitir():
	Empresas.demitir(EMPRESA)
	aviso_label.text = "Um funcionário foi embora"
	_montar_lista()

func comprar_melhoria(id: String):
	if Empresas.comprar_melhoria(EMPRESA, id):
		aviso_label.text = "Comprou: %s!" % Empresas.info(EMPRESA).melhorias[id].nome
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_montar_lista()

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
