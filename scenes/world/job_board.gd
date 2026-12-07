extends StaticBody2D

const TEX = preload("res://art/predios/quadro.png")

# Quadro de serviços: F perto dele abre o menu com os serviços do dia

@onready var menu = $JobBoardMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
