extends Node

# Põe no mapa uma lápide para cada entrada de Status.lapides
# e refaz quando muda (morreu ou recuperou).

const Lapide = preload("res://scenes/world/lapide.tscn")

var _nos: Array = []

func _ready():
	Status.lapides_mudaram.connect(_montar)
	_montar.call_deferred()

func _montar():
	for n in _nos:
		if is_instance_valid(n):
			n.queue_free()
	_nos.clear()
	for l in Status.lapides:
		var n = Lapide.instantiate()
		n.dados = l
		n.position = Vector2(l.x, l.y)
		get_node("../Actors").add_child(n)
		_nos.append(n)
