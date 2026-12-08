extends CanvasLayer

# Inventário: E abre e fecha (Esc também fecha). Mostra recursos e
# ferramentas em slots. Cada recurso tem limite (Status.LIMITE_CARREGAR);
# os slots vazios são só para dar a cara de inventário.

const SLOTS_MINIMOS = 12
const ItemSlot = preload("res://scenes/ui/item_slot.gd")

@onready var grade: GridContainer = %Grade
@onready var nome_label: Label = %NomeLabel

func _ready():
	hide()

func _unhandled_input(event):
	if event.is_action_pressed("inventory"):
		if visible:
			close()
		elif not get_tree().paused:  # não abre por cima da loja, escola etc.
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()

func open():
	_montar()
	show()
	get_tree().paused = true

func close():
	hide()
	get_tree().paused = false

func _montar():
	for filho in grade.get_children():
		grade.remove_child(filho)
		filho.queue_free()

	var usados = 0
	for tipo in Status.recursos:
		var qtd = Status.recursos[tipo]
		if qtd > 0:
			_adicionar(tipo, qtd, Status.nome_recurso(tipo))
			usados += 1
	for id in Status.ferramentas:
		_adicionar(id, 0, Status.FERRAMENTAS[id].nome)
		usados += 1
	for i in range(usados, SLOTS_MINIMOS):
		_adicionar("", 0, "")

	nome_label.text = "Vazio" if usados == 0 else "Passe o mouse num item para ver o nome"

func _adicionar(item: String, qtd: int, nome: String):
	var slot = ItemSlot.new()
	slot.configurar(item, qtd, nome)
	if item != "":
		slot.mouse_entered.connect(func(): nome_label.text = nome + ("  ×%d de %d" % [qtd, Status.LIMITE_CARREGAR] if qtd > 0 else ""))
	grade.add_child(slot)
