extends StaticBody2D

const TEX = preload("res://art/predios/escola.png")

# Escola de Ofícios: F perto da porta abre o menu de conhecimentos

@onready var menu = $SchoolMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
