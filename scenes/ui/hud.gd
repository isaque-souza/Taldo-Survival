extends CanvasLayer

# O "%" pega o nó pelo nome único na cena, não importa onde ele esteja
@onready var dia_label: Label = %DiaLabel
@onready var vida_bar: ProgressBar = %VidaBar
@onready var fome_bar: ProgressBar = %FomeBar
@onready var energia_bar: ProgressBar = %EnergiaBar
@onready var dinheiro_label: Label = %DinheiroLabel
@onready var aviso_label: Label = %AvisoLabel
@onready var moradia_label: Label = %MoradiaLabel

const AVISO_TEMPO = 2.0
var _aviso_tween: Tween

const ItemSlot = preload("res://scenes/ui/item_slot.gd")
# Ícones da folha art/ui/icones.png ao lado de cada linha do painel
const ICONE_CORACAO = 14
const ICONE_PAO = 6
const ICONE_RAIO = 15
const ICONE_MOEDA = 13

func _ready():
	aviso_label.modulate.a = 0.0
	Status.aviso.connect(_mostrar_aviso)
	_por_icone(vida_bar.get_parent(), ICONE_CORACAO)
	_por_icone(fome_bar.get_parent(), ICONE_PAO)
	_por_icone(energia_bar.get_parent(), ICONE_RAIO)
	# O dinheiro é um Label solto no painel: ganha uma linha própria com a moeda
	var linha = HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	var painel = dinheiro_label.get_parent()
	painel.add_child(linha)
	painel.move_child(linha, dinheiro_label.get_index())
	dinheiro_label.reparent(linha)
	_por_icone(linha, ICONE_MOEDA)

func _por_icone(linha: Control, indice: int):
	var ic = TextureRect.new()
	ic.texture = ItemSlot.icone(indice)
	ic.custom_minimum_size = ItemSlot.ICONE * 2.0
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	linha.add_child(ic)
	linha.move_child(ic, 0)

# Mostra a mensagem, espera um pouco e some devagar
func _mostrar_aviso(texto: String):
	aviso_label.text = texto
	aviso_label.modulate.a = 1.0
	if _aviso_tween:
		_aviso_tween.kill()  # aviso novo substitui o anterior
	_aviso_tween = create_tween()
	_aviso_tween.tween_interval(AVISO_TEMPO)
	_aviso_tween.tween_property(aviso_label, "modulate:a", 0.0, 0.5)

func _process(_delta):
	# Lê o Status (autoload) todo frame e atualiza a tela
	dia_label.text = "Dia %d · %s" % [Status.dia, Status.hora_texto()]
	vida_bar.value = Status.vida
	fome_bar.value = Status.fome
	energia_bar.value = Status.energia
	dinheiro_label.text = "Dinheiro: $" + str(Status.dinheiro)
	moradia_label.text = Moradia.moradia_texto()
	# Vermelho quando está devendo
	moradia_label.modulate = Color("#FF8A80") if Moradia.divida > 0 else Color.WHITE
