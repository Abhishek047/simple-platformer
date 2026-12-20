extends Marker2D

func _draw() -> void:
	if OS.is_debug_build():
		draw_circle(Vector2.ZERO, 3.0, Color.RED)
