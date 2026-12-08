extends CanvasLayer

# Configurações: tela cheia, VSync, volume e a lista de controles.
# Usada pela tela inicial e pelo menu de pausa (open() e o sinal fechado).

signal fechado

# Ação do InputMap -> o que ela faz, na ordem em que aparece na lista
const CONTROLES = [
	["move_up", "Andar para cima"],
	["move_down", "Andar para baixo"],
	["move_left", "Andar para a esquerda"],
	["move_right", "Andar para a direita"],
	["interact", "Interagir / coletar"],
	["inventory", "Inventário"],
	["empresas", "Minhas empresas"],
	["build", "Modo construção"],
	["atacar", "Atacar"],
	["esquivar", "Esquivar"],
	["carroca", "Subir/descer da carroça"],
	["ui_cancel", "Fechar menu / pausar"],
]

@onready var tela_cheia: CheckButton = %TelaCheia
@onready var vsync: CheckButton = %VSync
@onready var volume: HSlider = %Volume
@onready var volume_label: Label = %VolumeLabel
@onready var controles: GridContainer = %Controles
@onready var voltar: Button = %Voltar

func _ready():
	hide()
	tela_cheia.toggled.connect(func(ligado):
		Config.tela_cheia = ligado
		_mudou())
	vsync.toggled.connect(func(ligado):
		Config.vsync = ligado
		_mudou())
	volume.value_changed.connect(func(valor):
		Config.volume = int(valor)
		volume_label.text = "Volume: %d%%" % Config.volume
		_mudou())
	voltar.pressed.connect(close)
	_montar_controles()

func open():
	tela_cheia.set_pressed_no_signal(Config.tela_cheia)
	vsync.set_pressed_no_signal(Config.vsync)
	volume.set_value_no_signal(Config.volume)
	volume_label.text = "Volume: %d%%" % Config.volume
	show()
	voltar.grab_focus()

func close():
	hide()
	fechado.emit()

func _mudou():
	Config.aplicar()
	Config.salvar()

func _montar_controles():
	for par in CONTROLES:
		var acao = Label.new()
		acao.text = par[1]
		acao.add_theme_font_size_override("font_size", 16)
		controles.add_child(acao)
		var teclas = Label.new()
		teclas.text = _teclas(par[0])
		teclas.add_theme_font_size_override("font_size", 16)
		teclas.modulate = Color(1, 0.9, 0.6)
		controles.add_child(teclas)

# "W, Up" a partir dos eventos da ação no InputMap
func _teclas(acao: String) -> String:
	var nomes = []
	for e in InputMap.action_get_events(acao):
		if e is InputEventKey:
			var tecla = e.keycode if e.keycode != 0 else e.physical_keycode
			nomes.append(OS.get_keycode_string(tecla))
		elif e is InputEventMouseButton:
			nomes.append("Clique " + ("esquerdo" if e.button_index == MOUSE_BUTTON_LEFT else "direito"))
	return ", ".join(nomes) if not nomes.is_empty() else "-"

func _unhandled_input(event):
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
