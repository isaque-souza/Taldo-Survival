extends StaticBody2D

# Cama: F perto dela dorme (depois das 18:00) e começa um novo dia.
# De dia, com pouca energia, dá para cochilar algumas horas.
# Quem morre acorda aqui (a última cama em que dormiu).

@onready var sleep_screen = $SleepScreen

func _ready():
	add_to_group("interactables")
	add_to_group("cama")
	Status.desmaiou.connect(_on_desmaiou)
	Status.morreu.connect(sleep_screen.morrer)
	if Status.carregou_save:
		_colocar_player_ao_lado.call_deferred()  # espera a cena terminar de montar

func can_interact() -> bool:
	return not sleep_screen.sleeping  # não deixa dormir de novo no meio da transição

func interact():
	if Status.despejado:
		Status.avisar("Despejado: pague a dívida na imobiliária para usar a cama")
	elif Status.pode_dormir():
		sleep_screen.sleep()
	elif Status.pode_cochilar():
		sleep_screen.cochilar()
	else:
		Status.avisar("Ainda é cedo para dormir (só depois das 18:00)")

# 2:00 sem dormir: apaga onde estiver e acorda na cama
func _on_desmaiou():
	sleep_screen.sleep(true)

# A casa própria ficou pronta: a cama vai para dentro dela (some do mapa,
# mas continua sendo onde você dorme, acorda e renasce; F perto da porta)
func mudar_para(pos: Vector2):
	global_position = pos
	visible = false
	$CollisionShape2D.set_deferred("disabled", true)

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

# Partida carregada do save: você acorda ao lado da cama
func _colocar_player_ao_lado():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = global_position + Vector2(0, 30)
