extends ResourceNode

const TEX = preload("res://art/mundo/veio_minerio.png")

# Veio de minério: pedra escura com pontos alaranjados. Só sai com picareta
# (exige_ferramenta na cena).

func _draw():
	Arte.desenhar(self, TEX, 3.0, 6.0)
