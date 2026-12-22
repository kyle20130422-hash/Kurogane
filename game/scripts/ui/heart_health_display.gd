extends Control

## Hollow-Knight-inspired discrete heart display.
## Hearts are drawn in code, so this UI needs no image files or sprite sheets.

@export_range(1, 12, 1) var max_hearts: int = 5
var current_health: int = 5

const HEART_SPACING: float = 39.0
const HEART_WIDTH: float = 34.0
const HEART_HEIGHT: float = 34.0


func _ready() -> void:
	custom_minimum_size = Vector2(max_hearts * HEART_SPACING + 2.0, HEART_HEIGHT + 4.0)
	queue_redraw()


func set_health(value: int, maximum: int) -> void:
	max_hearts = maxi(1, maximum)
	current_health = clampi(value, 0, max_hearts)
	custom_minimum_size = Vector2(max_hearts * HEART_SPACING + 2.0, HEART_HEIGHT + 4.0)
	queue_redraw()


func _draw() -> void:
	for index in range(max_hearts):
		var center := Vector2(HEART_WIDTH * 0.5 + 2.0 + float(index) * HEART_SPACING, HEART_HEIGHT * 0.5 + 2.0)
		_draw_heart(center, index < current_health)


func _draw_heart(center: Vector2, filled: bool) -> void:
	var points := PackedVector2Array([
		center + Vector2(0.0, 15.0),
		center + Vector2(-10.0, 6.0),
		center + Vector2(-15.0, 0.0),
		center + Vector2(-16.0, -6.0),
		center + Vector2(-14.0, -11.0),
		center + Vector2(-10.0, -14.0),
		center + Vector2(-5.0, -14.0),
		center + Vector2(0.0, -9.0),
		center + Vector2(5.0, -14.0),
		center + Vector2(10.0, -14.0),
		center + Vector2(14.0, -10.0),
		center + Vector2(16.0, -5.0),
		center + Vector2(14.0, 1.0),
		center + Vector2(9.0, 7.0)
	])
	var closed_outline := points.duplicate()
	closed_outline.append(points[0])

	var fill_color := Color(0.77, 0.16, 0.20, 1.0) if filled else Color(0.105, 0.11, 0.14, 1.0)
	var border_color := Color(0.12, 0.035, 0.045, 1.0) if filled else Color(0.34, 0.32, 0.31, 1.0)
	draw_colored_polygon(points, fill_color)
	draw_polyline(closed_outline, border_color, 2.0, true)

	if filled:
		draw_line(center + Vector2(-8.0, -8.0), center + Vector2(-5.0, -11.0), Color(1.0, 0.66, 0.62, 0.8), 2.0)
		draw_line(center + Vector2(-3.0, -11.0), center + Vector2(-1.0, -11.0), Color(1.0, 0.66, 0.62, 0.65), 2.0)
