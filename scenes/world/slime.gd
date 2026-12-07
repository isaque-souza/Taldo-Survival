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
		Servicos.matou_slime()
		queue_free()

# Folha art/mobs/slime.png: parado, se encolhendo, no ar, caindo achatado.
# Em 2×, como o player.
const TEX = preload("res://art/mobs/slime.png")
const QUADRO = Vector2(17, 15)
const ESCALA = 2.0
const ENCOLHE_ANTES = 0.15  # segundos antes do pulo em que ele se encolhe

func _quadro() -> int:
	if _pulando > PULO_DURACAO * 0.3:
		return 2
	if _pulando > 0.0:
		return 3
	if _descanso < ENCOLHE_ANTES:
		return 1
	return 0

func _draw():
	var tam = QUADRO * ESCALA
	# Acertado: pisca branco (modulate acima de 1 clareia)
	var cor = Color(4, 4, 4) if _piscar > 0.0 else Color.WHITE
	draw_texture_rect_region(TEX, Rect2(Vector2(-tam.x / 2, -tam.y + 4), tam),
		Rect2(Vector2(_quadro() * QUADRO.x, 0), QUADRO), cor)
	if vida < VIDA_MAX:
		draw_rect(Rect2(-14, -tam.y - 4, 28, 4), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-14, -tam.y - 4, 28 * vida / VIDA_MAX, 4), Color("#D9534F"))
