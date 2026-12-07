extends StaticBody2D

const TEX = preload("res://art/predios/casa.png")

# Casa própria: construída no modo B depois de comprar na imobiliária.
# Ao ficar pronta, a cama da cidade vem para dentro dela: F perto da porta
# dorme, e é aqui que você acorda e renasce. O aluguel acaba.

func _ready():
	# A fantasma do modo construção também é esta cena, só que desligada
	if process_mode == Node.PROCESS_MODE_DISABLED:
		return
	Moradia.mudar_para_casa()
	var cama = get_tree().get_first_node_in_group("cama")
	if cama:
		cama.mudar_para(global_position)

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
