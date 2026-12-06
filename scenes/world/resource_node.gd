class_name ResourceNode
extends StaticBody2D

# Base para tudo que dá para coletar (árvore, pedra...).
# As cenas filhas só precisam desenhar a si mesmas e ajustar estes valores.

@export var resource_type: String = ""
@export var amount: int = 1
@export var energy_cost: float = 10.0
@export var respawn_time: float = 30.0
# Ferramenta que ajuda a coletar (id de Status.FERRAMENTAS). Com ela,
# rende 2× e gasta metade da energia. Vazio = nenhuma ajuda.
@export var ferramenta: String = ""

var available: bool = true

func _ready():
	add_to_group("interactables")

# O player só considera o que está disponível
func can_interact() -> bool:
	return available

func interact():
	var custo = energy_cost
	var quantidade = amount
	if ferramenta != "" and Status.tem_ferramenta(ferramenta):
		custo /= 2.0
		quantidade *= 2

	if not Status.gastar_energia(custo):
		Status.avisar("Cansado demais para coletar!")
		return

	Status.adicionar_recurso(resource_type, quantidade)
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
