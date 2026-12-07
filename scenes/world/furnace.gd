extends StaticBody2D

const TEX = preload("res://art/predios/fornalha.png")

# Fornalha: construída no modo construção (tecla B).
# F perto dela funde minério com madeira numa barra de ferro (Status.fundir).

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	Status.fundir()

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
