extends CanvasLayer

# Transição de dormir: escurece, mostra o novo dia e clareia de novo

const FADE_TEMPO = 0.6
const ESPERA_NO_ESCURO = 1.0

@onready var fundo: ColorRect = %Fundo
@onready var dia_label: Label = %DiaLabel

var sleeping: bool = false

func _ready():
	hide()

func sleep(foi_desmaio: bool = false):
	if sleeping:
		return
	sleeping = true
	get_tree().paused = true  # o mundo para enquanto dorme

	fundo.modulate.a = 0.0
	dia_label.modulate.a = 0.0
	show()

	# Escurece a tela
	var tween = create_tween()
	tween.tween_property(fundo, "modulate:a", 1.0, FADE_TEMPO)
	await tween.finished

	# No escuro: passa a noite e mostra o dia novo
	Status.dormir(foi_desmaio)

	dia_label.text = "Dia %d" % Status.dia
	if foi_desmaio:
		_levar_player_para_cama()
		dia_label.text = "Você desmaiou de cansaço...\n\nDia %d" % Status.dia
	tween = create_tween()
	tween.tween_property(dia_label, "modulate:a", 1.0, 0.3)
	await get_tree().create_timer(ESPERA_NO_ESCURO).timeout

	# Clareia
	tween = create_tween()
	tween.set_parallel()
	tween.tween_property(fundo, "modulate:a", 0.0, FADE_TEMPO)
	tween.tween_property(dia_label, "modulate:a", 0.0, FADE_TEMPO)
	await tween.finished

	hide()
	get_tree().paused = false
	sleeping = false

# Cochilo de dia: mesma transição, mas o dia continua
func cochilar():
	if sleeping:
		return
	sleeping = true
	get_tree().paused = true

	fundo.modulate.a = 0.0
	dia_label.modulate.a = 0.0
	show()

	var tween = create_tween()
	tween.tween_property(fundo, "modulate:a", 1.0, FADE_TEMPO)
	await tween.finished

	Status.cochilar()

	dia_label.text = "Você cochilou...\n\n%s" % Status.hora_texto()
	tween = create_tween()
	tween.tween_property(dia_label, "modulate:a", 1.0, 0.3)
	await get_tree().create_timer(ESPERA_NO_ESCURO).timeout

	tween = create_tween()
	tween.set_parallel()
	tween.tween_property(fundo, "modulate:a", 0.0, FADE_TEMPO)
	tween.tween_property(dia_label, "modulate:a", 0.0, FADE_TEMPO)
	await tween.finished

	hide()
	get_tree().paused = false
	sleeping = false

# Morreu: escurece, acorda na cama no dia seguinte. Os itens ficaram na lápide.
func morrer():
	if sleeping:
		return
	sleeping = true
	get_tree().paused = true

	fundo.modulate.a = 0.0
	dia_label.modulate.a = 0.0
	show()

	var tween = create_tween()
	tween.tween_property(fundo, "modulate:a", 1.0, FADE_TEMPO)
	await tween.finished

	Status.renascer()
	_levar_player_para_cama()
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.limpar_combate()
	dia_label.text = "Você morreu...\nO que carregava ficou na lápide.\n\nDia %d" % Status.dia
	tween = create_tween()
	tween.tween_property(dia_label, "modulate:a", 1.0, 0.3)
	await get_tree().create_timer(ESPERA_NO_ESCURO * 2).timeout

	tween = create_tween()
	tween.set_parallel()
	tween.tween_property(fundo, "modulate:a", 0.0, FADE_TEMPO)
	tween.tween_property(dia_label, "modulate:a", 0.0, FADE_TEMPO)
	await tween.finished

	hide()
	get_tree().paused = false
	sleeping = false

func _levar_player_para_cama():
	var player = get_tree().get_first_node_in_group("player")
	if player:
		# A SleepScreen é filha da cama: acorda logo abaixo dela
		player.global_position = get_parent().global_position + Vector2(0, 30)
