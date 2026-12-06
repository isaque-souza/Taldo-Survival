extends StaticBody2D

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
	draw_rect(Rect2(-14, -2, 28, 6), Color("#3F5A30"))  # sombra
	draw_rect(Rect2(-11, -30, 22, 30), Color("#8C9194"))
	draw_circle(Vector2(0, -30), 11, Color("#8C9194"))
	draw_rect(Rect2(-2, -34, 4, 18), Color("#5E6467"))
	draw_rect(Rect2(-7, -29, 14, 4), Color("#5E6467"))
