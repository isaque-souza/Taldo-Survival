
extends CanvasLayer

@onready var stone_label: Label = $StoneLabel

func _ready():
	var player = get_tree().get_first_node_in_group("player")

	if player:
		player.stones_changed.connect(update_stones)

func update_stones(amount: int):
	stone_label.text = "Pedras: " + str(amount)
