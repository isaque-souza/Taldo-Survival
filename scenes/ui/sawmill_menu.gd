extends CanvasLayer

# Menu da serraria: serrar na mão, estoque de madeira para o funcionário,
# contratar/demitir e recolher o caixa. O mundo para enquanto está aberto.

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

	_texto("Você tem: %d madeira, %d tábua  ·  Dinheiro: $%d" % [
		Status.recursos.madeira, Status.recursos.tabua, Status.dinheiro])
	_botao("Serrar 1 madeira  (%d de energia)" % Empresas.SERRAR_ENERGIA, serrar,
		Status.recursos.madeira < 1)
	_dica("Tábua vale $%d na loja; madeira, $%d" % [Status.PRECOS_VENDA.tabua, Status.PRECOS_VENDA.madeira])

	itens.add_child(HSeparator.new())
	_texto("Estoque: %d madeira  ·  Caixa: $%d" % [Empresas.serraria_estoque, Empresas.serraria_caixa])
	_botao("Deixar toda a madeira no estoque", depositar, Status.recursos.madeira < 1)
	_botao("Pegar a madeira do estoque", retirar, Empresas.serraria_estoque < 1)
	_botao("Recolher o caixa ($%d)" % Empresas.serraria_caixa, recolher, Empresas.serraria_caixa < 1)

	itens.add_child(HSeparator.new())
	if Empresas.funcionario:
		_texto("Funcionário: contratado (hoje: %d tábuas)" % Empresas.tabuas_hoje)
		_botao("Demitir", demitir)
	else:
		_texto("Funcionário: nenhum")
		_botao("Contratar  ($%d por dia)" % Empresas.SALARIO_FUNCIONARIO, contratar,
			Status.dinheiro < Empresas.SALARIO_FUNCIONARIO)
	_dica("Das 8:00 às 17:00 serra %d tábuas por hora do estoque e vende.\nO salário sai do caixa (ou do seu bolso) a cada manhã." % Empresas.FUNCIONARIO_TABUAS_POR_HORA)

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
	if Empresas.serrar():
		aviso_label.text = "+1 Tábua"
	else:
		aviso_label.text = "Cansado demais para serrar!" if Status.recursos.madeira > 0 else "Sem madeira"
	_montar_lista()

func depositar():
	aviso_label.text = "Deixou %d madeira no estoque" % Empresas.depositar_madeira()
	_montar_lista()

func retirar():
	aviso_label.text = "Pegou %d madeira" % Empresas.retirar_madeira()
	_montar_lista()

func recolher():
	aviso_label.text = "Recolheu $%d" % Empresas.recolher_caixa()
	_montar_lista()

func contratar():
	if Empresas.contratar():
		aviso_label.text = "Contratado! Primeiro dia pago: $%d" % Empresas.SALARIO_FUNCIONARIO
	else:
		aviso_label.text = "Dinheiro insuficiente!"
	_montar_lista()

func demitir():
	Empresas.demitir()
	aviso_label.text = "O funcionário foi embora"
	_montar_lista()

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
