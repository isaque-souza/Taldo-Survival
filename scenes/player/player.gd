
extends CharacterBody2D

@export var speed: float = 200.0

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready():
	add_to_group("player")

func _physics_process(delta):
	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	
	if direction.y > 0:
		sprite.play("walk_down")
	elif direction.y < 0:
		sprite.play("walk_up")
	elif direction.x < 0:
		sprite.play("walk_left")
	elif direction.x > 0:
		sprite.play("walk_right")
	else:
		sprite.stop()
		sprite.frame = 0

	var velocidade = speed * (Status.VELOCIDADE_CARROCA if Status.montado else 1.0)
	velocity = direction * velocidade
	var antes = global_position
	move_and_slide()
	Status.puxar_carroca(global_position.distance_to(antes))

	if Input.is_action_just_pressed("interact"):
		interact_with_nearest()
	if Input.is_action_just_pressed("carroca"):
		alternar_carroca()
	queue_redraw()  # carroça e seta da entrega acompanham o player

func alternar_carroca():
	if not Status.alternar_carroca():
		Status.avisar("Você ainda não tem carroça")

# Desenhado embaixo do sprite: a carroça (se montado) e, com entrega ativa,
# uma seta em volta do player apontando para a caixa de correio de destino
func _draw():
	if Status.montado:
		draw_rect(Rect2(-18, -4, 36, 16), Color("#8A5A32"))
		draw_rect(Rect2(-18, -4, 36, 4), Color("#A87443"))
		draw_circle(Vector2(-12, 13), 6, Color("#3B2A1A"))
		draw_circle(Vector2(12, 13), 6, Color("#3B2A1A"))
		draw_circle(Vector2(-12, 13), 2, Color("#C9A46A"))
		draw_circle(Vector2(12, 13), 2, Color("#C9A46A"))

	var destino = _caixa_destino()
	if destino:
		var dir = global_position.direction_to(destino.global_position)
		var ponta = dir * 46
		var lado = dir.orthogonal() * 7
		draw_colored_polygon(PackedVector2Array([
			ponta, ponta - dir * 14 + lado, ponta - dir * 14 - lado,
		]), Color("#F2C14E"))

func _caixa_destino() -> Node2D:
	if Status.servico_ativo == "":
		return null
	var d = Status.SERVICOS[Status.servico_ativo].get("destino", "")
	for caixa in get_tree().get_nodes_in_group("caixas_correio"):
		if caixa.destino == d:
			return caixa
	return null

# Procura o objeto interagível mais perto (árvore, pedra, loja...)
# e chama interact() nele. Cada objeto decide o que acontece.
func interact_with_nearest():
	var nearest: Node2D = null
	var nearest_distance = 65.0

	for obj in get_tree().get_nodes_in_group("interactables"):
		if not obj.can_interact():
			continue

		var distance = global_position.distance_to(obj.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = obj

	if nearest == null:
		print("Nada por perto!")
		return

	nearest.interact()
