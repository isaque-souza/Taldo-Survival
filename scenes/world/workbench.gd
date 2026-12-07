extends StaticBody2D

const TEX = preload("res://art/predios/mesa.png")

# Mesa de trabalho: construída pelo jogador no modo construção (tecla B).
# F perto dela abre o menu de fabricar ferramentas.

@onready var menu = $CraftMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
