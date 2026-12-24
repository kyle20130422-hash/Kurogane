extends CanvasLayer

const INPUT_SETUP = preload("res://scripts/systems/input_setup.gd")
const ACTIONS: Array[Dictionary] = [
	{"id": &"move_left", "label": "向左移動"},
	{"id": &"move_right", "label": "向右移動"},
	{"id": &"move_up", "label": "向上／上斬"},
	{"id": &"move_down", "label": "向下／空中下斬"},
	{"id": &"jump", "label": "跳躍"},
	{"id": &"attack", "label": "武士刀攻擊"},
	{"id": &"dodge", "label": "閃避"},
	{"id": &"parry", "label": "彈刀"},
	{"id": &"heal", "label": "靈息治療"},
	{"id": &"skill_primary", "label": "秘技一：風切"},
	{"id": &"skill_secondary", "label": "秘技二：破雲斬"},
	{"id": &"interact", "label": "互動／息燈"}
]

var _overlay: Control
var _status_label: Label
var _rebind_buttons: Dictionary = {}
var _waiting_action: StringName = &""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	_build_open_button()
	_build_overlay()
	set_process_input(true)


func _build_open_button() -> void:
	var open_button := Button.new()
	open_button.name = "KeybindingOpenButton"
	open_button.text = "按鍵設定"
	open_button.anchor_left = 1.0
	open_button.anchor_right = 1.0
	open_button.offset_left = -226.0
	open_button.offset_right = -32.0
	open_button.offset_top = 116.0
	open_button.offset_bottom = 164.0
	open_button.add_theme_font_size_override("font_size", 20)
	open_button.pressed.connect(_open_menu)
	add_child(open_button)


func _build_overlay() -> void:
	_overlay = Control.new()
	_overlay.name = "KeybindingOverlay"
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	add_child(_overlay)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0.015, 0.02, 0.03, 0.84)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(970.0, 850.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.075, 0.085, 0.105, 0.98)
	style.border_color = Color(0.44, 0.37, 0.26, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 26
	style.content_margin_right = 26
	style.content_margin_top = 22
	style.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	panel.add_child(content)

	var title := Label.new()
	title.text = "操作設定"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.94, 0.83, 0.66))
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "選擇「重新指定」，再按下新的鍵盤按鍵或滑鼠按鍵。手把設定不會被更動。"
	subtitle.add_theme_font_size_override("font_size", 17)
	content.add_child(subtitle)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	content.add_child(header)
	var heading_action := Label.new()
	heading_action.text = "操作"
	heading_action.custom_minimum_size.x = 250
	header.add_child(heading_action)
	var heading_binding := Label.new()
	heading_binding.text = "目前按鍵"
	heading_binding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(heading_binding)
	var heading_button := Label.new()
	heading_button.text = "自訂"
	heading_button.custom_minimum_size.x = 160
	heading_button.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(heading_button)
	content.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0.0, 600.0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	content.add_child(scroll)
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 5)
	scroll.add_child(rows)

	for item in ACTIONS:
		var action: StringName = item["id"]
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(0.0, 46.0)
		row.add_theme_constant_override("separation", 14)
		rows.add_child(row)

		var name_label := Label.new()
		name_label.text = String(item["label"])
		name_label.custom_minimum_size.x = 250
		name_label.add_theme_font_size_override("font_size", 19)
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(name_label)

		var binding_label := Label.new()
		binding_label.name = "BindingLabel_%s" % String(action)
		binding_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		binding_label.add_theme_font_size_override("font_size", 18)
		binding_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.8))
		binding_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		row.add_child(binding_label)

		var rebind_button := Button.new()
		rebind_button.text = "重新指定"
		rebind_button.custom_minimum_size.x = 160
		rebind_button.add_theme_font_size_override("font_size", 17)
		rebind_button.pressed.connect(_on_rebind_pressed.bind(action, rebind_button))
		row.add_child(rebind_button)
		_rebind_buttons[action] = rebind_button

	_status_label = Label.new()
	_status_label.text = "設定會自動保存；滑鼠左鍵、右鍵與中鍵都可指定。"
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.custom_minimum_size = Vector2(0.0, 32.0)
	_status_label.add_theme_font_size_override("font_size", 16)
	content.add_child(_status_label)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 12)
	content.add_child(footer)
	var reset_button := Button.new()
	reset_button.text = "恢復預設按鍵"
	reset_button.custom_minimum_size = Vector2(190.0, 46.0)
	reset_button.pressed.connect(_on_reset_pressed)
	footer.add_child(reset_button)
	var close_button := Button.new()
	close_button.text = "完成"
	close_button.custom_minimum_size = Vector2(140.0, 46.0)
	close_button.pressed.connect(_close_menu)
	footer.add_child(close_button)

	_refresh_rows()


func _open_menu() -> void:
	_waiting_action = &""
	_refresh_rows()
	_overlay.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _close_menu() -> void:
	_waiting_action = &""
	_overlay.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_rebind_pressed(action: StringName, button: Button) -> void:
	_waiting_action = action
	button.text = "等待輸入…"
	_status_label.text = "請按下新鍵盤按鍵或滑鼠左／右／中鍵；按 Esc 取消。"


func _on_reset_pressed() -> void:
	_waiting_action = &""
	INPUT_SETUP.restore_default_bindings()
	_refresh_rows()
	_status_label.text = "所有鍵盤與滑鼠按鍵已恢復預設，並已保存。"


func _refresh_rows() -> void:
	for item in ACTIONS:
		var action: StringName = item["id"]
		var button: Button = _rebind_buttons.get(action)
		if button != null and action != _waiting_action:
			button.text = "重新指定"
		var label := find_child("BindingLabel_%s" % String(action), true, false) as Label
		if label != null:
			label.text = INPUT_SETUP.get_keyboard_mouse_display(action)


func _input(event: InputEvent) -> void:
	if not _overlay.visible:
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		var key_code := key_event.physical_keycode if key_event.physical_keycode != KEY_NONE else key_event.keycode
		if key_code == KEY_ESCAPE:
			if _waiting_action != &"":
				_waiting_action = &""
				_refresh_rows()
				_status_label.text = "已取消重新指定。"
			else:
				_close_menu()
			get_viewport().set_input_as_handled()
			return
		if _waiting_action != &"":
			var action := _waiting_action
			if INPUT_SETUP.set_custom_binding(action, key_event):
				_finish_rebind(action, "鍵盤按鍵已更新並保存。")
			else:
				_status_label.text = "這個按鍵無法使用，請再試一次。"
			get_viewport().set_input_as_handled()
			return

	if event is InputEventMouseButton and _waiting_action != &"":
		var mouse_event := event as InputEventMouseButton
		if not mouse_event.pressed:
			return
		var action := _waiting_action
		if INPUT_SETUP.set_custom_binding(action, mouse_event):
			_finish_rebind(action, "滑鼠按鍵已更新並保存。")
		else:
			_status_label.text = "只支援滑鼠左鍵、右鍵或中鍵，請再試一次。"
		get_viewport().set_input_as_handled()


func _finish_rebind(action: StringName, message: String) -> void:
	_waiting_action = &""
	_refresh_rows()
	_status_label.text = message + " 如與其他操作衝突，舊綁定已自動移除。"
