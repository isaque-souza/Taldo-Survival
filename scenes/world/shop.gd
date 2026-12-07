extends StaticBody2D

const TEX = preload("res://art/predios/loja.png")

# Balcão da loja: F perto dele abre o menu (vender recursos e comprar comida)

@onready var menu = $ShopMenu

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	menu.open()

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
