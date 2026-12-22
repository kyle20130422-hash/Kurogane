extends Node2D

## TEMPORARY VECTOR PLACEHOLDERS — not final Boss art.
## Three silhouettes are intentionally distinct and are replaced by original
## sprite sheets once the art-generation quota and cleanup time are available.

func _draw() -> void:
	var actor: Node = get_parent()
	if actor == null:
		return
	var kind: int = int(actor.get("boss_kind"))
	var telegraph: float = float(actor.get("telegraph_ratio"))
	var phase_two: bool = bool(actor.get("phase_two"))

	if telegraph > 0.0:
		var pulse: float = 0.8 + 0.2 * sin(Time.get_ticks_msec() * 0.018)
		draw_arc(Vector2(0, 58), 82.0 + (1.0 - telegraph) * 16.0, PI, TAU, 40,
			Color(0.78, 0.20, 0.14, pulse), 4.0)

	match kind:
		0:
			_draw_dragon_lion(phase_two)
		1:
			_draw_tengu(phase_two)
		_:
			_draw_hashihime(phase_two)


func _draw_dragon_lion(phase_two: bool) -> void:
	var red := Color(0.62, 0.16, 0.10, 1.0)
	var gold := Color(0.82, 0.61, 0.23, 1.0)
	var dark := Color(0.19, 0.13, 0.12, 1.0)
	if phase_two:
		red = Color(0.30, 0.06, 0.06, 1.0)
		gold = Color(0.94, 0.30, 0.12, 1.0)

	# Lion half: round body, mane and mask-like head.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-92, 18), Vector2(-82, -42), Vector2(-26, -58),
		Vector2(4, -18), Vector2(-15, 48), Vector2(-75, 52)
	]), red)
	draw_circle(Vector2(-57, -36), 39.0, gold)
	draw_circle(Vector2(-58, -38), 24.0, red)
	draw_circle(Vector2(-66, -42), 4.5, Color(0.97, 0.86, 0.57))
	draw_circle(Vector2(-42, -42), 4.5, Color(0.97, 0.86, 0.57))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-84, -57), Vector2(-99, -88), Vector2(-67, -75),
		Vector2(-49, -89), Vector2(-35, -59)
	]), gold)

	# Dragon half: long arcing body and a smaller horned head.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-5, 25), Vector2(28, -4), Vector2(56, -27),
		Vector2(84, -11), Vector2(63, 19), Vector2(37, 48),
		Vector2(9, 54)
	]), Color(0.13, 0.39, 0.34, 1.0))
	draw_circle(Vector2(57, -35), 30.0, Color(0.16, 0.47, 0.39))
	draw_colored_polygon(PackedVector2Array([
		Vector2(40, -54), Vector2(26, -86), Vector2(53, -69),
		Vector2(70, -88), Vector2(72, -52)
	]), gold)
	draw_circle(Vector2(67, -39), 4.0, Color(0.98, 0.82, 0.52))
	draw_line(Vector2(-8, 17), Vector2(28, -7), gold, 5.0)
	draw_line(Vector2(12, 42), Vector2(51, 20), gold, 4.0)


func _draw_tengu(phase_two: bool) -> void:
	var robe := Color(0.15, 0.19, 0.25, 1.0)
	var wing := Color(0.10, 0.12, 0.17, 1.0)
	var mask := Color(0.72, 0.25, 0.16, 1.0)
	if phase_two:
		wing = Color(0.055, 0.06, 0.08, 1.0)
		mask = Color(0.90, 0.12, 0.08, 1.0)

	draw_colored_polygon(PackedVector2Array([
		Vector2(-30, -30), Vector2(-112, -90), Vector2(-82, -13),
		Vector2(-122, 24), Vector2(-35, 17)
	]), wing)
	draw_colored_polygon(PackedVector2Array([
		Vector2(30, -30), Vector2(112, -90), Vector2(82, -13),
		Vector2(122, 24), Vector2(35, 17)
	]), wing)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-42, -42), Vector2(38, -42), Vector2(57, 34),
		Vector2(0, 66), Vector2(-57, 34)
	]), robe)
	draw_circle(Vector2(0, -57), 32.0, mask)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -57), Vector2(0, -50), Vector2(12, -57),
		Vector2(5, -17), Vector2(-5, -17)
	]), Color(0.13, 0.07, 0.06))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-42, -83), Vector2(-26, -113), Vector2(23, -113),
		Vector2(42, -83), Vector2(28, -79), Vector2(-28, -79)
	]), Color(0.14, 0.11, 0.09))
	draw_line(Vector2(46, -7), Vector2(112, 45), Color(0.72, 0.64, 0.48), 7.0)
	draw_line(Vector2(100, 35), Vector2(120, 13), Color(0.72, 0.64, 0.48), 3.0)


func _draw_hashihime(phase_two: bool) -> void:
	var cloth := Color(0.60, 0.65, 0.66, 1.0)
	var hair := Color(0.12, 0.16, 0.21, 1.0)
	var water := Color(0.18, 0.43, 0.54, 0.9)
	if phase_two:
		cloth = Color(0.37, 0.43, 0.49, 1.0)
		water = Color(0.10, 0.22, 0.35, 0.95)

	draw_colored_polygon(PackedVector2Array([
		Vector2(-26, -70), Vector2(24, -70), Vector2(45, 8),
		Vector2(92, 57), Vector2(28, 43), Vector2(0, 65),
		Vector2(-31, 42), Vector2(-89, 59), Vector2(-43, 5)
	]), cloth)
	draw_circle(Vector2(0, -75), 25.0, Color(0.83, 0.78, 0.68))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-23, -96), Vector2(-47, -126), Vector2(-12, -111),
		Vector2(12, -111), Vector2(47, -126), Vector2(23, -96)
	]), hair)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8, -62), Vector2(10, -62), Vector2(7, -42), Vector2(-7, -42)
	]), Color(0.08, 0.10, 0.13))
	draw_line(Vector2(-91, 58), Vector2(-125, 75), water, 8.0)
	draw_line(Vector2(-45, 67), Vector2(-77, 84), water, 6.0)
	draw_line(Vector2(42, 66), Vector2(84, 82), water, 6.0)
	draw_arc(Vector2(0, 65), 112.0, PI * 1.05, PI * 1.95, 32, water, 5.0)
