extends CharacterBody2D

# Slime: anda aos pulinhos perto de casa. Se o player chega perto, persegue;
# se o player se afasta demais da casa dele, desiste e volta.
# Encostar no player dá dano. Derrotado, larga 1 gosma.

const VIDA_MAX = 30.0
const VELOCIDADE_PULO = 150.0
const PULO_DURACAO = 0.35
const DESCANSO = Vector2(0.6, 1.2)  # entre pulos, à toa (mín, máx)
const DESCANSO_PERSEGUINDO = 0.3
const VISAO = 200.0
const TERRITORIO = 420.0  # longe disso da casa, para de perseguir
const DANO = 10.0
const ALCANCE_DANO = 28.0
const ESPERA_DANO = 1.0
const EMPURRAO = 380.0

var casa: Vector2
var vida := VIDA_MAX
var _pulando := 0.0
var _descanso := 0.5
var _direcao := Vector2.ZERO
var _espera_dano := 0.0
var _empurrao := Vector2.ZERO
var _piscar := 0.0
var _perseguindo := false

func _ready():
	add_to_group("inimigos")
	if casa == Vector2.ZERO:
		casa = global_position
	_descanso = randf_range(DESCANSO.x, DESCANSO.y)

func _physics_process(delta):
	var player = get_tree().get_first_node_in_group("player")
	_espera_dano = max(_espera_dano - delta, 0.0)
	_piscar = max(_piscar - delta, 0.0)

	_perseguindo = false
	if player and not Status.morto:
		var perto = global_position.distance_to(player.global_position) < VISAO
		var no_territorio = player.global_position.distance_to(casa) < TERRITORIO
		_perseguindo = perto and no_territorio

	if _pulando > 0.0:
		_pulando -= delta
		if _pulando <= 0.0:
			_descanso = DESCANSO_PERSEGUINDO if _perseguindo else randf_range(DESCANSO.x, DESCANSO.y)
	else:
		_descanso -= delta
		if _descanso <= 0.0:
			_pular(player)

	velocity = (_direcao * VELOCIDADE_PULO if _pulando > 0.0 else Vector2.ZERO) + _empurrao
	_empurrao = _empurrao.move_toward(Vector2.ZERO, EMPURRAO * 4 * delta)
	move_and_slide()

	if player and _espera_dano <= 0.0 and global_position.distance_to(player.global_position) < ALCANCE_DANO:
		_espera_dano = ESPERA_DANO
		player.levar_dano(DANO, global_position)
	queue_redraw()

func _pular(player):
	_pulando = PULO_DURACAO
	if _perseguindo:
		_direcao = global_position.direction_to(player.global_position)
	elif global_position.distance_to(casa) > TERRITORIO * 0.5:
		_direcao = global_position.direction_to(casa)  # longe de casa: volta
	else:
		_direcao = Vector2.RIGHT.rotated(randf() * TAU)

# Chamado pelo ataque do player
func levar_golpe(dano: float, direcao: Vector2):
	vida -= dano
	_empurrao = direcao * EMPURRAO
	_piscar = 0.15
	_pulando = 0.0
	_descanso = 0.4  # fica tonto um instante
	if vida <= 0.0:
		Status.adicionar_recurso("gosma", 1)
		Status.avisar("+1 Gosma")
		Status.matou_slime()
		queue_free()

func _draw():
	# Achata parado, estica no pulo
	var esticado = _pulando > 0.0
	var largura = 14.0 if esticado else 17.0
	var altura = 14.0 if esticado else 11.0
	var subida = -6.0 if esticado else 0.0
	draw_set_transform(Vector2(0, 2), 0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, 14, Color(0, 0, 0, 0.25))  # sombra
	draw_set_transform(Vector2(0, -altura + subida), 0, Vector2(largura / altura, 1))
	var cor = Color.WHITE if _piscar > 0.0 else Color("#5FBF4A")
	draw_circle(Vector2.ZERO, altura, cor)
	draw_circle(Vector2(-altura * 0.35, -altura * 0.4), altura * 0.25, Color(1, 1, 1, 0.5))
	draw_set_transform(Vector2(0, -altura + subida), 0, Vector2.ONE)
	draw_circle(Vector2(-5, -1), 2.5, Color("#1E2B1A"))
	draw_circle(Vector2(5, -1), 2.5, Color("#1E2B1A"))
	draw_set_transform(Vector2.ZERO)
	if vida < VIDA_MAX:
		draw_rect(Rect2(-14, -32, 28, 4), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-14, -32, 28 * vida / VIDA_MAX, 4), Color("#D9534F"))
