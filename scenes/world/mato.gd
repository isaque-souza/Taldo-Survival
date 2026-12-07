extends Node2D

# Em 2×: em 3× os tufos se encostariam no lote
const TEX = preload("res://art/mundo/mato.png")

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
	Arte.desenhar(self, TEX, 2.0, 4.0, 2, 0)  # quadro 0 = inteiro (cortado, o tufo some)
