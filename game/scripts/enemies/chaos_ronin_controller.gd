extends CharacterBody2D

signal health_changed(current_health: int, maximum_health: int)
signal defeated

const GRAVITY: float = 1100.0
const PATROL_SPEED: float = 72.0
const APPROACH_SPEED: float = 158.0
const DETECT_RANGE: float = 440.0
const ATTACK_RANGE: float = 118.0
const COMBAT_HITBOX_SCRIPT = preload("res://scripts/combat/combat_hitbox.gd")
const COMBAT_HURTBOX_SCRIPT = preload("res://scripts/combat/combat_hurtbox.gd")

enum State { PATROL, APPROACH, TELEGRAPH, ATTACK, RECOVERY, STAGGERED, DEFEATED }

@export_range(1, 200, 1) var maximum_health: int = 54

var health: int = 54
var state: State = State.PATROL
var facing: float = -1.0
var telegraph_ratio: float = 0.0
var _state_timer: float = 0.0
var _patrol_origin_x: float = 0.0
var _patrol_direction: float = -1.0
var _player: Node2D
var _attack_started: bool = false
var _attack_hitbox: Area2D
var _hurtbox: Area2D
var _visual: Node2D


func _ready() -> void:
	add_to_group("enemies")
	health = maximum_health
	_patrol_origin_x = global_position.x
	_visual = get_node_or_null("Visual") as Node2D
	_setup_combat_areas()
	health_changed.emit(health, maximum_health)


func _physics_process(delta: float) -> void:
	if state == State.DEFEATED:
		return
	_find_player()
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, 1200.0)

	match state:
		State.PATROL:
			_patrol(delta)
		State.APPROACH:
			_approach(delta)
		State.TELEGRAPH:
			_face_player()
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			_state_timer -= delta
			telegraph_ratio = clampf(_state_timer / 0.62, 0.0, 1.0)
			if _state_timer <= 0.0:
				state = State.ATTACK
				_state_timer = 0.28
				_attack_started = false
				telegraph_ratio = 0.0
		State.ATTACK:
			_run_attack(delta)
		State.RECOVERY:
			_attack_hitbox.call("deactivate")
			velocity.x = move_toward(velocity.x, 0.0, 1900.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH if _player_in_detection_range() else State.PATROL
		State.STAGGERED:
			velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.APPROACH if _player_in_detection_range() else State.PATROL

	move_and_slide()
	if is_instance_valid(_visual):
		_visual.scale.x = facing
		_visual.queue_redraw()


func _setup_combat_areas() -> void:
	_attack_hitbox = COMBAT_HITBOX_SCRIPT.new() as Area2D
	_attack_hitbox.name = "AttackHitbox"
	add_child(_attack_hitbox)
	_attack_hitbox.call("configure", 1, 32, Vector2(116.0, 78.0), Vector2(58.0, -7.0))

	_hurtbox = COMBAT_HURTBOX_SCRIPT.new() as Area2D
	_hurtbox.name = "Hurtbox"
	add_child(_hurtbox)
	_hurtbox.call("configure", 1, 48.0, 94.0, Vector2(0.0, -4.0))


func _find_player() -> void:
	if is_instance_valid(_player):
		return
	var candidate: Node = get_tree().get_first_node_in_group("player")
	if candidate is Node2D:
		_player = candidate as Node2D


func _player_in_detection_range() -> bool:
	return is_instance_valid(_player) and absf(_player.global_position.x - global_position.x) <= DETECT_RANGE


func _patrol(delta: float) -> void:
	if _player_in_detection_range():
		state = State.APPROACH
		return
	if global_position.x < _patrol_origin_x - 150.0:
		_patrol_direction = 1.0
	elif global_position.x > _patrol_origin_x + 150.0:
		_patrol_direction = -1.0
	facing = _patrol_direction
	velocity.x = move_toward(velocity.x, _patrol_direction * PATROL_SPEED, 800.0 * delta)


func _approach(delta: float) -> void:
	if not is_instance_valid(_player):
		state = State.PATROL
		return
	var difference: Vector2 = _player.global_position - global_position
	if absf(difference.x) > DETECT_RANGE * 1.25:
		state = State.PATROL
		return
	_face_player()
	if absf(difference.x) <= ATTACK_RANGE and absf(difference.y) <= 100.0:
		velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
		state = State.TELEGRAPH
		_state_timer = 0.62
		telegraph_ratio = 1.0
	else:
		velocity.x = move_toward(velocity.x, facing * APPROACH_SPEED, 950.0 * delta)


func _face_player() -> void:
	if not is_instance_valid(_player):
		return
	var delta_x: float = _player.global_position.x - global_position.x
	if absf(delta_x) > 8.0:
		facing = signf(delta_x)


func _run_attack(delta: float) -> void:
	if not _attack_started:
		_attack_started = true
		_state_timer = 0.28
		_attack_hitbox.call("set_geometry", Vector2(124.0, 82.0), Vector2(facing * 62.0, -7.0))
		velocity.x = facing * 115.0
	_state_timer -= delta
	var elapsed: float = 0.28 - _state_timer
	if elapsed >= 0.075 and elapsed <= 0.22 and not bool(_attack_hitbox.get("is_active")):
		_attack_hitbox.call(
			"activate", 1, self, Vector2(facing * 230.0, -150.0),
			"混沌浪人・拔刀斬", "slash", false
		)
	if elapsed > 0.22:
		_attack_hitbox.call("deactivate")
	if _state_timer <= 0.0:
		_attack_hitbox.call("deactivate")
		state = State.RECOVERY
		_state_timer = 0.88
		velocity.x = 0.0


func take_damage(amount: int, source: Node = null) -> void:
	if state == State.DEFEATED or amount <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, maximum_health)
	if health <= 0:
		state = State.DEFEATED
		velocity = Vector2.ZERO
		collision_layer = 0
		collision_mask = 0
		_attack_hitbox.call("deactivate")
		_hurtbox.call("set_enabled", false)
		defeated.emit()
	else:
		state = State.STAGGERED
		_state_timer = 0.34
		if is_instance_valid(source) and source is Node2D:
			velocity.x = signf(global_position.x - (source as Node2D).global_position.x) * 230.0
		else:
			velocity.x = -facing * 180.0


func get_enemy_display_name() -> String:
	return "混沌浪人"
