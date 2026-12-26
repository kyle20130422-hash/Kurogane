extends Area2D

signal collected(ability_id: String, ability_name: String)

var ability_id: String = ""
var ability_name: String = ""
var _pulse: float = 0.0


func configure(id: String, display_name: String) -> void:
	ability_id = id
	ability_name = display_name
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	monitorable = false
	var collision := CollisionShape2D.new()
	collision.name = "PickupShape"
	var circle := CircleShape2D.new()
	circle.radius = 62.0
	collision.shape = circle
	add_child(collision)


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _process(delta: float) -> void:
	_pulse += delta
	queue_redraw()


func _draw() -> void:
	var pulse := 1.0 + sin(_pulse * 3.8) * 4.0
	draw_circle(Vector2.ZERO, 28.0 + pulse, Color(0.55, 0.82, 0.88, 0.10))
	draw_arc(Vector2.ZERO, 41.0 + pulse, 0.0, TAU, 40, Color(0.72, 0.88, 0.82, 0.72), 2.5)
	draw_arc(Vector2.ZERO, 52.0 + pulse, _pulse, _pulse + PI * 1.35, 32, Color(0.86, 0.70, 0.43, 0.55), 2.0)
	var shard := PackedVector2Array([
		Vector2(0.0, -25.0 - pulse),
		Vector2(16.0, -2.0),
		Vector2(0.0, 25.0 + pulse),
		Vector2(-16.0, -2.0)
	])
	draw_colored_polygon(shard, Color(0.76, 0.91, 0.87, 0.94))
	draw_polyline(PackedVector2Array([
		Vector2(0.0, -21.0 - pulse),
		Vector2(10.0, -2.0),
		Vector2(0.0, 21.0 + pulse),
		Vector2(-10.0, -2.0),
		Vector2(0.0, -21.0 - pulse)
	]), Color(0.93, 0.95, 0.85, 0.95), 2.0)
	if ThemeDB.fallback_font != null:
		draw_string(
			ThemeDB.fallback_font,
			Vector2(-64.0, -68.0),
			ability_name,
			HORIZONTAL_ALIGNMENT_CENTER,
			128.0,
			18,
			Color(0.95, 0.87, 0.68, 1.0)
		)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	var skill_component := body.get_node_or_null("SkillSystem")
	if skill_component == null:
		return
	if bool(skill_component.call("unlock_traversal_ability", ability_id)):
		collected.emit(ability_id, ability_name)
	queue_free()
