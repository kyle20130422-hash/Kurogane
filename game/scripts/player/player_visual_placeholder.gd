extends Node2D

## TEMPORARY VECTOR PLACEHOLDER — not final character art.
## Pose changes are driven by the gameplay controller. Replace this drawing
## with the approved sprite animation set when final art is produced.

func _draw() -> void:
	var actor: Node = get_parent()
	if actor == null:
		return
	if not actor.has_method("is_on_floor"):
		actor = actor.get_parent()
	if actor == null:
		return

	var velocity: Vector2 = actor.get("velocity")
	var facing_direction: float = float(actor.get("facing"))
	var is_on_ground: bool = bool(actor.call("is_on_floor"))
	var is_attacking: bool = bool(actor.get("attack_pose"))
	var attack_stage: int = int(actor.get("attack_stage"))
	var is_parrying: bool = bool(actor.get("parry_active"))
	var is_healing: bool = bool(actor.get("healing"))
	var is_dashing: bool = float(actor.get("_dash_timer")) > 0.0
	var is_hurt: bool = float(actor.get("_hurt_timer")) > 0.0

	var running: bool = is_on_ground and absf(velocity.x) > 35.0 and not is_dashing
	var tick: float = float(Time.get_ticks_msec()) / 1000.0
	var stride: float = sin(tick * 13.0) if running else 0.0
	var bob: float = absf(stride) * 3.2 if running else sin(tick * 2.4) * 1.2
	var body_lift: float = -7.0 if not is_on_ground and velocity.y < 0.0 else 3.5 if not is_on_ground else 0.0
	var crouch: float = 10.0 if is_dashing else 0.0
	var lean: float = clampf(velocity.x / 340.0, -1.0, 1.0) * 4.0
	var body_offset := Vector2(lean, body_lift + bob + crouch)

	var scarf_color := Color(0.34, 0.19, 0.15, 1.0)
	var robe_color := Color(0.055, 0.12, 0.22, 1.0)
	var trim_color := Color(0.62, 0.12, 0.12, 1.0)
	if is_hurt:
		robe_color = Color(0.78, 0.22, 0.19, 1.0)

	# Torn travel scarf — it trails behind the current movement.
	var scarf_trail: float = -12.0 if velocity.x * facing_direction > 30.0 else 12.0
	if is_dashing:
		scarf_trail -= 24.0
	draw_colored_polygon(PackedVector2Array([
		body_offset + Vector2(-8, -28),
		body_offset + Vector2(-40 + scarf_trail * 0.25, -18),
		body_offset + Vector2(-74 + scarf_trail, -8),
		body_offset + Vector2(-49 + scarf_trail * 0.7, 7),
		body_offset + Vector2(-18, 1),
		body_offset + Vector2(7, 18)
	]), scarf_color)
	draw_line(body_offset + Vector2(-43, -16), body_offset + Vector2(-69 + scarf_trail, -8),
		Color(0.55, 0.34, 0.25), 3.0)

	# Legs, wraps and sandals. Run stride is procedural and remains inside
	# the player's collision capsule during this temporary animation pass.
	var left_step: float = stride * 8.0 if running else 0.0
	var right_step: float = -stride * 8.0 if running else 0.0
	var leg_drop: float = 13.0 if is_dashing else 0.0
	if not is_on_ground:
		left_step = -8.0
		right_step = 7.0
		draw_line(body_offset + Vector2(-12, 8), body_offset + Vector2(-20 + left_step, 34 + leg_drop),
			Color(0.035, 0.045, 0.065), 12.0)
		draw_line(body_offset + Vector2(10, 8), body_offset + Vector2(17 + right_step, 31 + leg_drop),
			Color(0.035, 0.045, 0.065), 12.0)
	else:
		draw_colored_polygon(PackedVector2Array([
			body_offset + Vector2(-20, 2), body_offset + Vector2(20, 2),
			body_offset + Vector2(17 + right_step, 33),
			body_offset + Vector2(5 + right_step, 38),
			body_offset + Vector2(-4 + left_step, 29),
			body_offset + Vector2(-13 + left_step, 39),
			body_offset + Vector2(-23, 31)
		]), Color(0.035, 0.045, 0.065, 1.0))
	draw_line(body_offset + Vector2(-15 + left_step, 30), body_offset + Vector2(-11 + left_step, 39),
		Color(0.65, 0.59, 0.48), 4.0)
	draw_line(body_offset + Vector2(12 + right_step, 30), body_offset + Vector2(17 + right_step, 39),
		Color(0.65, 0.59, 0.48), 4.0)
	draw_line(body_offset + Vector2(-18 + left_step, 43), body_offset + Vector2(-4 + left_step, 43),
		Color(0.16, 0.12, 0.09), 5.0)
	draw_line(body_offset + Vector2(9 + right_step, 43), body_offset + Vector2(23 + right_step, 43),
		Color(0.16, 0.12, 0.09), 5.0)

	# Kimono body and red collar.
	draw_colored_polygon(PackedVector2Array([
		body_offset + Vector2(-22, -38), body_offset + Vector2(18, -38),
		body_offset + Vector2(27, 7), body_offset + Vector2(15, 17),
		body_offset + Vector2(-19, 15), body_offset + Vector2(-29, 4)
	]), robe_color)
	draw_colored_polygon(PackedVector2Array([
		body_offset + Vector2(-5, -37), body_offset + Vector2(7, -34),
		body_offset + Vector2(17, 2), body_offset + Vector2(7, 7),
		body_offset + Vector2(-1, -12)
	]), trim_color)

	# Arm pose changes for attack, parry, heal and hurt states.
	var arm_end := Vector2(34, -6)
	if is_attacking:
		arm_end = Vector2(23, -19)
	elif is_parrying:
		arm_end = Vector2(27, -34)
	elif is_healing:
		arm_end = Vector2(25, -52)
	elif is_hurt:
		arm_end = Vector2(18, 5)
	draw_line(body_offset + Vector2(-21, -25), body_offset + Vector2(-31, -3),
		robe_color, 9.0)
	draw_line(body_offset + Vector2(17, -24), body_offset + arm_end,
		robe_color, 10.0)
	draw_circle(body_offset + arm_end, 5.5, Color(0.74, 0.57, 0.39, 1.0))

	# White, expressionless mask and broad straw hat.
	draw_circle(body_offset + Vector2(0, -52), 15.0, Color(0.91, 0.88, 0.79, 1.0))
	draw_arc(body_offset + Vector2(0, -52), 15.0, 0.0, TAU, 36, Color(0.36, 0.32, 0.28), 1.4)
	draw_colored_polygon(PackedVector2Array([
		body_offset + Vector2(-42, -65), body_offset + Vector2(-29, -73),
		body_offset + Vector2(28, -73), body_offset + Vector2(43, -64),
		body_offset + Vector2(25, -59), body_offset + Vector2(-27, -59)
	]), Color(0.48, 0.36, 0.22, 1.0))
	draw_colored_polygon(PackedVector2Array([
		body_offset + Vector2(-18, -72), body_offset + Vector2(-12, -88),
		body_offset + Vector2(12, -88), body_offset + Vector2(21, -72)
	]), Color(0.56, 0.43, 0.27, 1.0))
	draw_line(body_offset + Vector2(-38, -65), body_offset + Vector2(39, -65),
		Color(0.78, 0.62, 0.37), 2.0)

	# One katana. The blade pose follows the current attack stage.
	if is_attacking:
		var blade_end := Vector2(95, -43 - float(attack_stage) * 7.0)
		if attack_stage == 2:
			blade_end = Vector2(82, -84)
		elif attack_stage == 3:
			blade_end = Vector2(112, -19)
		draw_line(body_offset + Vector2(17, -12), body_offset + blade_end,
			Color(0.82, 0.85, 0.84), 7.0)
		draw_line(body_offset + Vector2(17, -12), body_offset + blade_end,
			Color(0.23, 0.26, 0.29), 2.0)
	else:
		draw_line(body_offset + Vector2(18, -6), body_offset + Vector2(45, 15),
			Color(0.76, 0.79, 0.8), 4.0)
		draw_line(body_offset + Vector2(13, -7), body_offset + Vector2(24, 1),
			Color(0.42, 0.2, 0.12), 4.0)

	if is_parrying:
		draw_arc(body_offset + Vector2(28, -22), 44.0, -1.1, 1.1, 24,
			Color(0.72, 0.84, 0.88, 0.95), 4.0)
	if is_healing:
		for index in range(3):
			var angle: float = float(index) * TAU / 3.0
			draw_circle(body_offset + Vector2(cos(angle) * 34.0, -54.0 + sin(angle) * 20.0),
				4.0, Color(0.86, 0.65, 0.27, 0.9))
	if is_dashing:
		draw_arc(body_offset + Vector2(-16, -17), 42.0, -0.8, 0.8, 24,
			Color(0.75, 0.79, 0.84, 0.62), 3.0)
