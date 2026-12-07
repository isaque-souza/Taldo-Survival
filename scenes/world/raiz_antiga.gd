extends StaticBody2D

# Raiz Antiga: primeiro chefe. Fica parada fechando a passagem para as colinas.
#  - Raízes: marca o chão onde o player está e, um instante depois, raízes
#    saem dali. Abaixo da metade da vida, marca 3 lugares de uma vez.
#  - Varrida: quem fica colado nela leva um golpe em área (com aviso antes).
# Se o player morre ou foge para longe, ela volta com a vida cheia.
# Derrotada, some para sempre (Status.raiz_derrotada) e libera a passagem.

const VIDA_MAX = 400.0
const RAIO_GOLPE = 30.0  # o player acerta de mais longe: o corpo dela é grande
const DESPERTA = 320.0  # player mais perto que isso: começa a lutar
const DESISTE = 520.0  # mais longe que isso: para e se recupera
const RAIZ_AVISO = 0.9
const RAIZ_RAIO = 34.0
const RAIZ_DANO = 20.0
const RAIZ_INTERVALO = 2.2
const RAIZ_INTERVALO_FURIA = 1.5
const VARRIDA_ALCANCE = 95.0
const VARRIDA_AVISO = 0.6
const VARRIDA_DANO = 15.0
const VARRIDA_INTERVALO = 3.0

# O player usa isto para alcançar o corpo grande dela
var raio_golpe := RAIO_GOLPE
var vida := VIDA_MAX
var _lutando := false
var _raiz_tempo := 1.5
var _varrida_tempo := VARRIDA_INTERVALO
var _varrida_aviso := 0.0
var _piscar := 0.0
var _balanco := 0.0
# Raízes marcadas no chão: [{"pos": Vector2 global, "t": segundos até sair, "saiu": float}]
var _raizes: Array = []

func _ready():
	if Status.raiz_derrotada:
		queue_free()
		return
	add_to_group("inimigos")

func _physics_process(delta):
	_balanco += delta
	_piscar = max(_piscar - delta, 0.0)
	var player = get_tree().get_first_node_in_group("player")
	var dist = global_position.distance_to(player.global_position) if player else INF

	if Status.morto or dist > DESISTE:
		if _lutando or vida < VIDA_MAX:
			_lutando = false
			vida = VIDA_MAX
			_raizes.clear()
			_varrida_aviso = 0.0
	elif dist < DESPERTA and not _lutando:
		_lutando = true
		_raiz_tempo = 1.2
		Status.avisar("A Raiz Antiga despertou!")

	_atualizar_raizes(delta, player)
	if _lutando and player:
		_atacar(delta, player, dist)
	queue_redraw()

func _atacar(delta, player, dist):
	_raiz_tempo -= delta
	if _raiz_tempo <= 0.0:
		var furia = vida < VIDA_MAX * 0.5
		_raiz_tempo = RAIZ_INTERVALO_FURIA if furia else RAIZ_INTERVALO
		_raizes.append({"pos": player.global_position, "t": RAIZ_AVISO, "saiu": 0.0})
		if furia:
			for i in 2:
				var desvio = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(50, 90)
				_raizes.append({"pos": player.global_position + desvio, "t": RAIZ_AVISO, "saiu": 0.0})

	if _varrida_aviso > 0.0:
		_varrida_aviso -= delta
		if _varrida_aviso <= 0.0 and dist < VARRIDA_ALCANCE:
			player.levar_dano(VARRIDA_DANO, global_position)
	else:
		_varrida_tempo -= delta
		if _varrida_tempo <= 0.0 and dist < VARRIDA_ALCANCE:
			_varrida_tempo = VARRIDA_INTERVALO
			_varrida_aviso = VARRIDA_AVISO

func _atualizar_raizes(delta, player):
	for r in _raizes:
		if r.t > 0.0:
			r.t -= delta
			if r.t <= 0.0 and player and player.global_position.distance_to(r.pos) < RAIZ_RAIO:
				player.levar_dano(RAIZ_DANO, r.pos)
		else:
			r.saiu += delta
	_raizes = _raizes.filter(func(r): return r.saiu < 0.35)

# Chamado pelo ataque do player
func levar_golpe(dano: float, _direcao: Vector2):
	if not _lutando:
		_lutando = true
		Status.avisar("A Raiz Antiga despertou!")
	vida -= dano
	_piscar = 0.12
	if vida <= 0.0:
		Status.derrotar_raiz()
		queue_free()

# Sprites em 3×. Chefe: parado e se preparando (raízes no ar, olhos fortes).
# Raiz do ataque: rachadura, metade, inteira.
const TEX = preload("res://art/mobs/raiz_antiga.png")
const QUADRO = Vector2(55, 46)
const TEX_RAIZ = preload("res://art/mobs/raiz_ataque.png")
const QUADRO_RAIZ = Vector2(21, 27)
const ESCALA = 3.0
const RAIZ_SUBINDO = 0.12  # segundos de cada quadro da raiz saindo do chão

func _draw():
	# Raízes no chão (desenhadas em coordenadas locais)
	var tam_raiz = QUADRO_RAIZ * ESCALA
	for r in _raizes:
		var p = to_local(r.pos)
		var quadro := -1
		if r.t > 0.0:
			var progresso = 1.0 - r.t / RAIZ_AVISO
			draw_circle(p, RAIZ_RAIO, Color(0.35, 0.2, 0.08, 0.25))
			draw_arc(p, RAIZ_RAIO * progresso, 0, TAU, 24, Color("#C0392B"), 2.0)
			if progresso > 0.5:
				quadro = 0  # o chão começa a rachar
		else:
			quadro = mini(1 + int(r.saiu / RAIZ_SUBINDO), 2)
		if quadro >= 0:
			draw_texture_rect_region(TEX_RAIZ, Rect2(p - Vector2(tam_raiz.x / 2, tam_raiz.y - 12), tam_raiz),
				Rect2(Vector2(quadro * QUADRO_RAIZ.x, 0), QUADRO_RAIZ))

	# Aviso da varrida
	if _varrida_aviso > 0.0:
		var a = 0.15 + 0.25 * (1.0 - _varrida_aviso / VARRIDA_AVISO)
		draw_circle(Vector2.ZERO, VARRIDA_ALCANCE, Color(0.8, 0.2, 0.1, a))

	# Corpo: se preparando quando vai varrer ou tem raiz para sair
	var preparando = _varrida_aviso > 0.0 or _raizes.any(func(r): return r.t > 0.0)
	var tam = QUADRO * ESCALA
	var cor = Color(4, 4, 4) if _piscar > 0.0 else Color.WHITE
	var balanco = sin(_balanco * 1.5) * 1.5 if _lutando else 0.0
	draw_texture_rect_region(TEX, Rect2(Vector2(-tam.x / 2 + balanco, -tam.y + 14), tam),
		Rect2(Vector2((1 if preparando else 0) * QUADRO.x, 0), QUADRO), cor)

	# Nome e barra de vida
	if _lutando or vida < VIDA_MAX:
		var topo = -tam.y + 4
		var fonte = ThemeDB.fallback_font
		draw_string_outline(fonte, Vector2(-44, topo - 14), "Raiz Antiga", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color.BLACK)
		draw_string(fonte, Vector2(-44, topo - 14), "Raiz Antiga", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		draw_rect(Rect2(-60, topo - 8, 120, 8), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-60, topo - 8, 120 * vida / VIDA_MAX, 8), Color("#D9534F"))
