extends Node2D

## Uses the new sprite atlas only for grounded idle/walk.
## Combat, dash, hurt and airborne poses retain the original procedural fallback.

@onready var sprite_animation: AnimatedSprite2D = $SpriteAnimation
@onready var fallback_visual: Node2D = $FallbackVisual


func _process(_delta: float) -> void:
	var actor: Node = get_parent()
	if actor == null:
		return
	var velocity: Vector2 = actor.get("velocity")
	var grounded: bool = bool(actor.call("is_on_floor"))
	var special_pose: bool = (
		bool(actor.get("attack_pose"))
		or bool(actor.get("parry_active"))
		or bool(actor.get("healing"))
		or float(actor.get("_dash_timer")) > 0.0
		or float(actor.get("_hurt_timer")) > 0.0
		or not grounded
	)
	var use_sprite: bool = not special_pose
	sprite_animation.visible = use_sprite
	fallback_visual.visible = not use_sprite
	if use_sprite:
		var target_animation: StringName = &"walk" if absf(velocity.x) > 35.0 else &"idle"
		if sprite_animation.animation != target_animation:
			sprite_animation.play(target_animation)
	else:
		fallback_visual.queue_redraw()
