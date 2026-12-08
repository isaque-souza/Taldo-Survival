class_name ResourceNode
extends StaticBody2D

# Base para tudo que dá para coletar (árvore, pedra...).
# As cenas filhas só precisam desenhar a si mesmas e ajustar estes valores.

@export var resource_type: String = ""
@export var amount: int = 1
@export var energy_cost: float = 10.0
@export var respawn_time: float = 30.0
# Ferramenta que ajuda a coletar (id de Status.FERRAMENTAS). Com ela,
# rende BONUS_QUANTIDADE× e gasta BONUS_ENERGIA da energia. Vazio = nenhuma ajuda.
@export var ferramenta: String = ""
# true = sem a ferramenta não dá para coletar (ex.: veio de minério sem picareta)
@export var exige_ferramenta: bool = false

const BONUS_QUANTIDADE = 2
const BONUS_ENERGIA = 0.75

var available: bool = true

func _ready():
	add_to_group("interactables")

# O player só considera o que está disponível
func can_interact() -> bool:
	return available

func interact():
	if Status.montado:
		Status.avisar("Desça da carroça para coletar (R)")
		return
	var tem = ferramenta != "" and Status.tem_ferramenta(ferramenta)
	if exige_ferramenta and not tem:
		Status.avisar("Precisa de: " + Status.FERRAMENTAS[ferramenta].nome)
		return

	if Status.espaco(resource_type) == 0:
		Status.avisar("Mochila cheia de %s (máx. %d): venda ou guarde" % [
			Status.nome_recurso(resource_type).to_lower(), Status.LIMITE_CARREGAR])
		return

	var custo = energy_cost
	var quantidade = amount
	if tem and not exige_ferramenta:  # bônus só onde a ferramenta é opcional
		custo *= BONUS_ENERGIA
		quantidade *= BONUS_QUANTIDADE

	if not Status.gastar_energia(custo):
		Status.avisar("Cansado demais para coletar!")
		return

	quantidade = Status.adicionar_recurso(resource_type, quantidade)
	Status.avisar("+%d %s" % [quantidade, Status.nome_recurso(resource_type)])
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
