extends Control

# Tela inicial (cena principal do projeto): continuar a partida salva,
# começar uma nova, configurações e sair.

const MUNDO = "res://scenes/main.tscn"

@onready var continuar: Button = %Continuar
@onready var novo: Button = %Novo
@onready var configuracoes: Button = %Configuracoes
@onready var sair: Button = %Sair
@onready var info_label: Label = %InfoLabel
@onready var botoes: Control = %Botoes
@onready var settings = $SettingsMenu

# Com save, "Novo jogo" pede um segundo clique para confirmar
var _confirmando: bool = false

func _ready():
	continuar.pressed.connect(_continuar)
	novo.pressed.connect(_novo)
	configuracoes.pressed.connect(func():
		botoes.hide()
		settings.open())
	settings.fechado.connect(func():
		botoes.show()
		configuracoes.grab_focus())
	sair.pressed.connect(func(): get_tree().quit())

	continuar.disabled = not Status.tem_save()
	if Status.tem_save():
		info_label.text = "Partida salva: " + Status.resumo_save()
		continuar.grab_focus()
	else:
		novo.grab_focus()

func _continuar():
	Status.continuar_jogo()
	get_tree().change_scene_to_file(MUNDO)

func _novo():
	if Status.tem_save() and not _confirmando:
		_confirmando = true
		novo.text = "Apagar o save e começar? (clique de novo)"
		return
	Status.novo_jogo()
	get_tree().change_scene_to_file(MUNDO)
