extends StaticBody2D

const TEX = preload("res://art/mundo/lapide.png")

# Lápide: marca onde você morreu e guarda o que carregava.
# F perto dela pega tudo de volta. Quem cria é o nó Lapides.

var dados: Dictionary = {}

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return true

func interact():
	Status.recuperar_lapide(dados)

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
