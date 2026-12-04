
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
		interact_with_nearest()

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
