extends StaticBody2D

const TEX = preload("res://art/predios/cama.png")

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
	if Moradia.despejado:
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
	Arte.desenhar(self, TEX, 3.0, 4.0)

func _colocar_player_ao_lado():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = global_position + Vector2(0, 30)
