extends StaticBody2D

# Casa própria: construída no modo B depois de comprar na imobiliária.
# Ao ficar pronta, a cama da cidade vem para dentro dela: F perto da porta
# dorme, e é aqui que você acorda e renasce. O aluguel acaba.

func _ready():
	# A fantasma do modo construção também é esta cena, só que desligada
	if process_mode == Node.PROCESS_MODE_DISABLED:
		return
	Status.mudar_para_casa()
	var cama = get_tree().get_first_node_in_group("cama")
	if cama:
		cama.mudar_para(global_position)

func _draw():
	# Sombra
	draw_rect(Rect2(-60, -4, 120, 12), Color("#3F5A30"))

	# Paredes de tábua
	draw_rect(Rect2(-54, -62, 108, 62), Color("#C99A62"))
	for y in range(-54, 0, 10):
		draw_line(Vector2(-54, y), Vector2(54, y), Color("#A97C48"), 1.0)

	# Telhado
	draw_colored_polygon(PackedVector2Array([
		Vector2(-64, -60), Vector2(64, -60), Vector2(0, -104),
	]), Color("#3E5F8A"))
	draw_line(Vector2(-64, -60), Vector2(64, -60), Color("#2C4566"), 3.0)

	# Chaminé
	draw_rect(Rect2(26, -100, 12, 26), Color("#7A6E64"))

	# Porta e maçaneta de ferro
	draw_rect(Rect2(-12, -34, 24, 34), Color("#6E4628"))
	draw_circle(Vector2(7, -17), 2, Color("#B4BABD"))

	# Janelas com luz amarelada
	draw_rect(Rect2(-44, -48, 20, 16), Color("#F2D98A"))
	draw_rect(Rect2(24, -48, 20, 16), Color("#F2D98A"))
	draw_line(Vector2(-34, -48), Vector2(-34, -32), Color("#6E4628"), 2.0)
	draw_line(Vector2(34, -48), Vector2(34, -32), Color("#6E4628"), 2.0)
