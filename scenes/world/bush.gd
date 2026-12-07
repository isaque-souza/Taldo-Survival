extends StaticBody2D

const TEX = preload("res://art/mundo/arbusto.png")

func _draw():
	Arte.desenhar(self, TEX, 3.0, 4.0)
