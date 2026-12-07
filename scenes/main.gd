extends Node2D

# Cena do mundo. Enquanto ela está aberta, o relógio do Status anda;
# voltando para a tela inicial, ele para.

func _ready():
	Status.set_process(true)

func _exit_tree():
	Status.set_process(false)
