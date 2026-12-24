extends RefCounted
class_name KuroganeInputSetup

## Runtime input defaults, persistent keyboard / mouse remapping and controller defaults.

const BINDING_SAVE_PATH: String = "user://kurogane_input_bindings.json"
const CUSTOMIZABLE_ACTIONS: Array[StringName] = [
	&"move_left", &"move_right", &"move_up", &"move_down",
	&"jump", &"attack", &"dodge", &"parry", &"heal",
	&"skill_primary", &"skill_secondary", &"interact"
]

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


static func apply_saved_bindings() -> void:
	if not FileAccess.file_exists(BINDING_SAVE_PATH):
		return
	var file := FileAccess.open(BINDING_SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("KUROGANE control settings could not be opened.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		push_warning("KUROGANE control settings are invalid; defaults will be used.")
		return
	for action in CUSTOMIZABLE_ACTIONS:
		var action_key := String(action)
		if not parsed.has(action_key):
			continue
		_erase_keyboard_mouse_events(action)
		var entries: Variant = parsed.get(action_key, [])
		if not (entries is Array):
			continue
		for entry in entries:
			if not (entry is Dictionary):
				continue
			var kind := String(entry.get("type", ""))
			var code := int(entry.get("code", 0))
			if kind == "key" and code > 0:
				var key_event := InputEventKey.new()
				key_event.physical_keycode = code
				InputMap.action_add_event(action, key_event)
			elif kind == "mouse" and _is_supported_mouse_button(code):
				var mouse_event := InputEventMouseButton.new()
				mouse_event.button_index = code
				InputMap.action_add_event(action, mouse_event)


static func set_custom_binding(action: StringName, event: InputEvent) -> bool:
	if not CUSTOMIZABLE_ACTIONS.has(action) or event == null:
		return false
	var new_event: InputEvent
	if event is InputEventKey:
		var source_key := event as InputEventKey
		var code := source_key.physical_keycode
		if code == KEY_NONE:
			code = source_key.keycode
		if code == KEY_NONE:
			return false
		var key_event := InputEventKey.new()
		key_event.physical_keycode = code
		new_event = key_event
	elif event is InputEventMouseButton:
		var source_mouse := event as InputEventMouseButton
		if not _is_supported_mouse_button(source_mouse.button_index):
			return false
		var mouse_event := InputEventMouseButton.new()
		mouse_event.button_index = source_mouse.button_index
		new_event = mouse_event
	else:
		return false

	# New bindings win conflicts; the same key cannot trigger two configurable actions.
	for candidate in CUSTOMIZABLE_ACTIONS:
		for existing in InputMap.action_get_events(candidate):
			if candidate == action or _same_keyboard_mouse_event(existing, new_event):
				if existing is InputEventKey or existing is InputEventMouseButton:
					InputMap.action_erase_event(candidate, existing)
	InputMap.action_add_event(action, new_event)
	return save_current_bindings()


static func restore_default_bindings() -> void:
	for action in CUSTOMIZABLE_ACTIONS:
		_erase_keyboard_mouse_events(action)
	ensure_defaults()
	save_current_bindings()


static func save_current_bindings() -> bool:
	var payload: Dictionary = {}
	for action in CUSTOMIZABLE_ACTIONS:
		var entries: Array[Dictionary] = []
		for event in InputMap.action_get_events(action):
			if event is InputEventKey:
				var key_event := event as InputEventKey
				var code := int(key_event.physical_keycode)
				if code == KEY_NONE:
					code = int(key_event.keycode)
				if code != KEY_NONE:
					entries.append({"type": "key", "code": code})
			elif event is InputEventMouseButton:
				var mouse_event := event as InputEventMouseButton
				if _is_supported_mouse_button(mouse_event.button_index):
					entries.append({"type": "mouse", "code": int(mouse_event.button_index)})
		payload[String(action)] = entries
	var file := FileAccess.open(BINDING_SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("KUROGANE control settings could not be saved: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	return true


static func get_keyboard_mouse_display(action: StringName) -> String:
	if not InputMap.has_action(action):
		return "未設定"
	var labels: Array[String] = []
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			var code := key_event.physical_keycode if key_event.physical_keycode != KEY_NONE else key_event.keycode
			var key_name := OS.get_keycode_string(code)
			if key_name.is_empty():
				key_name = "按鍵 %d" % int(code)
			if not labels.has(key_name):
				labels.append(key_name)
		elif event is InputEventMouseButton:
			var mouse_name := _mouse_button_name((event as InputEventMouseButton).button_index)
			if not labels.has(mouse_name):
				labels.append(mouse_name)
	return " / ".join(labels) if not labels.is_empty() else "未設定"


static func _erase_keyboard_mouse_events(action: StringName) -> void:
	if not InputMap.has_action(action):
		return
	for event in InputMap.action_get_events(action):
		if event is InputEventKey or event is InputEventMouseButton:
			InputMap.action_erase_event(action, event)


static func _same_keyboard_mouse_event(first: InputEvent, second: InputEvent) -> bool:
	if first is InputEventKey and second is InputEventKey:
		var a := first as InputEventKey
		var b := second as InputEventKey
		var a_code := a.physical_keycode if a.physical_keycode != KEY_NONE else a.keycode
		var b_code := b.physical_keycode if b.physical_keycode != KEY_NONE else b.keycode
		return a_code == b_code
	if first is InputEventMouseButton and second is InputEventMouseButton:
		return (first as InputEventMouseButton).button_index == (second as InputEventMouseButton).button_index
	return false


static func _is_supported_mouse_button(button: int) -> bool:
	return button == MOUSE_BUTTON_LEFT or button == MOUSE_BUTTON_RIGHT or button == MOUSE_BUTTON_MIDDLE


static func _mouse_button_name(button: int) -> String:
	match button:
		MOUSE_BUTTON_LEFT:
			return "滑鼠左鍵"
		MOUSE_BUTTON_RIGHT:
			return "滑鼠右鍵"
		MOUSE_BUTTON_MIDDLE:
			return "滑鼠中鍵"
		_:
			return "滑鼠按鍵 %d" % button
