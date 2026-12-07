
extends CharacterBody2D

@export var speed: float = 200.0

@onready var sprite: AnimatedSprite2D = $Sprite

# Combate. Espaço ataca num arco à frente; Shift esquiva (rápido e invulnerável).
const ATAQUE_ALCANCE = 64.0
const ATAQUE_ESPERA = 0.45
const ATAQUE_DESENHO = 0.15  # quanto tempo o arco do golpe fica na tela
const ESQUIVA_DURACAO = 0.2
const ESQUIVA_VELOCIDADE = 3.0  # × a velocidade normal
const ESQUIVA_ESPERA = 0.7
const ESQUIVA_ENERGIA = 6.0
const INVULNERAVEL_AO_APANHAR = 0.8
const EMPURRAO = 420.0  # knockback ao levar dano

# Sprites (art/player). Folhas 4×4: andar = baixo, cima, esquerda, direita;
# ações = golpe para baixo, para cima, para a esquerda (direita é espelhada)
# e rolamento. Desenhadas em 2× (não 3× como os tiles) para o player ter
# mais ou menos a altura de um tile.
const TEX_ANDAR = preload("res://art/player/player_walk.png")
const TEX_ACOES = preload("res://art/player/player_acoes.png")
const QUADRO_ANDAR = Vector2i(17, 22)
const QUADRO_ACOES = Vector2i(25, 25)
const ANIM_ATAQUE = 0.28  # o golpe desenhado dura mais que o acerto, para dar para ver
const PE = 16.0  # base da colisão: onde ficam os pés do desenho

var olhando := Vector2.DOWN  # última direção andada: o ataque sai para cá
var _ataque_espera := 0.0
var _golpe := 0.0
var _esquiva := 0.0
var _esquiva_espera := 0.0
var _esquiva_dir := Vector2.ZERO
var _invulneravel := 0.0
var _empurrao := Vector2.ZERO
var _anim_ataque := 0.0
var _anim_reiniciar := false  # golpe/esquiva novo: começa a animação do quadro 0

func _ready():
	add_to_group("player")
	_montar_animacoes()

func _montar_animacoes():
	var sf = SpriteFrames.new()
	sf.remove_animation("default")
	var andar = ["walk_down", "walk_up", "walk_left", "walk_right"]
	for i in 4:
		_adicionar(sf, andar[i], TEX_ANDAR, QUADRO_ANDAR, i, 8.0, true)
	_adicionar(sf, "golpe_baixo", TEX_ACOES, QUADRO_ACOES, 0, 4 / ANIM_ATAQUE, false)
	_adicionar(sf, "golpe_cima", TEX_ACOES, QUADRO_ACOES, 1, 4 / ANIM_ATAQUE, false)
	_adicionar(sf, "golpe_lado", TEX_ACOES, QUADRO_ACOES, 2, 4 / ANIM_ATAQUE, false)
	_adicionar(sf, "rolar", TEX_ACOES, QUADRO_ACOES, 3, 4 / ESQUIVA_DURACAO, false)
	sprite.sprite_frames = sf
	sprite.play("walk_down")
	sprite.stop()

func _adicionar(sf: SpriteFrames, nome: String, tex: Texture2D, quadro: Vector2i, linha: int, fps: float, repete: bool):
	sf.add_animation(nome)
	sf.set_animation_speed(nome, fps)
	sf.set_animation_loop(nome, repete)
	for c in 4:
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(Vector2(c * quadro.x, linha * quadro.y), quadro)
		sf.add_frame(nome, atlas)

# Escolhe a animação: esquiva > golpe > andar
func _animar(direction: Vector2):
	var nome: String
	var espelhar = false
	if _esquiva > 0.0:
		nome = "rolar"
		espelhar = _esquiva_dir.x > 0.0  # o desenho rola para a esquerda
	elif _anim_ataque > 0.0:
		if abs(olhando.x) > abs(olhando.y):
			nome = "golpe_lado"
			espelhar = olhando.x > 0.0
		else:
			nome = "golpe_baixo" if olhando.y > 0.0 else "golpe_cima"
	elif direction.y > 0:
		nome = "walk_down"
	elif direction.y < 0:
		nome = "walk_up"
	elif direction.x < 0:
		nome = "walk_left"
	elif direction.x > 0:
		nome = "walk_right"
	else:
		sprite.stop()
		sprite.frame = 0
		if not sprite.animation.begins_with("walk"):
			sprite.animation = "walk_down"
		_alinhar_pes(QUADRO_ANDAR)
		return

	if _anim_reiniciar:
		_anim_reiniciar = false
		sprite.stop()
	sprite.flip_h = espelhar
	sprite.play(nome)
	_alinhar_pes(QUADRO_ANDAR if nome.begins_with("walk") else QUADRO_ACOES)

# Quadros de tamanhos diferentes: põe a base do desenho sempre no mesmo lugar
func _alinhar_pes(quadro: Vector2i):
	sprite.offset = Vector2(0, PE / sprite.scale.y - quadro.y / 2.0)

