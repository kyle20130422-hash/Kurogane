extends CharacterBody2D

signal health_changed(current_health: int, maximum_health: int)
signal interact_requested
signal player_defeated
signal skill_performed(display_name: String)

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
const COMBAT_HITBOX_SCRIPT = preload("res://scripts/combat/combat_hitbox.gd")
const COMBAT_HURTBOX_SCRIPT = preload("res://scripts/combat/combat_hurtbox.gd")

@export_range(1, 12, 1) var maximum_health: int = 5
@export_range(1, 3, 1) var heal_amount: int = 1

var health: int = 5
var facing: float = 1.0
var attack_stage: int = 0
var attack_direction: StringName = &"horizontal"
var attack_pose: bool = false
var parry_active: bool = false
var healing: bool = false
var invulnerable: bool = false

var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _dash_timer: float = 0.0
var _dash_cooldown_timer: float = 0.0
var _dash_direction: float = 1.0
var _dash_is_airborne: bool = false
var _air_dash_available: bool = true
var _air_jump_used: bool = false
var _parry_timer: float = 0.0
var _parry_cooldown_timer: float = 0.0
var _attack_timer: float = 0.0
var _attack_hit_delay: float = 0.0
var _attack_active_timer: float = 0.0
var _attack_active_duration: float = 0.0
var _attack_recovery_timer: float = 0.0
var _combo_window_timer: float = 0.0
var _attack_damage: int = 0
var _attack_hit_applied: bool = false
var _skill_active_timer: float = 0.0
var _skill_pose_timer: float = 0.0
var _air_jump_animation_timer: float = 0.0
var _skill_animation_id: StringName = &""
var _respawn_timer: float = 0.0
var _interact_timer: float = 0.0
var _animation_event_id: int = 0
var _heal_timer: float = 0.0
var _hurt_timer: float = 0.0
var _death_timer: float = 0.0
var _respawn_point: Vector2 = Vector2.ZERO
var _sword_hitbox: Area2D
var _skill_hitbox: Area2D
var _hurtbox: Area2D

@onready var visual: Node2D = $Visual
@onready var skill_system: Node = $SkillSystem


func _ready() -> void:
	add_to_group("player")
	health = maximum_health
	_respawn_point = global_position
	_setup_combat_areas()
	health_changed.emit(health, maximum_health)


func _setup_combat_areas() -> void:
	_sword_hitbox = COMBAT_HITBOX_SCRIPT.new() as Area2D
	_sword_hitbox.name = "SwordHitbox"
	add_child(_sword_hitbox)
	_sword_hitbox.call("configure", 0, 64, Vector2(130.0, 82.0), Vector2(65.0, -8.0))

	_skill_hitbox = COMBAT_HITBOX_SCRIPT.new() as Area2D
	_skill_hitbox.name = "SkillHitbox"
	add_child(_skill_hitbox)
	_skill_hitbox.call("configure", 0, 64, Vector2(420.0, 82.0), Vector2(218.0, -8.0))

	_hurtbox = COMBAT_HURTBOX_SCRIPT.new() as Area2D
	_hurtbox.name = "PlayerHurtbox"
	add_child(_hurtbox)
	_hurtbox.call("configure", 0, 40.0, 92.0, Vector2.ZERO)


