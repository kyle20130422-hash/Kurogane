extends Node2D

## Temporary procedural blockout for the first three Sakuracho rooms.
## Geometry is independent from drawing; replace visuals later without changing room IDs.

signal exit_requested(target_room_id: String, exit_direction: String)

const ROOM_WIDTH: float = 1920.0
const FLOOR_CENTER_Y: float = 950.0

var room_id: String = ""


func configure(value: String) -> void:
	room_id = value
	_build_floor_and_platforms()
	_build_boundaries()
	_build_exits()
	queue_redraw()


func _build_floor_and_platforms() -> void:
	_add_static_rect("Ground", Vector2(960.0, FLOOR_CENTER_Y), Vector2(ROOM_WIDTH, 100.0))
	match room_id:
		"SK-01":
			_add_static_rect("BridgeStoneA", Vector2(610.0, 830.0), Vector2(230.0, 24.0))
			_add_static_rect("BridgeStoneB", Vector2(1120.0, 790.0), Vector2(250.0, 24.0))
		"SK-02":
			_add_static_rect("RockStepA", Vector2(510.0, 805.0), Vector2(250.0, 24.0))
			_add_static_rect("RockStepB", Vector2(900.0, 745.0), Vector2(235.0, 24.0))
			_add_static_rect("RockStepC", Vector2(1290.0, 810.0), Vector2(260.0, 24.0))
		"SK-03":
			_add_static_rect("GateStepA", Vector2(760.0, 860.0), Vector2(230.0, 22.0))
			_add_static_rect("GateStepB", Vector2(1330.0, 830.0), Vector2(280.0, 22.0))


func _build_boundaries() -> void:
	_add_static_rect("LeftWall", Vector2(-52.0, 480.0), Vector2(100.0, 1100.0))
	_add_static_rect("RightWall", Vector2(1972.0, 480.0), Vector2(100.0, 1100.0))


func _add_static_rect(node_name: String, center: Vector2, dimensions: Vector2) -> void:
	var body := StaticBody2D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	body.position = center
	add_child(body)


func _build_exits() -> void:
	match room_id:
		"SK-01":
			_add_exit("EastToSK02", Vector2(1870.0, 840.0), "SK-02", "right")
		"SK-02":
			_add_exit("WestToSK01", Vector2(50.0, 840.0), "SK-01", "left")
			_add_exit("EastToSK03", Vector2(1870.0, 840.0), "SK-03", "right")
		"SK-03":
			_add_exit("WestToSK02", Vector2(50.0, 840.0), "SK-02", "left")


func _add_exit(node_name: String, center: Vector2, target_room: String, direction: String) -> void:
	var exit_area := Area2D.new()
	exit_area.name = node_name
	exit_area.collision_layer = 0
	exit_area.collision_mask = 1
	exit_area.monitoring = true
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(90.0, 250.0)
	collision.shape = shape
	exit_area.add_child(collision)
	exit_area.position = center
	exit_area.body_entered.connect(_on_exit_body_entered.bind(target_room, direction))
	add_child(exit_area)


func _on_exit_body_entered(body: Node2D, target_room: String, direction: String) -> void:
	if body.is_in_group("player"):
		exit_requested.emit(target_room, direction)


func _draw() -> void:
	var sky_top := Color(0.055, 0.075, 0.12)
	var sky_bottom := Color(0.19, 0.17, 0.19)
	match room_id:
		"SK-01":
			sky_top = Color(0.045, 0.065, 0.11)
			sky_bottom = Color(0.22, 0.16, 0.16)
		"SK-02":
			sky_top = Color(0.09, 0.12, 0.17)
			sky_bottom = Color(0.34, 0.25, 0.24)
		"SK-03":
			sky_top = Color(0.10, 0.12, 0.16)
			sky_bottom = Color(0.29, 0.22, 0.20)
	for band in range(8):
		var y := float(band) * 140.0
		var blend := float(band + 1) / 8.0
		draw_rect(Rect2(0.0, y, ROOM_WIDTH, 140.0), sky_top.lerp(sky_bottom, blend))

	_draw_mountains()
	match room_id:
		"SK-01":
			_draw_broken_bridge()
		"SK-02":
			_draw_cherry_slope()
		"SK-03":
			_draw_south_gate()
	draw_rect(Rect2(0.0, 900.0, ROOM_WIDTH, 180.0), Color(0.13, 0.12, 0.12))
	draw_line(Vector2(0.0, 900.0), Vector2(ROOM_WIDTH, 900.0), Color(0.45, 0.39, 0.32), 5.0)
	_draw_platforms()


