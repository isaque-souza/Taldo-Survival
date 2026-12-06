extends Node2D

# Um tufo de mato do lote. Só dá para cortar com a foice. Quem cria e
# mostra/esconde os tufos é o Lote, conforme Status.mato_restante.

func _ready():
	add_to_group("interactables")

func can_interact() -> bool:
	return visible

func interact():
	if Status.montado:
		Status.avisar("Desça da carroça para capinar (R)")
		return
	if not Status.tem_ferramenta("foice"):
		Status.avisar("Precisa de: Foice")
		return
	if not Status.gastar_energia(Status.MATO_ENERGIA):
		Status.avisar("Cansado demais para capinar!")
		return
	hide()
	Status.cortar_mato()
	if Status.mato_restante > 0:
		Status.avisar("Mato cortado (faltam %d)" % Status.mato_restante)

func _draw():
	draw_circle(Vector2(0, 0), 10, Color("#4F6B2A"))
	for i in range(-2, 3):
		draw_line(Vector2(i * 4, 2), Vector2(i * 6, -16 + abs(i) * 3), Color("#7FA03A"), 3.0)
	draw_line(Vector2(-1, 2), Vector2(2, -18), Color("#A3C455"), 2.0)
