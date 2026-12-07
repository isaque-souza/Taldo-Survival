class_name Arte

# Desenha um sprite com a origem no "pé" (centro de baixo), como as cenas
# do mundo esperam. Escala 3 = a mesma dos tiles do Kenney (16 px → 48 px);
# personagens usam 2. "afunda" desce o desenho uns pixels abaixo da origem
# (sombra/grama da base). Folhas com vários quadros lado a lado: quadros e quadro.
static func desenhar(no: CanvasItem, tex: Texture2D, escala := 3.0, afunda := 0.0,
		quadros := 1, quadro := 0, cor := Color.WHITE) -> Rect2:
	var q = Vector2(tex.get_width() / float(quadros), tex.get_height())
	var tam = q * escala
	var destino = Rect2(Vector2(-tam.x / 2, -tam.y + afunda), tam)
	no.draw_texture_rect_region(tex, destino, Rect2(Vector2(q.x * quadro, 0), q), cor)
	return destino  # para posicionar nome/barra de vida acima
