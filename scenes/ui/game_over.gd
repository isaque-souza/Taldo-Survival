extends CanvasLayer

# Tela de fim: aparece quando a fome zera e permite recomeçar

@onready var dias_label: Label = %DiasLabel
@onready var recomecar_button: Button = %RecomecarButton

func _ready():
	hide()
	Status.morreu.connect(_on_morreu)
	recomecar_button.pressed.connect(recomecar)

func _on_morreu():
	# O dia em que você morreu não conta: só os que você completou
	var dias = Status.dia - 1
	if dias == 1:
		dias_label.text = "Você sobreviveu 1 dia."
	else:
		dias_label.text = "Você sobreviveu %d dias." % dias
	show()
	get_tree().paused = true
	recomecar_button.grab_focus()  # Enter/Espaço já aperta o botão

func recomecar():
	Status.reiniciar()
	get_tree().paused = false
	get_tree().reload_current_scene()  # recarrega o mapa do zero