func _physics_process(delta: float) -> void:
	_tick_timers(delta)
	if _death_timer > 0.0:
		_death_timer -= delta
		if _death_timer <= 0.0:
			_respawn()
		_update_visual()
		return

	if Input.is_action_just_pressed("interact"):
		_interact_timer = 0.42
		_animation_event_id += 1
		interact_requested.emit()
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = JUMP_BUFFER_TIME
	if Input.is_action_just_pressed("attack"):
		_start_attack()
	if Input.is_action_just_pressed("parry"):
		_start_parry()
	if Input.is_action_just_pressed("heal"):
		_start_heal()
	if Input.is_action_just_pressed("skill_primary"):
		_start_skill(0)
	if Input.is_action_just_pressed("skill_secondary"):
		_start_skill(1)

	var move_input: float = Input.get_axis("move_left", "move_right")
	if absf(move_input) > 0.12 and _dash_timer <= 0.0:
		facing = signf(move_input)
	if is_on_floor():
		_coyote_timer = COYOTE_TIME
		_air_jump_used = false
		_air_dash_available = true
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - delta)

	if _dash_timer > 0.0:
		_dash_timer = maxf(0.0, _dash_timer - delta)
		velocity.x = _dash_direction * DASH_SPEED
		velocity.y = 0.0
		move_and_slide()
		if _dash_timer <= 0.0:
			_dash_is_airborne = false
		_update_visual()
		return

	if Input.is_action_just_pressed("dodge") and is_on_floor() and _dash_cooldown_timer <= 0.0 and not healing:
		_start_dash(move_input, false)
		velocity.x = _dash_direction * DASH_SPEED
		velocity.y = 0.0
		move_and_slide()
		_update_visual()
		return
	elif (
		Input.is_action_just_pressed("dodge")
		and not is_on_floor()
		and _dash_cooldown_timer <= 0.0
		and _air_dash_available
		and not healing
		and bool(skill_system.call("has_traversal_ability", "air_dash"))
	):
		_start_dash(move_input, true)
		velocity.x = _dash_direction * DASH_SPEED
		velocity.y = 0.0
		move_and_slide()
		_update_visual()
		return

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0 and not healing:
		velocity.y = JUMP_VELOCITY
		_coyote_timer = 0.0
		_jump_buffer_timer = 0.0
	elif (
		_jump_buffer_timer > 0.0
		and not is_on_floor()
		and not healing
		and not _air_jump_used
		and bool(skill_system.call("has_traversal_ability", "double_jump"))
	):
		velocity.y = JUMP_VELOCITY * 0.92
		_air_jump_used = true
		_air_jump_animation_timer = 0.34
		_jump_buffer_timer = 0.0
		_animation_event_id += 1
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
	parry_active = _parry_timer > 0.0
	_attack_recovery_timer = maxf(0.0, _attack_recovery_timer - delta)
	_combo_window_timer = maxf(0.0, _combo_window_timer - delta)
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_hurt_timer = maxf(0.0, _hurt_timer - delta)
	_skill_pose_timer = maxf(0.0, _skill_pose_timer - delta)
	_air_jump_animation_timer = maxf(0.0, _air_jump_animation_timer - delta)
	_respawn_timer = maxf(0.0, _respawn_timer - delta)
	_interact_timer = maxf(0.0, _interact_timer - delta)
	if _skill_pose_timer <= 0.0:
		_skill_animation_id = &""
	skill_system.call("tick_cooldowns", delta)
	invulnerable = _hurt_timer > 0.0 or _dash_timer > 0.0 or _parry_timer > 0.0

	if _attack_hit_delay > 0.0:
		_attack_hit_delay -= delta
		if _attack_hit_delay <= 0.0 and not _attack_hit_applied:
			_activate_sword_hitbox()
	if _attack_active_timer > 0.0:
		_attack_active_timer -= delta
		if _attack_active_timer <= 0.0:
			_sword_hitbox.call("deactivate")
	if _skill_active_timer > 0.0:
		_skill_active_timer -= delta
		if _skill_active_timer <= 0.0:
			_skill_hitbox.call("deactivate")
	if _heal_timer > 0.0:
		_heal_timer -= delta
		if _heal_timer <= 0.0:
			_finish_heal()
	attack_pose = _attack_timer > 0.0 or _skill_pose_timer > 0.0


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
	var active_windows: Array[float] = [0.12, 0.14, 0.17]
	var recovery_times: Array[float] = [0.27, 0.30, 0.48]
	var damages: Array[int] = [18, 23, 34]
	_attack_timer = active_times[stage_index]
	_attack_hit_delay = hit_delays[stage_index]
	_attack_active_timer = 0.0
	_attack_active_duration = active_windows[stage_index]
	_attack_recovery_timer = recovery_times[stage_index]
	_combo_window_timer = 0.68
	_attack_damage = damages[stage_index]
	_attack_hit_applied = false
	var vertical_input: float = Input.get_axis("move_up", "move_down")
	if vertical_input < -0.42:
		attack_direction = &"up"
	elif vertical_input > 0.42 and not is_on_floor():
		attack_direction = &"down"
	else:
		attack_direction = &"horizontal"
	attack_pose = true
	_animation_event_id += 1


