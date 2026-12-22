extends CharacterBody2D

signal health_changed(current_health: int, maximum_health: int)
signal interact_requested
signal player_defeated

## Prototype gameplay controller. Final sprite animation will replace the
## procedural visual child without changing this controller's combat API.

const GRAVITY: float = 1100.0
const MAX_FALL_SPEED: float = 1250.0
const MOVE_SPEED: float = 340.0
const GROUND_ACCELERATION: float = 2400.0
const AIR_ACCELERATION: float = 1250.0
const GROUND_FRICTION: float = 2900.0
const JUMP_VELOCITY: float = -650.0
const COYOTE_TIME: float = 0.12
const JUMP_BUFFER_TIME: float = 0.14
const DASH_SPEED: float = 760.0
const DASH_DURATION: float = 0.16
const DASH_COOLDOWN: float = 0.58
const PARRY_WINDOW: float = 0.19
const PARRY_COOLDOWN: float = 0.48

@export_range(1, 12, 1) var maximum_health: int = 5
@export var maximum_heal_charges: int = 3
@export_range(1, 3, 1) var heal_amount: int = 1

var health: int = 5
var heal_charges: int = 3
var facing: float = 1.0
var attack_stage: int = 0
var attack_pose: bool = false
var parry_active: bool = false
var healing: bool = false
var invulnerable: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_direction: float = 1.0
var _parry_timer: float = 0.0
var _parry_cooldown_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_hit_delay: float = 0.0
var _attack_recovery_timer: float = 0.0
var _combo_window_timer: float = 0.0
var _attack_damage: int = 0
var _attack_hit_applied: bool = false
var _attack_hit_targets: Array[Node] = []
var _heal_timer: float = 0.0
var _hurt_timer: float = 0.0
var _death_timer: float = 0.0
var _respawn_point: Vector2 = Vector2.ZERO

@onready var visual: Node2D = $Visual


func _ready() -> void:
	add_to_group("player")
	health = maximum_health
	heal_charges = maximum_heal_charges
	_respawn_point = global_position
	health_changed.emit(health, maximum_health)


func _physics_process(delta: float) -> void:
	_tick_timers(delta)

	if _death_timer > 0.0:
		_death_timer -= delta
		if _death_timer <= 0.0:
			_respawn()
		_update_visual()
		return

	if Input.is_action_just_pressed("interact"):
		interact_requested.emit()

	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME

	if Input.is_action_just_pressed("attack"):
		_start_attack()

	if Input.is_action_just_pressed("parry"):
		_start_parry()

	if Input.is_action_just_pressed("heal"):
		_start_heal()

	var move_input: float = Input.get_axis("move_left", "move_right")
	if absf(move_input) > 0.12 and _dash_timer <= 0.0:
		facing = signf(move_input)

	if is_on_floor():
		_coyote_timer = COYOTE_TIME
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if _dash_timer > 0.0:
		_dash_timer = maxf(0.0, _dash_timer - delta)
		velocity.x = _dash_direction * DASH_SPEED
		velocity.y = 0.0
		move_and_slide()
		_update_visual()
		return

	if Input.is_action_just_pressed("dodge") and is_on_floor() and _dash_cooldown_timer <= 0.0 and not healing:
		_start_dash(move_input)
		velocity.x = _dash_direction * DASH_SPEED
		velocity.y = 0.0
		move_and_slide()
		_update_visual()
		return

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not healing:
		velocity.y = JUMP_VELOCITY
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
	elif not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)

	if not Input.is_action_pressed("jump") and velocity.y < -180.0:
		velocity.y *= 0.58

	if healing:
		velocity.x = move_toward(velocity.x, 0.0, GROUND_FRICTION * delta)
	else:
		var acceleration: float = GROUND_ACCELERATION if is_on_floor() else AIR_ACCELERATION
		if absf(move_input) > 0.12:
			velocity.x = move_toward(velocity.x, move_input * MOVE_SPEED, acceleration * delta)
		else:
			var friction: float = GROUND_FRICTION if is_on_floor() else AIR_ACCELERATION * 0.38
			velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	move_and_slide()
	_update_visual()


func _tick_timers(delta: float) -> void:
	_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - delta)
	_dash_cooldown_timer = maxf(0.0, _dash_cooldown_timer - delta)
	_parry_cooldown_timer = maxf(0.0, _parry_cooldown_timer - delta)
	_parry_timer = maxf(0.0, _parry_timer - delta)
	_parry_timer = maxf(0.0, _parry_timer)
	parry_active = _parry_timer > 0.0
	_attack_recovery_timer = maxf(0.0, _attack_recovery_timer - delta)
	_combo_window_timer = maxf(0.0, _combo_window_timer - delta)
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_hurt_timer = maxf(0.0, _hurt_timer - delta)
	invulnerable = _hurt_timer > 0.0 or _dash_timer > 0.0 or _parry_timer > 0.0

	if _attack_hit_delay > 0.0:
		_attack_hit_delay -= delta
		if _attack_hit_delay <= 0.0 and not _attack_hit_applied:
			_apply_attack_hit()

	if _heal_timer > 0.0:
		_heal_timer -= delta
		if _heal_timer <= 0.0:
			_finish_heal()

	attack_pose = _attack_timer > 0.0


