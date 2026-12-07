extends Node2D

# Modo construção: B liga e desliga. Uma "fantasma" da construção segue o
# mouse, encaixada no grid do chão. Verde = dá para colocar, vermelho = não.
#   Clique esquerdo: coloca (gasta os recursos)
#   Roda do mouse: troca de construção (quando houver mais de uma)
#   B, Esc ou clique direito: sai do modo
# Também recria, ao abrir o jogo, o que estava salvo em Status.construcoes.

const GRID = 48  # tile de 16px com escala 3 no TileMapLayer
const ALCANCE = 150.0  # distância máxima do player até onde vai construir

const COR_OK = Color(0.5, 1.0, 0.5, 0.6)
const COR_RUIM = Color(1.0, 0.4, 0.4, 0.6)

# Onde as construções entram (o nó com y-sort, junto de árvores e player)
@onready var actors: Node2D = $"../Actors"

var ativo: bool = false
var _opcoes: Array = []  # ids de construção que o jogador sabe fazer
var _escolha: int = 0
var _fantasma: Node2D = null
var _motivo: String = ""  # por que não dá para colocar aqui (vazio = dá)

func _ready():
	z_index = 100  # a fantasma fica por cima de tudo
	for c in Status.construcoes:
		_criar(c.id, Vector2(c.x, c.y))

func _unhandled_input(event):
	if event.is_action_pressed("build"):
		if ativo:
			_sair()
		else:
			_entrar()
		get_viewport().set_input_as_handled()
		return

	if not ativo:
		return

	if event.is_action_pressed("ui_cancel"):
		_sair()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				_colocar()
			MOUSE_BUTTON_RIGHT:
				_sair()
			MOUSE_BUTTON_WHEEL_UP:
				_trocar(-1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_trocar(1)
		get_viewport().set_input_as_handled()

func _process(_delta):
	if not ativo:
		return
	_fantasma.global_position = _posicao_no_grid(get_global_mouse_position())
	_motivo = _checar_lugar()
	_fantasma.modulate = COR_OK if _motivo == "" else COR_RUIM

func _entrar():
	_opcoes = []
	for id in Status.CONSTRUCOES:
		if Status.pode_construir(id):
			_opcoes.append(id)
	if _opcoes.is_empty():
		Status.avisar("Você ainda não sabe construir nada (aprenda na Escola)")
		return
	ativo = true
	_escolha = clamp(_escolha, 0, _opcoes.size() - 1)
	_trocar(0)

func _sair():
	ativo = false
	if _fantasma:
		_fantasma.queue_free()
		_fantasma = null

func _trocar(direcao: int):
	_escolha = wrapi(_escolha + direcao, 0, _opcoes.size())
	var id = _opcoes[_escolha]
	var info = Status.CONSTRUCOES[id]
	if _fantasma:
		_fantasma.queue_free()

	# A fantasma é a própria cena, só que desligada: sem colisão,
	# sem interação e sem rodar script
	_fantasma = load(info.cena).instantiate()
	_fantasma.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(_fantasma)
	_fantasma.remove_from_group("interactables")
	var shape = _fantasma.get_node_or_null("CollisionShape2D")
	if shape:
		shape.disabled = true

	Status.avisar("Construir: %s (%s)" % [info.nome, Status.custo_texto(info.custo)])

# Encaixa no grid: centro da célula em x, base da célula em y
# (as cenas têm a origem no "pé" do objeto)
func _posicao_no_grid(pos: Vector2) -> Vector2:
	return Vector2(
		floor(pos.x / GRID) * GRID + GRID / 2.0,
		floor(pos.y / GRID) * GRID + GRID,
	)

# Retorna "" se dá para colocar, ou o motivo de não dar
func _checar_lugar() -> String:
	var id = _opcoes[_escolha]
	var info = Status.CONSTRUCOES[id]
	if info.get("unica", false):
		for c in Status.construcoes:
			if c.id == id:
				return "Você já tem uma " + info.nome.to_lower()
	if not Status.tem_recursos(info.custo):
		return "Faltam recursos: precisa de " + Status.custo_texto(info.custo)

	var player = get_tree().get_first_node_in_group("player")
	if player and player.global_position.distance_to(_fantasma.global_position) > ALCANCE:
		return "Longe demais"

	# Testa se a colisão da construção bate em alguma coisa (árvore, loja, player...)
	var shape_node: CollisionShape2D = _fantasma.get_node_or_null("CollisionShape2D")
	if shape_node:
		var consulta = PhysicsShapeQueryParameters2D.new()
		consulta.shape = shape_node.shape
		consulta.transform = Transform2D(0, _fantasma.global_position + shape_node.position)
		if not get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty():
			return "Tem algo no caminho"
	return ""

func _colocar():
	if _motivo != "":
		Status.avisar(_motivo)
		return
	var id = _opcoes[_escolha]
	var info = Status.CONSTRUCOES[id]
	Status.gastar_recursos(info.custo)
	var pos = _fantasma.global_position
	_criar(id, pos)
	Status.construcoes.append({"id": id, "x": pos.x, "y": pos.y})
	Status.avisar(info.nome + " construída!")

func _criar(id: String, pos: Vector2):
	var obj = load(Status.CONSTRUCOES[id].cena).instantiate()
	obj.position = pos
	actors.add_child(obj)
