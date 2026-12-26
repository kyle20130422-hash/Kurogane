extends AnimatedSprite2D

## Complete current protagonist action set, sliced from the 4x19 transparent atlas.
const ATLAS = preload("res://assets/characters/protagonist_idle_walk_atlas.svg")
const FRAME_SIZE := Vector2(256.0, 256.0)
const FRAME_COUNT := 4


func _ready() -> void:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	_add_animation(frames, "idle", 0, 4.0, true)
	_add_animation(frames, "walk", 1, 8.0, true)
	_add_animation(frames, "jump", 2, 10.0, false)
	_add_animation(frames, "fall", 3, 7.0, true)
	_add_animation(frames, "land", 4, 12.0, false)
	_add_animation(frames, "slash_1", 5, 18.0, false)
	_add_animation(frames, "slash_2", 6, 16.7, false)
	_add_animation(frames, "slash_3", 7, 12.0, false)
	_add_animation(frames, "slash_up", 8, 16.0, false)
	_add_animation(frames, "slash_down", 9, 16.0, false)
	_add_animation(frames, "dash", 10, 25.0, false)
	_add_animation(frames, "parry", 11, 21.0, false)
	_add_animation(frames, "heal", 12, 5.5, true)
	_add_animation(frames, "hurt", 13, 6.0, false)
	_add_animation(frames, "death", 14, 4.2, false)
	_add_animation(frames, "respawn", 15, 6.0, false)
	_add_animation(frames, "wind_slash", 16, 13.3, false)
	_add_animation(frames, "sky_cleave", 17, 13.3, false)
	_add_animation(frames, "interact", 18, 9.0, false)
	_add_animation(frames, "double_jump", 19, 12.0, false)
	_add_animation(frames, "air_dash", 20, 25.0, false)
	sprite_frames = frames
	centered = true
	animation = "idle"
	play("idle")


func _add_animation(
	frames: SpriteFrames,
	animation_name: StringName,
	row: int,
	fps: float,
	looped: bool
) -> void:
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	frames.set_animation_loop(animation_name, looped)
	for frame_index in range(FRAME_COUNT):
		var atlas_frame := AtlasTexture.new()
		atlas_frame.atlas = ATLAS
		atlas_frame.region = Rect2(
			Vector2(float(frame_index) * FRAME_SIZE.x, float(row) * FRAME_SIZE.y),
			FRAME_SIZE
		)
		frames.add_frame(animation_name, atlas_frame)