func _start_attack() -> void:
	if healing or _death_timer > 0.0 or _attack_recovery_timer > 0.0:
		return

	if _combo_window_timer > 0.0 and attack_stage < 3:
		attack_stage += 1
	else:
		attack_stage = 1

	var stage_index: int = clampi(attack_stage - 1, 0, 2)
	var active_times: Array[float] = [0.22, 0.24, 0.34]
	var hit_delays: Array[float] = [0.085, 0.10, 0.15]
	var recovery_times: Array[float] = [0.27, 0.30, 0.48]
	var damages: Array[int] = [18, 23, 34]

	_attack_timer = active_times[stage_index]
	_attack_hit_delay = hit_delays[stage_index]
	_attack_recovery_timer = recovery_times[stage_index]
	_combo_window_timer = 0.68
	_attack_damage = damages[stage_index]
	_attack_hit_applied = false
	_attack_hit_targets.clear()
	attack_pose = true


func _apply_attack_hit() -> void:
	_attack_hit_applied = true
	var attack_range: float = [118.0, 132.0, 178.0][clampi(attack_stage - 1, 0, 2)]
	for target in get_tree().get_nodes_in_group("bosses"):
		if not is_instance_valid(target) or target in _attack_hit_targets:
			continue
		if not target.has_method("take_damage"):
			continue
		var difference: Vector2 = target.global_position - global_position
		if difference.x * facing < -18.0:
			continue
		if absf(difference.x) > attack_range or absf(difference.y) > 118.0:
			continue
		_attack_hit_targets.append(target)
		target.take_damage(_attack_damage, self)


func _start_dash(move_input: float) -> void:
	_dash_direction = signf(move_input) if absf(move_input) > 0.12 else facing
	_dash_timer = DASH_DURATION
	_dash_cooldown_timer = DASH_COOLDOWN
	_attack_timer = 0.0
	_attack_hit_delay = 0.0
	_attack_hit_applied = true
	attack_pose = false


func _start_parry() -> void:
	if _parry_cooldown_timer > 0.0 or healing or _death_timer > 0.0:
		return
	_parry_timer = PARRY_WINDOW
	_parry_cooldown_timer = PARRY_COOLDOWN
	parry_active = true


func _start_heal() -> void:
	if heal_charges <= 0 or health >= maximum_health or healing or _death_timer > 0.0:
		return
	healing = true
	_heal_timer = 0.72
	_attack_timer = 0.0
	_attack_hit_delay = 0.0
	_attack_hit_applied = true
	velocity.x = 0.0


func _finish_heal() -> void:
	if not healing:
		return
	healing = false
	var previous_health: int = health
	health = mini(maximum_health, health + heal_amount)
	if health > previous_health:
		heal_charges = maxi(0, heal_charges - 1)
	health_changed.emit(health, maximum_health)


func receive_boss_attack(amount: int, source: Node, attack_label: String, knockback: Vector2) -> bool:
	if _death_timer > 0.0 or _hurt_timer > 0.0 or _dash_timer > 0.0:
		return true

	if _parry_timer > 0.0:
		_parry_timer = 0.0
		parry_active = false
		if is_instance_valid(source) and source.has_method("on_player_parried"):
			source.on_player_parried(self)
		return true

	take_damage(amount, knockback)
	return false


func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if _hurt_timer > 0.0 or _dash_timer > 0.0 or _death_timer > 0.0:
		return
	health = maxi(0, health - amount)
	_hurt_timer = 0.68
	velocity += knockback
	health_changed.emit(health, maximum_health)
	if health <= 0:
		_death_timer = 0.95
		velocity = Vector2.ZERO
		player_defeated.emit()


func apply_pull(source_position: Vector2, strength: float) -> void:
	if _death_timer > 0.0 or _dash_timer > 0.0:
		return
	var pull_direction: float = signf(source_position.x - global_position.x)
	velocity.x += pull_direction * strength


func set_respawn_point(point: Vector2) -> void:
	_respawn_point = point


func rest_at_shrine(point: Vector2) -> void:
	_respawn_point = point
	health = maximum_health
	heal_charges = maximum_heal_charges
	health_changed.emit(health, maximum_health)


func reset_for_test(point: Vector2) -> void:
	_respawn_point = point
	global_position = point
	velocity = Vector2.ZERO
	health = maximum_health
	heal_charges = maximum_heal_charges
	_death_timer = 0.0
	_hurt_timer = 0.9
	_dash_timer = 0.0
	_dash_cooldown_timer = 0.0
	_parry_timer = 0.0
	_parry_cooldown_timer = 0.0
	_attack_timer = 0.0
	_attack_hit_delay = 0.0
	_attack_recovery_timer = 0.0
	_combo_window_timer = 0.0
	_heal_timer = 0.0
	healing = false
	attack_pose = false
	parry_active = false
	health_changed.emit(health, maximum_health)


func _respawn() -> void:
	_death_timer = 0.0
	global_position = _respawn_point
	velocity = Vector2.ZERO
	health = maximum_health
	heal_charges = maximum_heal_charges
	_hurt_timer = 1.1
	health_changed.emit(health, maximum_health)


func _update_visual() -> void:
	if is_instance_valid(visual):
		visual.scale.x = facing
		visual.queue_redraw()
