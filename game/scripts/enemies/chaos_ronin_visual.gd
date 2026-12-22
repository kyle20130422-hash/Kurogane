extends Node2D

## Temporary procedural silhouette, not final game art.

func _draw() -> void:
	var actor: Node = get_parent()
	if actor == null:
		return
	var telegraph: float = float(actor.get("telegraph_ratio"))
	var defeated_state: bool = int(actor.get("state")) == 6
	var coat := Color(0.105, 0.12, 0.16, 1.0)
	var edge := Color(0.42, 0.16, 0.13, 1.0)
	var mask := Color(0.72, 0.68, 0.58, 1.0)
	if defeated_state:
		coat.a = 0.3
		edge.a = 0.25
		mask.a = 0.3
	var pulse: float = 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.012)

	draw_colored_polygon(PackedVector2Array([
		Vector2(-24, -37), Vector2(24, -37), Vector2(35, 24),
		Vector2(17, 52), Vector2(2, 39), Vector2(-14, 55), Vector2(-37, 24)
	]), coat)
	draw_line(Vector2(-17, 8), Vector2(-25, 46), edge, 6.0)
	draw_line(Vector2(15, 8), Vector2(24, 46), edge, 6.0)
	draw_line(Vector2(-28, 47), Vector2(-38, 53), Color(0.48, 0.39, 0.28, 1.0), 5.0)
	draw_line(Vector2(20, 46), Vector2(34, 53), Color(0.48, 0.39, 0.28, 1.0), 5.0)

	draw_circle(Vector2(0, -57), 23.0, mask)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-37, -73), Vector2(-30, -88), Vector2(-7, -96),
		Vector2(21, -91), Vector2(39, -73), Vector2(23, -69), Vector2(-22, -69)
	]), Color(0.20, 0.17, 0.14, 1.0))
	draw_line(Vector2(-10, -58), Vector2(-2, -50), Color(0.13, 0.08, 0.08, 1.0), 3.0)
	draw_line(Vector2(7, -59), Vector2(15, -53), Color(0.13, 0.08, 0.08, 1.0), 3.0)
	draw_circle(Vector2(7, -58), 3.5, Color(0.82, 0.12, 0.08, pulse if not defeated_state else 0.0))

	var blade_end := Vector2(80, -49) if telegraph < 0.95 else Vector2(73, -66)
	draw_line(Vector2(25, -8), blade_end, Color(0.65, 0.68, 0.67, 1.0), 5.0)
	draw_line(Vector2(19, -3), Vector2(33, 8), Color(0.62, 0.39, 0.22, 1.0), 6.0)
	if telegraph > 0.0:
		draw_arc(Vector2(0, -5), 70.0 + (1.0 - telegraph) * 14.0, -0.9, 0.9, 24,
			Color(0.78, 0.19, 0.12, 0.82), 3.0)
