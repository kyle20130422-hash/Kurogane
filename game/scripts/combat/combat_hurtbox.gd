extends Area2D

## Shared receiver. Team 0 = player; Team 1 = enemies and Bosses.

var target_team: int = 1
var _enabled: bool = true
var _shape_node: CollisionShape2D


func _ready() -> void:
	monitoring = false
	monitorable = true
	collision_mask = 0


func configure(team_value: int, box_width: float, box_height: float, box_offset: Vector2) -> void:
	target_team = team_value
	collision_layer = 32 if target_team == 0 else 64
	if _shape_node == null:
		_shape_node = CollisionShape2D.new()
		_shape_node.name = "HurtShape"
		_shape_node.shape = CapsuleShape2D.new()
		add_child(_shape_node)
	var capsule := _shape_node.shape as CapsuleShape2D
	capsule.radius = maxf(8.0, box_width * 0.5)
	capsule.height = maxf(box_height, capsule.radius * 2.0)
	_shape_node.position = box_offset


func set_enabled(value: bool) -> void:
	_enabled = value
	set_deferred("monitorable", value)


func receive_hit(hitbox: Area2D) -> void:
	if not _enabled or not is_instance_valid(hitbox):
		return
	var attacker_team: int = int(hitbox.get("team"))
	if attacker_team == target_team:
		return
	var target := get_parent()
	if not is_instance_valid(target):
		return

	if attacker_team == 0:
		if target.has_method("take_damage"):
			target.call("take_damage", int(hitbox.get("damage")), hitbox.get("source"))
		var attacker: Node = hitbox.get("source")
		if bool(hitbox.get("grants_spirit")) and is_instance_valid(attacker) and attacker.has_method("gain_spirit"):
			attacker.call("gain_spirit", 1)
		if String(hitbox.get("attack_kind")) == "pogo" and is_instance_valid(attacker) and attacker.has_method("on_player_pogo_hit"):
			attacker.call("on_player_pogo_hit")
	else:
		if target.has_method("receive_combat_hit"):
			target.call("receive_combat_hit", hitbox)
