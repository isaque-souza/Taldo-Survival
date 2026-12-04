
extends Polygon2D

func _ready():
	polygon = PackedVector2Array([
		Vector2(-2000, -2000),
		Vector2(2000, -2000),
		Vector2(2000, 2000),
		Vector2(-2000, 2000)
	])

	color = Color("#668C4A")
