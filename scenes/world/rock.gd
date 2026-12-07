extends ResourceNode

const TEX = preload("res://art/mundo/pedra.png")

func _draw():
	Arte.desenhar(self, TEX, 3.0, 6.0)
