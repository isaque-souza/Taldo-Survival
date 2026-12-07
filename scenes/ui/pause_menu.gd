extends CanvasLayer

# Pausa: Esc com o jogo rodando (nenhum outro menu aberto) abre;
# Esc de novo ou "Continuar" fecha.

const TELA_INICIAL = "res://scenes/ui/title_screen.tscn"

@onready var continuar: Button = %Continuar
@onready var configuracoes: Button = %Configuracoes
@onready var menu_inicial: Button = %MenuInicial
@onready var sair: Button = %Sair
@onready var settings = $SettingsMenu
@onready var caixa: Control = $Caixa

func _ready():
	hide()
	continuar.pressed.connect(close)
	configuracoes.pressed.connect(func():
		caixa.hide()
		settings.open())
	settings.fechado.connect(func():
		caixa.show()
		configuracoes.grab_focus())
	menu_inicial.pressed.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file(TELA_INICIAL))
	sair.pressed.connect(func(): get_tree().quit())

func open():
	caixa.show()
	show()
	get_tree().paused = true
	continuar.grab_focus()

func close():
	hide()
	get_tree().paused = false

func _unhandled_input(event):
	if not event.is_action_pressed("ui_cancel"):
		return
	if visible:
		close()
		get_viewport().set_input_as_handled()
	elif not get_tree().paused and not _construindo():
		# get_tree().paused já indica loja, escola, inventário, sono...
		open()
		get_viewport().set_input_as_handled()

# No modo construção o Esc é dele (sai do modo)
func _construindo() -> bool:
	var build = get_node_or_null("../World/BuildMode")
	return build != null and build.ativo