func _activate_sword_hitbox() -> void:
	var box_size := Vector2(130.0, 82.0)
	var box_offset := Vector2(facing * 65.0, -8.0)
	var knockback := Vector2(facing * 220.0, -135.0)
	var attack_kind := "melee"
	match attack_direction:
		&"up":
			box_size = Vector2(96.0, 168.0)
			box_offset = Vector2(facing * 8.0, -88.0)
			knockback = Vector2(facing * 65.0, -320.0)
		&"down":
			box_size = Vector2(112.0, 166.0)
			box_offset = Vector2(8.0, 112.0)
			knockback = Vector2(facing * 55.0, 360.0)
			attack_kind = "pogo"
		_:
			var sizes: Array[Vector2] = [Vector2(130.0, 82.0), Vector2(150.0, 90.0), Vector2(184.0, 104.0)]
			var offsets: Array[float] = [65.0, 75.0, 92.0]
			var index: int = clampi(attack_stage - 1, 0, 2)
			box_size = sizes[index]
			box_offset = Vector2(facing * offsets[index], -8.0)
	_sword_hitbox.call("set_geometry", box_size, box_offset)
	_sword_hitbox.call(
		"activate", _attack_damage, self, knockback,
		"武士刀連擊・第%d段" % attack_stage, attack_kind, true
	)
	_attack_active_timer = _attack_active_duration
	_attack_hit_applied = true


func on_player_pogo_hit() -> void:
	## A downward strike bounces the protagonist upward and restores aerial dash.
	velocity.y = -520.0
	_jump_buffer_timer = 0.0
	_coyote_timer = 0.0
	_air_dash_available = true


func _start_skill(slot: int) -> void:
	if healing or _death_timer > 0.0 or _attack_recovery_timer > 0.0 or _dash_timer > 0.0:
		return
	var skill: Dictionary = skill_system.call("use_slot", slot)
	if skill.is_empty():
		return
	_skill_hitbox.call("deactivate")
	var size := Vector2(float(skill.get("width", 220.0)), float(skill.get("height", 90.0)))
	var offset := Vector2(facing * float(skill.get("offset_x", 120.0)), float(skill.get("offset_y", -8.0)))
	_skill_hitbox.call("set_geometry", size, offset)
	var display_name: String = String(skill.get("display_name", "秘技"))
	var duration: float = float(skill.get("active_duration", 0.16))
	var knockback_strength: float = float(skill.get("knockback", 240.0))
	_skill_hitbox.call(
		"activate", int(skill.get("damage", 30)), self,
		Vector2(facing * knockback_strength, -150.0), display_name,
		String(skill.get("id", "skill")), false
	)
	_skill_active_timer = duration
	_skill_pose_timer = duration + 0.12
	_skill_animation_id = StringName(String(skill.get("id", "")))
	_animation_event_id += 1
	_attack_timer = maxf(_attack_timer, _skill_pose_timer)
	attack_pose = true
	skill_performed.emit(display_name)


func _start_dash(move_input: float, airborne: bool = false) -> void:
	_dash_direction = signf(move_input) if absf(move_input) > 0.12 else facing
	_dash_is_airborne = airborne
	if airborne:
		_air_dash_available = false
	_dash_timer = DASH_DURATION
	_animation_event_id += 1
	_dash_cooldown_timer = DASH_COOLDOWN
	_attack_timer = 0.0
	_attack_hit_delay = 0.0
	_attack_active_timer = 0.0
	_skill_active_timer = 0.0
	_sword_hitbox.call("deactivate")
	_skill_hitbox.call("deactivate")
	attack_pose = false


func _start_parry() -> void:
	if _parry_cooldown_timer > 0.0 or healing or _death_timer > 0.0:
		return
	_parry_timer = PARRY_WINDOW
	_animation_event_id += 1
	_parry_cooldown_timer = PARRY_COOLDOWN
	parry_active = true


func _start_heal() -> void:
	if int(skill_system.call("get_spirit_charges")) <= 0 or health >= maximum_health or healing or _death_timer > 0.0:
		return
	healing = true
	_animation_event_id += 1
	_heal_timer = 0.72
	_attack_timer = 0.0
	_attack_hit_delay = 0.0
	_attack_active_timer = 0.0
	_skill_active_timer = 0.0
	_sword_hitbox.call("deactivate")
	_skill_hitbox.call("deactivate")
	velocity.x = 0.0


func _finish_heal() -> void:
	if not healing:
		return
	healing = false
	var previous_health: int = health
	health = mini(maximum_health, health + heal_amount)
	if health > previous_health:
		skill_system.call("spend_spirit", 1)
	health_changed.emit(health, maximum_health)


