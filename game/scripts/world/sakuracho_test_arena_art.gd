extends Node2D

## TEMPORARY VECTOR BACKDROP — environment art is not final.
## Drawn in code so gameplay can be tested without consuming image quota.

func _draw() -> void:
	draw_rect(Rect2(-200, -150, 3000, 1250), Color(0.075, 0.085, 0.13, 1.0))
	draw_rect(Rect2(-200, 500, 3000, 420), Color(0.15, 0.12, 0.15, 1.0))

	# Moon and layered distant hills.
	draw_circle(Vector2(2050, 170), 92.0, Color(0.82, 0.73, 0.57, 0.82))
	draw_circle(Vector2(2080, 145), 92.0, Color(0.075, 0.085, 0.13, 0.78))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-100, 520), Vector2(170, 310), Vector2(420, 465),
		Vector2(770, 270), Vector2(1100, 485), Vector2(1460, 320),
		Vector2(1760, 480), Vector2(2110, 285), Vector2(2600, 500),
		Vector2(2600, 900), Vector2(-100, 900)
	]), Color(0.12, 0.16, 0.20, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-100, 650), Vector2(260, 505), Vector2(610, 625),
		Vector2(980, 470), Vector2(1330, 640), Vector2(1690, 495),
		Vector2(2040, 640), Vector2(2360, 490), Vector2(2600, 610),
		Vector2(2600, 910), Vector2(-100, 910)
	]), Color(0.16, 0.14, 0.17, 1.0))

	# Distant town silhouettes.
	for x in range(80, 2450, 360):
		var base_y: float = 810.0 + float(int(x / 360) % 2) * 18.0
		var width: float = 210.0
		draw_rect(Rect2(x, base_y - 180.0, width, 180.0), Color(0.075, 0.075, 0.095, 1.0))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 22.0, base_y - 180.0),
			Vector2(x + width * 0.5, base_y - 238.0),
			Vector2(x + width + 22.0, base_y - 180.0),
			Vector2(x + width, base_y - 165.0),
			Vector2(x, base_y - 165.0)
		]), Color(0.20, 0.10, 0.10, 1.0))
		for window_index in range(3):
			draw_rect(Rect2(x + 28.0 + float(window_index) * 62.0, base_y - 112.0, 22.0, 36.0),
				Color(0.74, 0.45, 0.24, 0.34))

	# Cherry tree trunks and branches.
	for tree_x in [130.0, 640.0, 2010.0, 2390.0]:
		draw_line(Vector2(tree_x, 850), Vector2(tree_x + 18.0, 520), Color(0.12, 0.075, 0.065), 17.0)
		draw_line(Vector2(tree_x + 8.0, 650), Vector2(tree_x - 112.0, 540), Color(0.12, 0.075, 0.065), 9.0)
		draw_line(Vector2(tree_x + 12.0, 625), Vector2(tree_x + 120.0, 500), Color(0.12, 0.075, 0.065), 8.0)
		for petal_index in range(7):
			var petal_x: float = tree_x - 105.0 + float(petal_index) * 34.0
			var petal_y: float = 510.0 - float((petal_index * 19) % 62)
			draw_circle(Vector2(petal_x, petal_y), 18.0, Color(0.52, 0.24, 0.32, 0.74))

	# Festival ropes, lanterns and the testing stage.
	draw_line(Vector2(520, 390), Vector2(1880, 430), Color(0.31, 0.22, 0.17), 5.0)
	for lantern_x in range(600, 1850, 170):
		var lantern_y: float = 405.0 + float(lantern_x - 520) * 0.029
		draw_line(Vector2(lantern_x, lantern_y), Vector2(lantern_x, lantern_y + 34.0), Color(0.5, 0.34, 0.22), 2.0)
		draw_rect(Rect2(lantern_x - 15.0, lantern_y + 32.0, 30.0, 46.0),
			Color(0.65, 0.17, 0.12, 0.82))
		draw_rect(Rect2(lantern_x - 8.0, lantern_y + 37.0, 16.0, 36.0),
			Color(0.96, 0.69, 0.34, 0.7))
		draw_circle(Vector2(lantern_x, lantern_y + 56.0), 25.0, Color(0.88, 0.42, 0.18, 0.09))

	draw_rect(Rect2(980, 825, 700, 48), Color(0.20, 0.14, 0.12, 1.0))
	draw_line(Vector2(980, 824), Vector2(1680, 824), Color(0.55, 0.36, 0.22, 1.0), 5.0)

	# Foreground petal motes.
	for mote in range(36):
		var px: float = float((mote * 173) % 2500)
		var py: float = float(250 + ((mote * 97) % 560))
		draw_circle(Vector2(px, py), 2.0 + float(mote % 3), Color(0.88, 0.57, 0.60, 0.38))
