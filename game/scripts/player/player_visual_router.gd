extends Node2D

## Routes grounded and airborne movement to the sprite atlas.
## Combat and special actions keep the procedural fallback until their sprite sets exist.

const LANDING_DURATION := 0.34

@onready var sprite_animation: AnimatedSprite2D = $SpriteAnimation
@onready var fallback_visual: Node2D = $FallbackVisual

var _was_grounded: bool = true
var _landing_timer: float = 0.0


func _ready() -> void:
	var actor: Node = get_parent()
	if actor != null and actor.has_method("is_on_floor"):
		_was_grounded = bool(actor.call("is_on_floor"))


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

	var special_pose: bool = (
		bool(actor.get("attack_pose"))
		or bool(actor.get("parry_active"))
		or bool(actor.get("healing"))
		or float(actor.get("_dash_timer")) > 0.0
		or float(actor.get("_hurt_timer")) > 0.0
	)
	var use_sprite: bool = not special_pose
	sprite_animation.visible = use_sprite
	fallback_visual.visible = not use_sprite

	if not use_sprite:
		fallback_visual.queue_redraw()
		return

	var target_animation: StringName
	if grounded:
		if _landing_timer > 0.0:
			_landing_timer = maxf(0.0, _landing_timer - delta)
			target_animation = &"land" if _landing_timer > 0.0 else _ground_animation(velocity)
		else:
			target_animation = _ground_animation(velocity)
	else:
		target_animation = &"jump" if velocity.y < -45.0 else &"fall"

	if sprite_animation.animation != target_animation:
		sprite_animation.play(target_animation)


func _ground_animation(velocity: Vector2) -> StringName:
	return &"walk" if absf(velocity.x) > 35.0 else &"idle"