func _draw_mountains() -> void:
	var far := PackedVector2Array([
		Vector2(0, 660), Vector2(220, 390), Vector2(440, 620), Vector2(690, 350),
		Vector2(980, 630), Vector2(1220, 400), Vector2(1510, 635), Vector2(1750, 420),
		Vector2(1920, 610), Vector2(1920, 900), Vector2(0, 900)
	])
	draw_colored_polygon(far, Color(0.12, 0.14, 0.17, 0.92))
	var near := PackedVector2Array([
		Vector2(0, 770), Vector2(250, 590), Vector2(520, 760), Vector2(820, 570),
		Vector2(1110, 780), Vector2(1420, 585), Vector2(1680, 760), Vector2(1920, 630),
		Vector2(1920, 900), Vector2(0, 900)
	])
	draw_colored_polygon(near, Color(0.18, 0.17, 0.17, 0.96))


func _draw_platforms() -> void:
	var platform_color := Color(0.37, 0.33, 0.29)
	match room_id:
		"SK-01":
			draw_rect(Rect2(495.0, 818.0, 230.0, 24.0), platform_color)
			draw_rect(Rect2(995.0, 778.0, 250.0, 24.0), platform_color)
		"SK-02":
			draw_rect(Rect2(385.0, 793.0, 250.0, 24.0), platform_color)
			draw_rect(Rect2(782.5, 733.0, 235.0, 24.0), platform_color)
			draw_rect(Rect2(1160.0, 798.0, 260.0, 24.0), platform_color)
		"SK-03":
			draw_rect(Rect2(645.0, 849.0, 230.0, 22.0), platform_color)
			draw_rect(Rect2(1190.0, 819.0, 280.0, 22.0), platform_color)


func _draw_broken_bridge() -> void:
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 770), Vector2(300, 725), Vector2(660, 800), Vector2(960, 760),
		Vector2(1220, 805), Vector2(1540, 745), Vector2(1920, 790), Vector2(1920, 900),
		Vector2(0, 900)
	]), Color(0.20, 0.17, 0.16))
	for x in [150.0, 410.0, 730.0, 1060.0, 1420.0, 1710.0]:
		draw_line(Vector2(x, 840), Vector2(x + 18.0, 900), Color(0.39, 0.29, 0.23), 9.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(880, 900), Vector2(990, 900), Vector2(960, 1040), Vector2(900, 1040)
	]), Color(0.025, 0.035, 0.055))


func _draw_cherry_slope() -> void:
	for x in [280.0, 1510.0, 1740.0]:
		draw_line(Vector2(x, 900), Vector2(x - 18.0, 510), Color(0.20, 0.15, 0.14), 20.0)
		draw_circle(Vector2(x - 72.0, 500), 88.0, Color(0.35, 0.22, 0.26, 0.82))
		draw_circle(Vector2(x + 5.0, 470), 105.0, Color(0.43, 0.27, 0.31, 0.86))
		draw_circle(Vector2(x + 75.0, 520), 78.0, Color(0.34, 0.22, 0.27, 0.82))
	for index in range(30):
		var x := float((index * 173) % 1880) + 20.0
		var y := float((index * 97) % 760) + 110.0
		draw_circle(Vector2(x, y), 3.0 + float(index % 3), Color(0.82, 0.56, 0.60, 0.7))


func _draw_south_gate() -> void:
	draw_rect(Rect2(200.0, 545.0, 340.0, 355.0), Color(0.17, 0.12, 0.11))
	draw_rect(Rect2(270.0, 600.0, 200.0, 300.0), Color(0.045, 0.055, 0.065))
	draw_rect(Rect2(210.0, 530.0, 320.0, 24.0), Color(0.35, 0.20, 0.16))
	draw_colored_polygon(PackedVector2Array([
		Vector2(145, 555), Vector2(370, 435), Vector2(595, 555),
		Vector2(548, 570), Vector2(370, 475), Vector2(195, 570)
	]), Color(0.30, 0.16, 0.14))
	for x in [730.0, 1010.0, 1570.0]:
		draw_line(Vector2(x, 900), Vector2(x - 18.0, 610), Color(0.20, 0.15, 0.13), 12.0)
		draw_rect(Rect2(x - 48.0, 620.0, 96.0, 14.0), Color(0.35, 0.23, 0.19))
	draw_circle(Vector2(1120, 420), 6.0, Color(1.0, 0.68, 0.32, 0.9))
	draw_circle(Vector2(1140, 432), 4.0, Color(1.0, 0.68, 0.32, 0.8))
