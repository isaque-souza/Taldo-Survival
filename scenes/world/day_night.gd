extends CanvasModulate

# Pinta o mundo de acordo com a hora: claro de dia, alaranjado no
# amanhecer e no entardecer, azul-escuro à noite. O HUD fica de fora
# porque está num CanvasLayer próprio.

# Cada ponto do gradiente é uma hora do dia: 0 = 0:00, 0.5 = 12:00, 1 = 24:00.
# Dá para ajustar as cores no Inspector.
@export var cores: Gradient

func _process(_delta):
	var fracao_do_dia = fmod(Status.hora, 24 * 60) / (24 * 60)
	color = cores.sample(fracao_do_dia)
