extends Node

# Quanto cai por segundo
const FOME_POR_SEGUNDO = 0.5
const ENERGIA_POR_SEGUNDO = 0.2

var fome: float = 100.0
var energia: float = 100.0
var dinheiro: int = 0

# Inventário: tipo do recurso -> quantidade
var recursos: Dictionary = {
	"madeira": 0,
	"pedra": 0,
}

func _process(delta):
	fome -= FOME_POR_SEGUNDO * delta
	energia -= ENERGIA_POR_SEGUNDO * delta

	fome = clamp(fome, 0.0, 100.0)
	energia = clamp(energia, 0.0, 100.0)

# Tenta gastar energia. Retorna false se não tiver o suficiente.
func gastar_energia(quantidade: float) -> bool:
	if energia < quantidade:
		return false
	energia -= quantidade
	return true

func adicionar_recurso(tipo: String, quantidade: int = 1):
	recursos[tipo] = recursos.get(tipo, 0) + quantidade
