
extends CharacterBody2D

signal stones_changed(amount: int)

@export var speed: float = 200.0

@onready var sprite: AnimatedSprite2D = $Sprite

var stone_count: int = 0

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

	velocity = direction * speed
	move_and_slide()

	if Input.is_action_just_pressed("interact"):
		collect_nearby_resource()

func collect_nearby_resource():
	var nearest_rock: Node2D = null
	var nearest_distance = 65.0

	for resource in get_tree().get_nodes_in_group("resources"):
		if resource is Node2D:
			var distance = global_position.distance_to(
				resource.global_position
			)

			if distance < nearest_distance:
				nearest_distance = distance
				nearest_rock = resource

	if nearest_rock != null:
		if nearest_rock.has_method("collect"):
			nearest_rock.collect()
			stone_count += 1

			stones_changed.emit(stone_count)

			print("Pedras coletadas: ", stone_count)
	else:
		print("Nenhum recurso próximo!")
