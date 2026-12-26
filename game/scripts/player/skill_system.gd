extends Node

## Data-driven active techniques sharing the spirit resource with healing.

signal spirit_changed(current: int, maximum: int)
signal skills_changed
signal skill_used(skill_id: String, display_name: String)

const TRAVERSAL_ABILITY_CATALOG: Dictionary = {
	"double_jump": {
		"display_name": "浮葉步",
		"description": "在空中額外跳躍一次。"
	},
	"air_dash": {
		"display_name": "月影步",
		"description": "在空中施展一次快速突進；落地或成功下劈可重新蓄勢。"
	}
}

const SKILL_CATALOG: Dictionary = {
	"wind_slash": {
		"display_name": "風切",
		"description": "向前放出長距離的風刃。",
		"cost": 1, "cooldown": 0.65, "damage": 30,
		"width": 420.0, "height": 82.0, "offset_x": 218.0, "offset_y": -8.0,
		"active_duration": 0.16, "knockback": 240.0
	},
	"sky_cleave": {
		"display_name": "破雲斬",
		"description": "向前上方斬出弧形刀氣。",
		"cost": 1, "cooldown": 1.05, "damage": 34,
		"width": 210.0, "height": 208.0, "offset_x": 96.0, "offset_y": -72.0,
		"active_duration": 0.18, "knockback": 285.0
	}
}

@export_range(1, 5, 1) var maximum_spirit_charges: int = 3
@export_range(0, 5, 1) var starting_spirit_charges: int = 3

var spirit_charges: int = 3
var unlocked_skill_ids: Array[String] = ["wind_slash", "sky_cleave"]
var equipped_skill_ids: Array[String] = ["wind_slash", "sky_cleave"]
var unlocked_traversal_ability_ids: Array[String] = []
var _cooldowns: Dictionary = {}


func _ready() -> void:
	maximum_spirit_charges = maxi(1, maximum_spirit_charges)
	spirit_charges = clampi(starting_spirit_charges, 0, maximum_spirit_charges)
	spirit_changed.emit(spirit_charges, maximum_spirit_charges)


func tick_cooldowns(delta: float) -> void:
	for skill_id in _cooldowns.keys():
		_cooldowns[skill_id] = maxf(0.0, float(_cooldowns[skill_id]) - delta)


func use_slot(slot: int) -> Dictionary:
	if slot < 0 or slot >= equipped_skill_ids.size():
		return {}
	var skill_id: String = equipped_skill_ids[slot]
	if skill_id.is_empty() or not unlocked_skill_ids.has(skill_id) or not SKILL_CATALOG.has(skill_id):
		return {}
	if float(_cooldowns.get(skill_id, 0.0)) > 0.0:
		return {}
	var definition: Dictionary = SKILL_CATALOG[skill_id]
	if not spend_spirit(int(definition.get("cost", 1))):
		return {}
	_cooldowns[skill_id] = float(definition.get("cooldown", 0.8))
	var result: Dictionary = definition.duplicate(true)
	result["id"] = skill_id
	skill_used.emit(skill_id, String(definition.get("display_name", skill_id)))
	return result


func unlock_skill(skill_id: String) -> bool:
	if not SKILL_CATALOG.has(skill_id) or unlocked_skill_ids.has(skill_id):
		return false
	unlocked_skill_ids.append(skill_id)
	skills_changed.emit()
	_persist_skill_state()
	return true


func equip_skill(slot: int, skill_id: String) -> bool:
	if slot < 0 or slot >= equipped_skill_ids.size():
		return false
	if not unlocked_skill_ids.has(skill_id) or not SKILL_CATALOG.has(skill_id):
		return false
	equipped_skill_ids[slot] = skill_id
	skills_changed.emit()
	_persist_skill_state()
	return true



func unlock_traversal_ability(ability_id: String) -> bool:
	if not TRAVERSAL_ABILITY_CATALOG.has(ability_id):
		return false
	if unlocked_traversal_ability_ids.has(ability_id):
		return false
	unlocked_traversal_ability_ids.append(ability_id)
	skills_changed.emit()
	_persist_skill_state()
	return true


func has_traversal_ability(ability_id: String) -> bool:
	return unlocked_traversal_ability_ids.has(ability_id)


func get_traversal_ability_display() -> String:
	var names: Array[String] = []
	for ability_id in ["double_jump", "air_dash"]:
		if unlocked_traversal_ability_ids.has(ability_id):
			names.append(String(TRAVERSAL_ABILITY_CATALOG[ability_id]["display_name"]))
	return "／".join(names) if not names.is_empty() else "尚未取得"


func load_save_data(save_data: Dictionary) -> void:
	if save_data.is_empty():
		return
	var loaded_unlocked: Array[String] = []
	var raw_unlocked: Variant = save_data.get("unlocked_skill_ids", [])
	if raw_unlocked is Array:
		for raw_id in raw_unlocked:
			var skill_id := String(raw_id)
			if SKILL_CATALOG.has(skill_id) and not loaded_unlocked.has(skill_id):
				loaded_unlocked.append(skill_id)
	if not loaded_unlocked.is_empty():
		unlocked_skill_ids = loaded_unlocked

	var raw_equipped: Variant = save_data.get("equipped_skill_ids", [])
	if raw_equipped is Array:
		for slot in range(mini(equipped_skill_ids.size(), raw_equipped.size())):
			var skill_id := String(raw_equipped[slot])
			if SKILL_CATALOG.has(skill_id) and unlocked_skill_ids.has(skill_id):
				equipped_skill_ids[slot] = skill_id
	var loaded_traversal: Array[String] = []
	var raw_traversal: Variant = save_data.get("unlocked_traversal_ability_ids", [])
	if raw_traversal is Array:
		for raw_id in raw_traversal:
			var ability_id := String(raw_id)
			if TRAVERSAL_ABILITY_CATALOG.has(ability_id) and not loaded_traversal.has(ability_id):
				loaded_traversal.append(ability_id)
	unlocked_traversal_ability_ids = loaded_traversal
	skills_changed.emit()


func get_save_data() -> Dictionary:
	return {
		"unlocked_skill_ids": unlocked_skill_ids.duplicate(),
		"equipped_skill_ids": equipped_skill_ids.duplicate(),
		"unlocked_traversal_ability_ids": unlocked_traversal_ability_ids.duplicate()
	}


func _persist_skill_state() -> void:
	var save_node := get_node_or_null("/root/SaveGame")
	if save_node != null and save_node.has_method("update_skill_state"):
		save_node.call("update_skill_state", get_save_data())


func add_spirit(amount: int = 1) -> void:
	if amount <= 0:
		return
	var previous: int = spirit_charges
	spirit_charges = mini(maximum_spirit_charges, spirit_charges + amount)
	if spirit_charges != previous:
		spirit_changed.emit(spirit_charges, maximum_spirit_charges)


func spend_spirit(amount: int = 1) -> bool:
	if amount <= 0 or spirit_charges < amount:
		return false
	spirit_charges -= amount
	spirit_changed.emit(spirit_charges, maximum_spirit_charges)
	return true


func refill_spirit() -> void:
	spirit_charges = maximum_spirit_charges
	_cooldowns.clear()
	spirit_changed.emit(spirit_charges, maximum_spirit_charges)


func get_spirit_charges() -> int:
	return spirit_charges


func get_maximum_spirit_charges() -> int:
	return maximum_spirit_charges
