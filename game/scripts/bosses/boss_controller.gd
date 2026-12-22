extends CharacterBody2D

signal health_changed(current_health: int, maximum_health: int)
signal defeated(boss_name: String)

enum State { IDLE, TELEGRAPH, ATTACK, RECOVERY, STAGGERED, DEFEATED }

@export_enum("Dragon-Lion", "Tengu", "Hashihime") var boss_kind: int = 0
@export var maximum_health: int = 300

var health: int = 300
var state: State = State.IDLE
var facing: float = -1.0
var phase_two: bool = false
var telegraph_ratio: float = 0.0
var current_attack_name: String = "待機"

var _state_timer: float = 0.8
var _current_attack: Dictionary = {}
var _attack_index: int = 0
var _attack_started: bool = false
var _attack_hit_applied: bool = false
var _player: Node2D = null

@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var visual: Node2D = $Visual


func _ready() -> void:
	add_to_group("bosses")
	health = maximum_health
	health_changed.emit(health, maximum_health)


func _physics_process(delta: float) -> void:
	_find_player()
	if state == State.DEFEATED:
		return

	if not is_on_floor():
		velocity.y += 1100.0 * delta
	else:
		velocity.y = maxf(0.0, velocity.y)

	match state:
		State.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0 and _player != null:
				_begin_attack()
		State.TELEGRAPH:
			_face_player()
			_state_timer -= delta
			var windup: float = maxf(0.01, float(_current_attack.get("windup", 0.8)))
			telegraph_ratio = clampf(_state_timer / windup, 0.0, 1.0)
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			if _state_timer <= 0.0:
				state = State.ATTACK
				_attack_started = false
				_attack_hit_applied = false
		State.ATTACK:
			if not _attack_started:
				_attack_started = true
				_state_timer = float(_current_attack.get("duration", 0.25))
				if String(_current_attack.get("kind", "")) == "charge":
					velocity.x = facing * float(_current_attack.get("speed", 520.0))
			_state_timer -= delta
			if not _attack_hit_applied and _state_timer <= float(_current_attack.get("duration", 0.25)) * 0.55:
				_resolve_attack()
			if _state_timer <= 0.0:
				state = State.RECOVERY
				_state_timer = float(_current_attack.get("recover", 0.9))
				velocity.x = 0.0
				telegraph_ratio = 0.0
		State.RECOVERY:
			velocity.x = move_toward(velocity.x, 0.0, 2200.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.IDLE
				_state_timer = 0.22
		State.STAGGERED:
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.IDLE
				_state_timer = 0.3

	move_and_slide()
	if is_instance_valid(visual):
		visual.scale.x = facing
		visual.queue_redraw()


func _find_player() -> void:
	if is_instance_valid(_player):
		return
	var candidate: Node = get_tree().get_first_node_in_group("player")
	if candidate is Node2D:
		_player = candidate as Node2D


func _face_player() -> void:
	if not is_instance_valid(_player):
		return
	var horizontal: float = _player.global_position.x - global_position.x
	if absf(horizontal) > 12.0:
		facing = signf(horizontal)


func _begin_attack() -> void:
	_face_player()
	var profiles: Array[Dictionary] = _get_attack_profiles()
	if profiles.is_empty():
		return
	_current_attack = profiles[_attack_index % profiles.size()]
	_attack_index += 1
	current_attack_name = String(_current_attack.get("name", "攻擊"))
	state = State.TELEGRAPH
	_state_timer = float(_current_attack.get("windup", 0.8))
	telegraph_ratio = 1.0
	_attack_started = false
	_attack_hit_applied = false


func _get_attack_profiles() -> Array[Dictionary]:
	if boss_kind == 0:
		if phase_two:
			return [
				{"name":"獅舞・躍撲", "kind":"charge", "windup":0.72, "duration":0.34, "recover":0.92, "damage":18, "range":175.0, "vertical":128.0, "speed":540.0},
				{"name":"龍舞・盤身掃擊", "kind":"sweep", "windup":0.92, "duration":0.27, "recover":0.98, "damage":21, "range":310.0, "vertical":150.0},
				{"name":"雙瑞・交錯合舞", "kind":"double_sweep", "windup":1.18, "duration":0.30, "recover":1.25, "damage":24, "range":360.0, "vertical":190.0}
			]
		return [
			{"name":"獅舞・躍撲", "kind":"charge", "windup":0.82, "duration":0.32, "recover":1.05, "damage":17, "range":165.0, "vertical":122.0, "speed":500.0},
			{"name":"龍舞・盤身掃擊", "kind":"sweep", "windup":1.02, "duration":0.26, "recover":1.08, "damage":19, "range":285.0, "vertical":142.0}
		]

	if boss_kind == 1:
		if phase_two:
			return [
				{"name":"天狗扇・裂風", "kind":"wind_wave", "windup":0.72, "duration":0.24, "recover":0.82, "damage":17, "range":470.0, "vertical":82.0},
				{"name":"天狗・俯衝", "kind":"charge", "windup":0.82, "duration":0.38, "recover":0.92, "damage":22, "range":185.0, "vertical":148.0, "speed":700.0},
				{"name":"亂風柱", "kind":"wind_wave", "windup":1.05, "duration":0.30, "recover":1.10, "damage":19, "range":360.0, "vertical":170.0}
			]
		return [
			{"name":"天狗扇・裂風", "kind":"wind_wave", "windup":0.88, "duration":0.22, "recover":0.98, "damage":16, "range":430.0, "vertical":78.0},
			{"name":"天狗・俯衝", "kind":"charge", "windup":1.02, "duration":0.34, "recover":1.16, "damage":21, "range":175.0, "vertical":138.0, "speed":650.0}
		]

	if phase_two:
		return [
			{"name":"橋姬・長袖橫掃", "kind":"sweep", "windup":0.75, "duration":0.30, "recover":0.90, "damage":19, "range":320.0, "vertical":125.0},
			{"name":"橋下牽引", "kind":"pull", "windup":0.96, "duration":0.34, "recover":1.02, "damage":16, "range":460.0, "vertical":220.0},
			{"name":"水鏡・反流", "kind":"wind_wave", "windup":1.04, "duration":0.28, "recover":1.12, "damage":21, "range":460.0, "vertical":100.0}
		]
	return [
		{"name":"橋姬・長袖橫掃", "kind":"sweep", "windup":0.92, "duration":0.28, "recover":1.05, "damage":18, "range":295.0, "vertical":118.0},
		{"name":"橋下牽引", "kind":"pull", "windup":1.12, "duration":0.32, "recover":1.18, "damage":15, "range":420.0, "vertical":210.0}
	]


func _resolve_attack() -> void:
	_attack_hit_applied = true
	if not is_instance_valid(_player) or not _player.has_method("receive_boss_attack"):
		return

	var difference: Vector2 = _player.global_position - global_position
	var attack_kind: String = String(_current_attack.get("kind", "sweep"))
	var horizontal_range: float = float(_current_attack.get("range", 240.0))
	var vertical_range: float = float(_current_attack.get("vertical", 120.0))

	if difference.x * facing < -25.0:
		return
	if absf(difference.x) > horizontal_range or absf(difference.y) > vertical_range:
		return

	if attack_kind == "pull" and _player.has_method("apply_pull"):
		_player.apply_pull(global_position, 250.0)

	var damage: int = int(_current_attack.get("damage", 16))
	var label: String = String(_current_attack.get("name", "Boss 攻擊"))
	var knockback := Vector2(facing * 260.0, -185.0)
	_player.receive_boss_attack(damage, self, label, knockback)


func take_damage(amount: int, _source: Node = null) -> void:
	if state == State.DEFEATED:
		return
	health = maxi(0, health - amount)
	phase_two = health <= int(float(maximum_health) * 0.5)
	health_changed.emit(health, maximum_health)

	if health <= 0:
		state = State.DEFEATED
		velocity = Vector2.ZERO
		collision_layer = 0
		collision_mask = 0
		if is_instance_valid(body_shape):
			body_shape.set_deferred("disabled", true)
		defeated.emit(get_boss_display_name())
	else:
		state = State.STAGGERED
		_state_timer = 0.24
		velocity.x = -facing * 95.0


func on_player_parried(_player_node: Node) -> void:
	if state == State.DEFEATED:
		return
	health = maxi(0, health - 14)
	phase_two = health <= int(float(maximum_health) * 0.5)
	health_changed.emit(health, maximum_health)
	if health <= 0:
		state = State.DEFEATED
		collision_layer = 0
		collision_mask = 0
		if is_instance_valid(body_shape):
			body_shape.set_deferred("disabled", true)
		defeated.emit(get_boss_display_name())
	else:
		state = State.STAGGERED
		_state_timer = 0.82
		velocity.x = -facing * 130.0


func get_boss_display_name() -> String:
	match boss_kind:
		0:
			return "龍獅雙瑞"
		1:
			return "天狗"
		_:
			return "橋姬"
