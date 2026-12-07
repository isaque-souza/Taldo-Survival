extends ResourceNode

# Árvore: cortada, vira toco até rebrotar (em vez de sumir).
# Sprites em 3×, como os tiles do mapa.
const TEX_ARVORE = preload("res://art/mundo/arvore.png")
const TEX_TOCO = preload("res://art/mundo/toco.png")
const ESCALA = 3.0
const AFUNDA = 6.0  # o tufo de grama do desenho fica um pouco abaixo da origem

func _set_active(active: bool):
	super(active)
	visible = true  # o toco continua aparecendo
	queue_redraw()

func _draw():
	var tex = TEX_ARVORE if available else TEX_TOCO
	var tam = tex.get_size() * ESCALA
	draw_texture_rect(tex, Rect2(Vector2(-tam.x / 2, -tam.y + AFUNDA), tam), false)
