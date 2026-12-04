
extends Node

# Quanto cai por segundo
const FOME_POR_SEGUNDO = 0.5
const ENERGIA_POR_SEGUNDO = 0.2

var fome: float = 100.0
var energia: float = 100.0
var dinheiro: int = 0

func _process(delta):
		fome -= FOME_POR_SEGUNDO * delta
		energia -= ENERGIA_POR_SEGUNDO * delta

		fome = clamp(fome, 0.0, 100.0)
		energia = clamp(energia, 0.0, 100.0)
