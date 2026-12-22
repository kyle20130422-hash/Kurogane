extends Area2D

## Shared, time-limited hitbox. Its owner controls the active frames.

enum Team { PLAYER, ENEMY }

var team: int = Team.PLAYER
var damage: int = 1
var source: Node = null
var attack_label: String = "攻擊"
var attack_kind: String = "melee"
var grants_spirit: bool = false
var knockback: Vector2 = Vector2.ZERO
var is_active: bool = false
var _hit_areas: Array[Area2D] = []
var _shape_node: CollisionShape2D


func _ready() -> void:
	monitoring = false
	monitorable = false
	collision_layer = 0
	area_entered.connect(_on_area_entered)


func configure(team_value: int, mask_value: int, box_size: Vector2, box_offset: Vector2) -> void:
	team = team_value
	collision_layer = 0
	collision_mask = mask_value
	if _shape_node == null:
		_shape_node = CollisionShape2D.new()
		_shape_node.name = "HitShape"
		_shape_node.shape = RectangleShape2D.new()
		add_child(_shape_node)
	set_geometry(box_size, box_offset)


func set_geometry(box_size: Vector2, box_offset: Vector2) -> void:
	if _shape_node == null:
		return
	var rectangle := _shape_node.shape as RectangleShape2D
	if rectangle != null:
		rectangle.size = box_size
	_shape_node.position = box_offset


func activate(
	damage_value: int,
	source_node: Node,
	knockback_value: Vector2,
	label: String,
	kind: String = "melee",
	grant_spirit: bool = false
) -> void:
	_hit_areas.clear()
	damage = maxi(0, damage_value)
	source = source_node
	knockback = knockback_value
	attack_label = label
	attack_kind = kind
	grants_spirit = grant_spirit
	is_active = true
	set_deferred("monitoring", true)


func deactivate() -> void:
	is_active = false
	set_deferred("monitoring", false)


func _on_area_entered(area: Area2D) -> void:
	if not is_active or not is_instance_valid(area) or area in _hit_areas:
		return
	if not area.has_method("receive_hit"):
		return
	_hit_areas.append(area)
	area.call("receive_hit", self)
