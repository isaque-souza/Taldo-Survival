extends StaticBody2D

const TEX = preload("res://art/predios/imobiliaria.png")

# Imobiliária: F perto da porta abre o menu de moradia
# (aluguel, dívida e comprar a casa própria)

@onready var menu = $RealtyMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
