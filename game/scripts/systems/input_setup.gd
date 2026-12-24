extends RefCounted
class_name KuroganeInputSetup

## Runtime input defaults shared by keyboard and controller.

static func ensure_defaults() -> void:
	_bind_key("move_left", KEY_A)
	_bind_key("move_left", KEY_LEFT)
	_bind_key("move_right", KEY_D)
	_bind_key("move_right", KEY_RIGHT)
	_bind_key("move_up", KEY_W)
	_bind_key("move_up", KEY_UP)
	_bind_key("move_down", KEY_S)
	_bind_key("move_down", KEY_DOWN)
	_bind_key("jump", KEY_SPACE)
	_bind_key("attack", KEY_J)
	_bind_mouse("attack", MOUSE_BUTTON_LEFT)
	_bind_key("dodge", KEY_SHIFT)
	_bind_key("parry", KEY_K)
	_bind_mouse("parry", MOUSE_BUTTON_RIGHT)
	_bind_key("heal", KEY_Q)
	_bind_key("skill_primary", KEY_F)
	_bind_key("skill_secondary", KEY_G)
	_bind_key("interact", KEY_E)
	_bind_key("restart_encounter", KEY_R)
	_bind_key("select_boss_1", KEY_1)
	_bind_key("select_boss_2", KEY_2)
	_bind_key("select_boss_3", KEY_3)

	_bind_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_bind_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_bind_axis("move_up", JOY_AXIS_LEFT_Y, -1.0)
	_bind_axis("move_down", JOY_AXIS_LEFT_Y, 1.0)
	_bind_button("jump", JOY_BUTTON_A)
	_bind_button("dodge", JOY_BUTTON_B)
	_bind_button("attack", JOY_BUTTON_X)
	_bind_button("parry", JOY_BUTTON_Y)
	_bind_button("heal", JOY_BUTTON_RIGHT_SHOULDER)
	_bind_button("skill_primary", JOY_BUTTON_LEFT_SHOULDER)
	_bind_button("skill_secondary", JOY_BUTTON_RIGHT_STICK)
	_bind_button("interact", JOY_BUTTON_START)


static func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.18)


static func _bind_key(action: StringName, keycode: int) -> void:
	_ensure_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)


static func _bind_mouse(action: StringName, button: int) -> void:
	_ensure_action(action)
	var event := InputEventMouseButton.new()
	event.button_index = button
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)


static func _bind_button(action: StringName, button: int) -> void:
	_ensure_action(action)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)


static func _bind_axis(action: StringName, axis: int, value: float) -> void:
	_ensure_action(action)
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)
