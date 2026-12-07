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

func _draw():
	# Raízes no chão (desenhadas em coordenadas locais)
	for r in _raizes:
		var p = to_local(r.pos)
		if r.t > 0.0:
			var progresso = 1.0 - r.t / RAIZ_AVISO
			draw_circle(p, RAIZ_RAIO, Color(0.35, 0.2, 0.08, 0.25))
			draw_arc(p, RAIZ_RAIO * progresso, 0, TAU, 24, Color("#C0392B"), 2.0)
		else:
			for i in 5:
				var ang = i * TAU / 5.0 + 0.3
				var base = p + Vector2.RIGHT.rotated(ang) * 14
				draw_colored_polygon(PackedVector2Array([
					base + Vector2(-5, 0), base + Vector2(5, 0), base + Vector2(0, -26),
				]), Color("#5A3A1E"))

	# Aviso da varrida
	if _varrida_aviso > 0.0:
		var a = 0.15 + 0.25 * (1.0 - _varrida_aviso / VARRIDA_AVISO)
		draw_circle(Vector2.ZERO, VARRIDA_ALCANCE, Color(0.8, 0.2, 0.1, a))

	# Raízes grossas fechando a passagem
	var tronco = Color.WHITE if _piscar > 0.0 else Color("#5A3A1E")
	var claro = Color.WHITE if _piscar > 0.0 else Color("#7A5230")
	for i in 5:
		var y = -60 + i * 30
		var balanco = sin(_balanco * 1.5 + i) * 3.0
		draw_line(Vector2(-34, y), Vector2(34 + balanco, y + 8), tronco, 12.0)

	# Tronco
	draw_set_transform(Vector2(0, 4), 0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, 46, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2.ZERO)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-32, 6), Vector2(-24, -60), Vector2(-10, -84), Vector2(12, -86),
		Vector2(26, -62), Vector2(34, 6),
	]), tronco)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18, -10), Vector2(-14, -58), Vector2(-4, -76), Vector2(2, -60), Vector2(-4, -12),
	]), claro)
	# Olhos: acesos quando está lutando
	var olho = Color("#F2C14E") if _lutando else Color("#2B1A0C")
	draw_circle(Vector2(-10, -50), 5, olho)
	draw_circle(Vector2(12, -50), 5, olho)
	# Folhas no topo
	draw_circle(Vector2(-14, -88), 16, Color("#3F6B2A"))
	draw_circle(Vector2(10, -94), 18, Color("#4C7F33"))

	# Nome e barra de vida
	if _lutando or vida < VIDA_MAX:
		var fonte = ThemeDB.fallback_font
		draw_string_outline(fonte, Vector2(-44, -128), "Raiz Antiga", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color.BLACK)
		draw_string(fonte, Vector2(-44, -128), "Raiz Antiga", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		draw_rect(Rect2(-60, -122, 120, 8), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-60, -122, 120 * vida / VIDA_MAX, 8), Color("#D9534F"))
