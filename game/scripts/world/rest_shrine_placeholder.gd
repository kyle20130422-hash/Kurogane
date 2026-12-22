extends Node2D

## TEMPORARY VECTOR PROP — the final save-shrine art will replace this drawing.

func _draw() -> void:
	_draw_ellipse(Vector2(0, 34), Vector2(48, 12), Color(0.015, 0.02, 0.03, 0.32))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-28, 24), Vector2(-23, -38), Vector2(23, -38), Vector2(28, 24)
	]), Color(0.25, 0.20, 0.15, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-38, -38), Vector2(0, -72), Vector2(38, -38),
		Vector2(26, -31), Vector2(-26, -31)
	]), Color(0.36, 0.10, 0.09, 1.0))
	draw_rect(Rect2(-15, -29, 30, 42), Color(0.87, 0.72, 0.43, 0.82))
	draw_circle(Vector2(0, -10), 10.0, Color(1.0, 0.79, 0.39, 0.85))
	draw_line(Vector2(-41, 26), Vector2(41, 26), Color(0.56, 0.43, 0.28), 5.0)


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for point_index in range(32):
		var angle: float = TAU * float(point_index) / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