func _physics_process(delta):
	var direction = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	if direction != Vector2.ZERO:
		olhando = direction.normalized()
	_atualizar_timers(delta)
	_animar(direction)

	var velocidade = speed * (Status.VELOCIDADE_CARROCA if Status.montado else 1.0)
	velocity = direction * velocidade + _empurrao
	if _esquiva > 0.0:
		velocity = _esquiva_dir * speed * ESQUIVA_VELOCIDADE
	_empurrao = _empurrao.move_toward(Vector2.ZERO, EMPURRAO * 4 * delta)
	var antes = global_position
	move_and_slide()
	Status.puxar_carroca(global_position.distance_to(antes))

	if Input.is_action_just_pressed("interact"):
		interact_with_nearest()
	if Input.is_action_just_pressed("carroca"):
		alternar_carroca()
	if Input.is_action_just_pressed("atacar"):
		atacar()
	if Input.is_action_just_pressed("esquivar"):
		esquivar(direction)
	queue_redraw()  # carroça e seta da entrega acompanham o player

func _atualizar_timers(delta):
	_ataque_espera = max(_ataque_espera - delta, 0.0)
	_golpe = max(_golpe - delta, 0.0)
	_anim_ataque = max(_anim_ataque - delta, 0.0)
	_esquiva = max(_esquiva - delta, 0.0)
	_esquiva_espera = max(_esquiva_espera - delta, 0.0)
	_invulneravel = max(_invulneravel - delta, 0.0)
	# Pisca enquanto está invulnerável depois de apanhar
	sprite.modulate.a = 0.4 if _invulneravel > 0.0 and int(_invulneravel * 12) % 2 == 0 else 1.0

func invulneravel() -> bool:
	return _invulneravel > 0.0 or _esquiva > 0.0

# Acerta todo inimigo no arco à frente (ou colado no player)
func atacar():
	if _ataque_espera > 0.0:
		return
	if Status.montado:
		Status.avisar("Desça da carroça para lutar (R)")
		return
	_ataque_espera = ATAQUE_ESPERA
	_golpe = ATAQUE_DESENHO
	_anim_ataque = ANIM_ATAQUE
	_anim_reiniciar = true
	var dano = Status.DANO_ESPADA if Status.tem_ferramenta("espada_pedra") else Status.DANO_SOCO
	for inimigo in get_tree().get_nodes_in_group("inimigos"):
		var para = inimigo.global_position - global_position
		var dist = para.length()
		# Inimigo grande (chefe) diz o tamanho do corpo em raio_golpe
		var folga = inimigo.raio_golpe if "raio_golpe" in inimigo else 0.0
		if dist > ATAQUE_ALCANCE + folga:
			continue
		if dist < 20.0 or para.normalized().dot(olhando) > 0.3:
			inimigo.levar_golpe(dano, para.normalized())

func esquivar(direcao: Vector2):
	if _esquiva_espera > 0.0 or Status.montado:
		return
	if not Status.gastar_energia(ESQUIVA_ENERGIA):
		Status.avisar("Cansado demais para esquivar")
		return
	_esquiva_dir = direcao.normalized() if direcao != Vector2.ZERO else olhando
	_esquiva = ESQUIVA_DURACAO
	_anim_reiniciar = true
	_esquiva_espera = ESQUIVA_ESPERA

# Chamado pelos inimigos. origem = de onde veio o golpe (para o empurrão)
func levar_dano(quantidade: float, origem: Vector2):
	if invulneravel() or Status.morto:
		return
	Status.receber_dano(quantidade)
	_empurrao = (global_position - origem).normalized() * EMPURRAO
	_invulneravel = INVULNERAVEL_AO_APANHAR

# Depois de renascer: sem empurrão nem pisca sobrando
func limpar_combate():
	_empurrao = Vector2.ZERO
	_invulneravel = 0.0
	_esquiva = 0.0

func alternar_carroca():
	if not Status.alternar_carroca():
		Status.avisar("Você ainda não tem carroça")

# Desenhado embaixo do sprite: a carroça (se montado) e, com entrega ativa,
# uma seta em volta do player apontando para a caixa de correio de destino
func _draw():
	if Status.montado:
		draw_rect(Rect2(-18, -4, 36, 16), Color("#8A5A32"))
		draw_rect(Rect2(-18, -4, 36, 4), Color("#A87443"))
		draw_circle(Vector2(-12, 13), 6, Color("#3B2A1A"))
		draw_circle(Vector2(12, 13), 6, Color("#3B2A1A"))
		draw_circle(Vector2(-12, 13), 2, Color("#C9A46A"))
		draw_circle(Vector2(12, 13), 2, Color("#C9A46A"))

	if _golpe > 0.0:
		# Arco do golpe: mais grosso com espada
		var largura = 6.0 if Status.tem_ferramenta("espada_pedra") else 3.0
		var a = olhando.angle()
		draw_arc(Vector2(0, -12), ATAQUE_ALCANCE * 0.7, a - 1.0, a + 1.0, 12,
			Color(1, 1, 1, _golpe / ATAQUE_DESENHO), largura)

	var destino = _caixa_destino()
	if destino:
		var dir = global_position.direction_to(destino.global_position)
		var ponta = dir * 46
		var lado = dir.orthogonal() * 7
		draw_colored_polygon(PackedVector2Array([
			ponta, ponta - dir * 14 + lado, ponta - dir * 14 - lado,
		]), Color("#F2C14E"))

func _caixa_destino() -> Node2D:
	if Status.servico_ativo == "":
		return null
	var d = Status.SERVICOS[Status.servico_ativo].get("destino", "")
	for caixa in get_tree().get_nodes_in_group("caixas_correio"):
		if caixa.destino == d:
			return caixa
	return null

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
