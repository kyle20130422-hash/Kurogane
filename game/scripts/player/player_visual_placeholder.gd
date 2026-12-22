extends Node2D

## TEMPORARY VECTOR PLACEHOLDER — not final character art.
## Replace this node's drawing with approved sprite sheets when art is ready.
## The controller and gameplay state remain independent of this visual.

func _draw() -> void:
	var actor: Node = get_parent()
	if actor == null:
		return

	var is_attacking: bool = bool(actor.get("attack_pose"))
	var is_parrying: bool = bool(actor.get("parry_active"))
	var is_healing: bool = bool(actor.get("healing"))
	var hurt_flash: float = float(actor.get("_hurt_timer")) > 0.0

	var scarf_color := Color(0.34, 0.19, 0.15, 1.0)
	var robe_color := Color(0.055, 0.12, 0.22, 1.0)
	var trim_color := Color(0.62, 0.12, 0.12, 1.0)
	if hurt_flash:
		robe_color = Color(0.65, 0.18, 0.18, 1.0)

	# Torn travel scarf and light cloth silhouette.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -28), Vector2(-40, -18), Vector2(-74, -8),
		Vector2(-49, 7), Vector2(-18, 1), Vector2(7, 18)
	]), scarf_color)
	draw_line(Vector2(-43, -16), Vector2(-69, -8), Color(0.55, 0.34, 0.25), 3.0)

	# Hakama and wrapped lower legs.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-20, 2), Vector2(20, 2), Vector2(17, 33),
		Vector2(5, 38), Vector2(-4, 29), Vector2(-13, 39), Vector2(-23, 31)
	]), Color(0.035, 0.045, 0.065, 1.0))
	draw_line(Vector2(-15, 30), Vector2(-11, 39), Color(0.65, 0.59, 0.48), 4.0)
	draw_line(Vector2(12, 30), Vector2(17, 39), Color(0.65, 0.59, 0.48), 4.0)
	draw_line(Vector2(-18, 43), Vector2(-4, 43), Color(0.16, 0.12, 0.09), 5.0)
	draw_line(Vector2(9, 43), Vector2(23, 43), Color(0.16, 0.12, 0.09), 5.0)

	# Kimono body with red collar.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22, -38), Vector2(18, -38), Vector2(27, 7),
		Vector2(15, 17), Vector2(-19, 15), Vector2(-29, 4)
	]), robe_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, -37), Vector2(7, -34), Vector2(17, 2),
		Vector2(7, 7), Vector2(-1, -12)
	]), trim_color)
	draw_line(Vector2(-21, -21), Vector2(-31, -3), robe_color, 9.0)

	# White, expressionless mask.
	draw_circle(Vector2(0, -52), 15.0, Color(0.91, 0.88, 0.79, 1.0))
	draw_arc(Vector2(0, -52), 15.0, 0.0, TAU, 36, Color(0.36, 0.32, 0.28), 1.4)

	# Straw hat: broad brim and simple crown.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-42, -65), Vector2(-29, -73), Vector2(28, -73),
		Vector2(43, -64), Vector2(25, -59), Vector2(-27, -59)
	]), Color(0.48, 0.36, 0.22, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18, -72), Vector2(-12, -88), Vector2(12, -88),
		Vector2(21, -72)
	]), Color(0.56, 0.43, 0.27, 1.0))
	draw_line(Vector2(-38, -65), Vector2(39, -65), Color(0.78, 0.62, 0.37), 2.0)

	# Single katana, intentionally simple until the sprite animation package exists.
	if is_attacking:
		draw_line(Vector2(17, -12), Vector2(95, -43 - float(actor.get("attack_stage")) * 7.0), Color(0.82, 0.85, 0.84), 7.0)
		draw_line(Vector2(17, -12), Vector2(95, -43 - float(actor.get("attack_stage")) * 7.0), Color(0.23, 0.26, 0.29), 2.0)
	else:
		draw_line(Vector2(18, -6), Vector2(45, 15), Color(0.76, 0.79, 0.8), 4.0)
		draw_line(Vector2(13, -7), Vector2(24, 1), Color(0.42, 0.2, 0.12), 4.0)

	if is_parrying:
		draw_arc(Vector2(28, -22), 44.0, -1.1, 1.1, 24, Color(0.72, 0.84, 0.88, 0.95), 4.0)
	if is_healing:
		for index in range(3):
			var angle: float = float(index) * TAU / 3.0
			draw_circle(Vector2(cos(angle) * 34.0, -54.0 + sin(angle) * 20.0), 4.0, Color(0.86, 0.65, 0.27, 0.9))
