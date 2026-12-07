extends Node2D

# Em 2×: em 3× os tufos se encostariam no lote
const TEX = preload("res://art/mundo/mato.png")

# Um tufo de mato do lote. Só dá para cortar com a foice. Quem cria e
# mostra/esconde os tufos é o Lote, conforme Servicos.mato_restante.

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
	if not Status.gastar_energia(Servicos.MATO_ENERGIA):
		Status.avisar("Cansado demais para capinar!")
		return
	hide()
	Servicos.cortar_mato()
	if Servicos.mato_restante > 0:
		Status.avisar("Mato cortado (faltam %d)" % Servicos.mato_restante)

func _draw():
	Arte.desenhar(self, TEX, 2.0, 4.0, 2, 0)  # quadro 0 = inteiro (cortado, o tufo some)
