extends Node2D

## Routes every implemented player action to an authored sprite animation.
const LANDING_DURATION := 0.34

@onready var sprite_animation: AnimatedSprite2D = $SpriteAnimation
@onready var fallback_visual: Node2D = $FallbackVisual

var _was_grounded: bool = true
var _landing_timer: float = 0.0
var _last_animation_key: String = ""


func _ready() -> void:
	var actor: Node = get_parent()
	if actor != null and actor.has_method("is_on_floor"):
		_was_grounded = bool(actor.call("is_on_floor"))
	fallback_visual.visible = false


func _process(delta: float) -> void:
	var actor: Node = get_parent()
	if actor == null:
		return

	var velocity: Vector2 = actor.get("velocity")
	var grounded: bool = bool(actor.call("is_on_floor"))
	if grounded and not _was_grounded:
		_landing_timer = LANDING_DURATION
	elif not grounded:
		_landing_timer = 0.0
	_was_grounded = grounded

	var target := &"idle"
	var is_one_shot := false
	if float(actor.get("_death_timer")) > 0.0:
		target = &"death"
		is_one_shot = true
	elif float(actor.get("_respawn_timer")) > 0.0:
		target = &"respawn"
		is_one_shot = true
	elif float(actor.get("_dash_timer")) > 0.0:
		target = &"air_dash" if bool(actor.get("_dash_is_airborne")) else &"dash"
		is_one_shot = true
	elif float(actor.get("_hurt_timer")) > 0.0:
		target = &"hurt"
		is_one_shot = true
	elif bool(actor.get("parry_active")):
		target = &"parry"
		is_one_shot = true
	elif float(actor.get("_air_jump_animation_timer")) > 0.0:
		target = &"double_jump"
		is_one_shot = true
	elif bool(actor.get("healing")):
		target = &"heal"
	elif float(actor.get("_skill_pose_timer")) > 0.0:
		var skill_id := String(actor.get("_skill_animation_id"))
		if skill_id == "wind_slash":
			target = &"wind_slash"
		elif skill_id == "sky_cleave":
			target = &"sky_cleave"
		else:
			target = &"slash_1"
		is_one_shot = true
	elif bool(actor.get("attack_pose")):
		var direction := String(actor.get("attack_direction"))
		if direction == "up":
			target = &"slash_up"
		elif direction == "down":
			target = &"slash_down"
		else:
			target = StringName("slash_%d" % clampi(int(actor.get("attack_stage")), 1, 3))
		is_one_shot = true
	elif float(actor.get("_interact_timer")) > 0.0:
		target = &"interact"
		is_one_shot = true
	elif grounded and _landing_timer > 0.0:
		_landing_timer = maxf(0.0, _landing_timer - delta)
		target = &"land"
		is_one_shot = true
	elif grounded:
		target = &"walk" if absf(velocity.x) > 35.0 else &"idle"
	else:
		target = &"jump" if velocity.y < -45.0 else &"fall"
		is_one_shot = target == &"jump"

	var action_token := ""
	if is_one_shot:
		action_token = ":" + str(int(actor.get("_animation_event_id")))
	var animation_key := String(target) + action_token
	if animation_key != _last_animation_key:
		sprite_animation.play(target)
		_last_animation_key = animation_key

	sprite_animation.visible = true
	fallback_visual.visible = false
