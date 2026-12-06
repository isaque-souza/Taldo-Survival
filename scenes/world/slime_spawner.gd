extends Node2D

# Mantém slimes num círculo em volta deste nó (a floresta).
# De dia são poucos; à noite aparecem mais. De manhã, os que sobram
# longe do player somem.

const Slime = preload("res://scenes/world/slime.tscn")

@export var raio: float = 320.0
@export var maximo_dia: int = 2
@export var maximo_noite: int = 5
@export var intervalo: float = 8.0  # segundos entre um slime novo e outro
const LONGE_DO_PLAYER = 260.0  # não nasce na cara do player

var _slimes: Array = []
var _tempo := 0.0

func _ready():
	for i in maximo_dia:
		_criar.call_deferred()  # espera a cena montar (Actors pronto)

func _process(delta):
	_slimes = _slimes.filter(func(s): return is_instance_valid(s))
	_tempo -= delta
	if _tempo > 0.0:
		return
	_tempo = intervalo
	var maximo = maximo_noite if _noite() else maximo_dia
	if _slimes.size() < maximo:
		_criar()
	elif _slimes.size() > maximo:
		_sumir_um()

func _noite() -> bool:
	var h = Status.hora
	return h < 6 * 60 or h >= 19 * 60

func _criar():
	var player = get_tree().get_first_node_in_group("player")
	for tentativa in 10:
		var pos = global_position + Vector2.RIGHT.rotated(randf() * TAU) * randf() * raio
		if player and pos.distance_to(player.global_position) < LONGE_DO_PLAYER:
			continue
		var s = Slime.instantiate()
		s.casa = pos
		s.position = pos
		get_node("../Actors").add_child(s)
		_slimes.append(s)
		return

func _sumir_um():
	var player = get_tree().get_first_node_in_group("player")
	for s in _slimes:
		if not player or s.global_position.distance_to(player.global_position) > 500.0:
			s.queue_free()
			return
