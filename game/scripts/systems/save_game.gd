extends Node

## Small, versioned JSON save for KUROGANE progression.
## The checkpoint is only advanced by resting at an active shrine.

const SAVE_PATH: String = "user://kurogane_save_01.json"
const SAVE_VERSION: int = 1

var _data: Dictionary = {}


func _ready() -> void:
	load_progress()


func load_progress() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		_data = {}
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("KUROGANE save could not be opened for reading.")
		_data = {}
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary):
		push_warning("KUROGANE save data is invalid; a new save will be created.")
		_data = {}
		return false
	_data = parsed
	if int(_data.get("save_version", 0)) != SAVE_VERSION:
		push_warning("KUROGANE save version is unsupported; a new save will be created.")
		_data = {}
		return false
	if not (_data.get("world_flags", {}) is Dictionary):
		_data["world_flags"] = {}
	if not (_data.get("skills", {}) is Dictionary):
		_data["skills"] = {}
	return true


func initialize_if_needed(room_id: String, spawn_position: Vector2) -> void:
	if not _data.is_empty():
		return
	_data = {
		"save_version": SAVE_VERSION,
		"checkpoint": {
			"room_id": room_id,
			"x": spawn_position.x,
			"y": spawn_position.y
		},
		"world_flags": {},
		"skills": {
			"unlocked_skill_ids": ["wind_slash", "sky_cleave"],
			"equipped_skill_ids": ["wind_slash", "sky_cleave"]
		}
	}
	save_progress()


func has_save() -> bool:
	return not _data.is_empty()


func get_checkpoint() -> Dictionary:
	var checkpoint: Dictionary = _data.get("checkpoint", {})
	return {
		"room_id": String(checkpoint.get("room_id", "SK-01")),
		"position": Vector2(
			float(checkpoint.get("x", 160.0)),
			float(checkpoint.get("y", 850.0))
		)
	}


func set_checkpoint(room_id: String, spawn_position: Vector2) -> void:
	_data["checkpoint"] = {
		"room_id": room_id,
		"x": spawn_position.x,
		"y": spawn_position.y
	}


func set_world_flag(flag_id: String, value: bool = true, write_through: bool = false) -> void:
	if flag_id.is_empty():
		return
	var flags: Dictionary = _data.get("world_flags", {})
	flags[flag_id] = value
	_data["world_flags"] = flags
	if write_through:
		save_progress()


func has_world_flag(flag_id: String) -> bool:
	var flags: Dictionary = _data.get("world_flags", {})
	return bool(flags.get(flag_id, false))


func get_skill_state() -> Dictionary:
	var skills: Dictionary = _data.get("skills", {})
	return skills.duplicate(true)


func update_skill_state(skill_state: Dictionary) -> void:
	if _data.is_empty():
		initialize_if_needed("SK-01", Vector2(160.0, 850.0))
	_data["skills"] = skill_state.duplicate(true)
	save_progress()


func save_at_shrine(room_id: String, spawn_position: Vector2, skill_state: Dictionary) -> bool:
	set_checkpoint(room_id, spawn_position)
	set_world_flag("shrine_%s_lit" % room_id, true)
	_data["skills"] = skill_state.duplicate(true)
	return save_progress()


func save_progress() -> bool:
	if _data.is_empty():
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("KUROGANE save failed: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(_data, "\t"))
	file.close()
	return true


func get_save_path() -> String:
	return SAVE_PATH
