extends StaticBody2D

# Cama: E perto dela dorme, recupera a energia e começa um novo dia

@onready var sleep_screen = $SleepScreen

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return not sleep_screen.sleeping  # não deixa dormir de novo no meio da transição

func interact():
	sleep_screen.sleep()

func _draw():
	# Sombra
	draw_rect(Rect2(-30, -4, 60, 10), Color("#3F5A30"))

	# Estrutura de madeira
	draw_rect(Rect2(-28, -50, 56, 50), Color("#7A4E2D"))

	# Colchão
	draw_rect(Rect2(-24, -44, 48, 40), Color("#E8E2D0"))

	# Cobertor
	draw_rect(Rect2(-24, -28, 48, 24), Color("#4A6FA5"))
	draw_line(Vector2(-24, -28), Vector2(24, -28), Color("#36547F"), 2.0)

	# Travesseiro
	draw_rect(Rect2(-16, -42, 32, 10), Color("#FFFFFF"))

	# Cabeceira
	draw_rect(Rect2(-30, -56, 60, 8), Color("#5C3A20"))
