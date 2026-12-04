class_name ResourceNode
extends StaticBody2D

# Base para tudo que dá para coletar (árvore, pedra...).
# As cenas filhas só precisam desenhar a si mesmas e ajustar estes valores.

@export var resource_type: String = ""
@export var amount: int = 1
@export var energy_cost: float = 10.0
@export var respawn_time: float = 30.0

var available: bool = true

func _ready():
	add_to_group("interactables")

# O player só considera o que está disponível
func can_interact() -> bool:
	return available

func interact():
	if not Status.gastar_energia(energy_cost):
		Status.avisar("Cansado demais para coletar!")
		return

	Status.adicionar_recurso(resource_type, amount)
	_set_active(false)
	_respawn()  # sem await: roda em paralelo e a coleta volta na hora

func _respawn():
	await get_tree().create_timer(respawn_time).timeout
	_set_active(true)

func _set_active(active: bool):
	available = active
	visible = active
	var shape = get_node_or_null("CollisionShape2D")
	if shape:
		# set_deferred: mexer em colisão no meio da física dá erro
		shape.set_deferred("disabled", not active)
