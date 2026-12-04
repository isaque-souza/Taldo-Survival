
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

	velocity = direction * speed
	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		collect_nearby_resource()

func collect_nearby_resource():
	var nearest_resource: ResourceNode = null
	var nearest_distance = 65.0

	for resource in get_tree().get_nodes_in_group("resources"):
		if resource is ResourceNode and resource.available:
			var distance = global_position.distance_to(
				resource.global_position
			)

			if distance < nearest_distance:
				nearest_distance = distance
				nearest_resource = resource

	if nearest_resource == null:
		print("Nenhum recurso próximo!")
		return

	if not Status.gastar_energia(nearest_resource.energy_cost):
		print("Cansado demais para coletar!")
		return

	var resource_type = nearest_resource.collect()
	Status.adicionar_recurso(resource_type, nearest_resource.amount)