func _cancel_heal() -> void:
	healing = false
	_heal_timer = 0.0


func receive_combat_hit(hitbox: Area2D) -> void:
	if not is_instance_valid(hitbox):
		return
	var source: Node = hitbox.get("source")
	if String(hitbox.get("attack_kind")) == "pull" and is_instance_valid(source) and source is Node2D:
		apply_pull((source as Node2D).global_position, 250.0)
	receive_boss_attack(
		int(hitbox.get("damage")), source, String(hitbox.get("attack_label")), hitbox.get("knockback")
	)


func receive_boss_attack(amount: int, source: Node, attack_label: String, knockback: Vector2) -> bool:
	if _death_timer > 0.0 or _hurt_timer > 0.0 or _dash_timer > 0.0:
		return true
	if _parry_timer > 0.0:
		_parry_timer = 0.0
		parry_active = false
		if is_instance_valid(source) and source.has_method("on_player_parried"):
			source.call("on_player_parried", self)
		gain_spirit(1)
		return true
	take_damage(amount, knockback)
	return false


func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if _hurt_timer > 0.0 or _dash_timer > 0.0 or _death_timer > 0.0:
		return
	if healing:
		_cancel_heal()
	_sword_hitbox.call("deactivate")
	_skill_hitbox.call("deactivate")
	health = maxi(0, health - amount)
	_hurt_timer = 0.68
	_animation_event_id += 1
	velocity += knockback
	health_changed.emit(health, maximum_health)
	if health <= 0:
		_death_timer = 0.95
		velocity = Vector2.ZERO
		_hurtbox.call("set_enabled", false)
		player_defeated.emit()


func gain_spirit(amount: int = 1) -> void:
	skill_system.call("add_spirit", amount)


func get_spirit_charges() -> int:
	return int(skill_system.call("get_spirit_charges"))


func get_maximum_spirit_charges() -> int:
	return int(skill_system.call("get_maximum_spirit_charges"))


func apply_pull(source_position: Vector2, strength: float) -> void:
	if _death_timer > 0.0 or _dash_timer > 0.0:
		return
	velocity.x += signf(source_position.x - global_position.x) * strength


func set_respawn_point(point: Vector2) -> void:
	_respawn_point = point


func rest_at_shrine(point: Vector2) -> void:
	_respawn_point = point
	health = maximum_health
	skill_system.call("refill_spirit")
	health_changed.emit(health, maximum_health)


func reset_for_test(point: Vector2) -> void:
	_respawn_point = point
	global_position = point
	velocity = Vector2.ZERO
	health = maximum_health
	skill_system.call("refill_spirit")
	_death_timer = 0.0
	_respawn_timer = 0.0
	_interact_timer = 0.0
	_hurt_timer = 0.9
	_dash_timer = 0.0
	_dash_is_airborne = false
	_air_dash_available = true
	_air_jump_used = false
	_air_jump_animation_timer = 0.0
	_dash_cooldown_timer = 0.0
	_parry_timer = 0.0
	_parry_cooldown_timer = 0.0
	_attack_timer = 0.0
	_attack_hit_delay = 0.0
	_attack_active_timer = 0.0
	_attack_active_duration = 0.0
	_attack_recovery_timer = 0.0
	_combo_window_timer = 0.0
	_skill_active_timer = 0.0
	_skill_pose_timer = 0.0
	_heal_timer = 0.0
	healing = false
	attack_pose = false
	parry_active = false
	_sword_hitbox.call("deactivate")
	_skill_hitbox.call("deactivate")
	_hurtbox.call("set_enabled", true)
	health_changed.emit(health, maximum_health)


func _respawn() -> void:
	_death_timer = 0.0
	_respawn_timer = 0.66
	_dash_is_airborne = false
	_air_dash_available = true
	_air_jump_used = false
	_air_jump_animation_timer = 0.0
	_animation_event_id += 1
	global_position = _respawn_point
	velocity = Vector2.ZERO
	health = maximum_health
	skill_system.call("refill_spirit")
	_hurt_timer = 1.1
	_hurtbox.call("set_enabled", true)
	health_changed.emit(health, maximum_health)


func _update_visual() -> void:
	if is_instance_valid(visual):
		visual.scale.x = facing
		visual.queue_redraw()
