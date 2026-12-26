extends Node2D

## First playable Sakuracho route. Room IDs and links follow WORLD_ATLAS.md.

const INPUT_SETUP = preload("res://scripts/systems/input_setup.gd")
const KEYBINDING_MENU_SCRIPT = preload("res://scripts/ui/keybinding_menu.gd")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/chaos_ronin.tscn")
const SHRINE_SCENE: PackedScene = preload("res://scenes/world/rest_shrine.tscn")
const ROOM_SCRIPT = preload("res://scripts/world/sakuracho_room.gd")
const TRAVERSAL_PICKUP_SCRIPT = preload("res://scripts/world/traversal_ability_pickup.gd")

const ROOM_NAMES: Dictionary = {
	"SK-01": "枯橋入口",
	"SK-02": "櫻石坡",
	"SK-03": "南町門"
}
const VALID_ROOMS: Array[String] = ["SK-01", "SK-02", "SK-03"]
const DEFAULT_SPAWN: Vector2 = Vector2(160.0, 850.0)

@onready var room_container: Node2D = $RoomContainer
@onready var actors: Node2D = $Actors
@onready var hearts: Control = $HUD/Panel/PlayerHearts
@onready var spirit_label: Label = $HUD/Panel/SpiritLabel
@onready var room_label: Label = $HUD/Panel/RoomLabel
@onready var status_label: Label = $HUD/Panel/Status
@onready var save_label: Label = $HUD/Panel/SaveStatus

var player: CharacterBody2D
var active_room: Node2D
var active_enemy: CharacterBody2D
var active_shrine: Node2D
var current_room_id: String = "SK-01"
var _transitioning: bool = false
var _status_timer: float = 0.0


func _ready() -> void:
	INPUT_SETUP.ensure_defaults()
	INPUT_SETUP.apply_saved_bindings()
	add_child(KEYBINDING_MENU_SCRIPT.new())
	get_tree().root.title = "KUROGANE — 黒鉄"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SaveGame.initialize_if_needed("SK-01", DEFAULT_SPAWN)
	var checkpoint: Dictionary = SaveGame.get_checkpoint()
	var start_room := String(checkpoint.get("room_id", "SK-01"))
	if not VALID_ROOMS.has(start_room):
		start_room = "SK-01"
	_load_room(start_room)
	_spawn_player(checkpoint)
	_spawn_room_contents()
	status_label.text = "踏上落櫻鎮外圍。向右前往櫻石坡，再抵達南町門。"


func _process(delta: float) -> void:
	if _status_timer > 0.0:
		_status_timer = maxf(0.0, _status_timer - delta)
		if _status_timer <= 0.0:
			status_label.text = "向右探索落櫻鎮；E 可與息燈互動並保存進度。"
	_refresh_hud()


func _load_room(room_id: String) -> void:
	current_room_id = room_id
	if is_instance_valid(active_enemy):
		active_enemy.queue_free()
	active_enemy = null
	active_shrine = null
	if is_instance_valid(active_room):
		active_room.queue_free()
	active_room = ROOM_SCRIPT.new() as Node2D
	active_room.name = "Room_%s" % room_id.replace("-", "_")
	room_container.add_child(active_room)
	active_room.call("configure", room_id)
	active_room.connect("exit_requested", Callable(self, "_on_room_exit_requested"))
	if is_instance_valid(player):
		_update_camera_limits()
	room_label.text = "%s　%s" % [room_id, String(ROOM_NAMES.get(room_id, "未命名房間"))]


func _spawn_player(checkpoint: Dictionary) -> void:
	player = PLAYER_SCENE.instantiate() as CharacterBody2D
	actors.add_child(player)
	var spawn_position: Vector2 = DEFAULT_SPAWN
	if String(checkpoint.get("room_id", "SK-01")) == current_room_id:
		var saved_position: Variant = checkpoint.get("position", DEFAULT_SPAWN)
		if saved_position is Vector2:
			spawn_position = saved_position
	player.global_position = spawn_position
	player.call("set_respawn_point", _checkpoint_position())
	var skill_system: Node = player.get_node("SkillSystem")
	skill_system.call("load_save_data", SaveGame.get_skill_state())
	player.connect("interact_requested", Callable(self, "_on_player_interact"))
	player.connect("player_defeated", Callable(self, "_on_player_defeated"))
	_update_camera_limits()


func _checkpoint_position() -> Vector2:
	var checkpoint: Dictionary = SaveGame.get_checkpoint()
	var saved_position: Variant = checkpoint.get("position", DEFAULT_SPAWN)
	if saved_position is Vector2:
		return saved_position
	return DEFAULT_SPAWN


func _spawn_room_contents() -> void:
	active_enemy = null
	active_shrine = null
	if current_room_id == "SK-01" and not SaveGame.has_world_flag("SK-01_chaos_ronin_defeated"):
		active_enemy = ENEMY_SCENE.instantiate() as CharacterBody2D
		actors.add_child(active_enemy)
		active_enemy.global_position = Vector2(1250.0, 850.0)
		active_enemy.connect("defeated", Callable(self, "_on_enemy_defeated"))
	if current_room_id == "SK-02":
		_spawn_traversal_pickup("double_jump", "浮葉步", Vector2(900.0, 668.0))
	if current_room_id == "SK-03":
		active_shrine = SHRINE_SCENE.instantiate() as Node2D
		active_room.add_child(active_shrine)
		active_shrine.position = Vector2(470.0, 850.0)
		_spawn_traversal_pickup("air_dash", "月影步", Vector2(1320.0, 430.0))


func _spawn_traversal_pickup(ability_id: String, ability_name: String, local_position: Vector2) -> void:
	if not is_instance_valid(player) or not is_instance_valid(active_room):
		return
	var skill_component: Node = player.get_node("SkillSystem")
	if bool(skill_component.call("has_traversal_ability", ability_id)):
		return
	var pickup := TRAVERSAL_PICKUP_SCRIPT.new() as Area2D
	pickup.call("configure", ability_id, ability_name)
	pickup.connect("collected", Callable(self, "_on_traversal_ability_collected"))
	active_room.add_child(pickup)
	pickup.position = local_position


func _on_traversal_ability_collected(ability_id: String, ability_name: String) -> void:
	var action_hint := "在空中再次按下跳躍，可額外跳一次。"
	if ability_id == "air_dash":
		action_hint = "在空中按下閃避，可向面向方向突進；落地或下劈命中可重新蓄勢。"
	_set_status("取得探索能力「%s」！%s" % [ability_name, action_hint], 5.0)


func _on_room_exit_requested(target_room_id: String, direction: String) -> void:
	if _transitioning or not VALID_ROOMS.has(target_room_id):
		return
	_transitioning = true
	var arrival := Vector2(150.0, 850.0) if direction == "right" else Vector2(1770.0, 850.0)
	_load_room(target_room_id)
	if is_instance_valid(player):
		player.global_position = arrival
		player.velocity = Vector2.ZERO
		player.call("set_respawn_point", _checkpoint_position())
	_spawn_room_contents()
	_transitioning = false
	_set_status("抵達 %s：%s" % [target_room_id, String(ROOM_NAMES.get(target_room_id, ""))], 2.2)


func _on_player_interact() -> void:
	if not is_instance_valid(player):
		return
	if not is_instance_valid(active_shrine):
		_set_status("這裡沒有可點亮的息燈。", 1.8)
		return
	if player.global_position.distance_to(active_shrine.global_position) > 145.0:
		_set_status("靠近息燈後再按 E。", 1.8)
		return
	var checkpoint_position: Vector2 = active_shrine.global_position + Vector2(-96.0, 0.0)
	player.call("rest_at_shrine", checkpoint_position)
	player.call("set_respawn_point", checkpoint_position)
	var skill_system: Node = player.get_node("SkillSystem")
	var saved: bool = SaveGame.save_at_shrine(
		current_room_id,
		checkpoint_position,
		skill_system.call("get_save_data")
	)
	if saved:
		_set_status("息燈已點亮！生命、靈息已補滿，進度已保存。", 3.5)
	else:
		_set_status("息燈已點亮，但寫入存檔失敗；請確認遊戲資料夾權限。", 3.5)


func _on_player_defeated() -> void:
	_set_status("武士倒下了，將返回最近點亮的息燈。", 2.4)
	call_deferred("_prepare_checkpoint_respawn")


func _prepare_checkpoint_respawn() -> void:
	if not is_instance_valid(player):
		return
	var checkpoint: Dictionary = SaveGame.get_checkpoint()
	var checkpoint_room := String(checkpoint.get("room_id", "SK-01"))
	if not VALID_ROOMS.has(checkpoint_room):
		checkpoint_room = "SK-01"
	if checkpoint_room != current_room_id:
		_load_room(checkpoint_room)
		_spawn_room_contents()
	player.call("set_respawn_point", _checkpoint_position())


func _on_enemy_defeated() -> void:
	SaveGame.set_world_flag("SK-01_chaos_ronin_defeated", true, true)
	_set_status("混沌浪人已被擊敗。此處的威脅已記錄。", 3.0)
	if is_instance_valid(active_enemy):
		active_enemy.queue_free()
	active_enemy = null


func _update_camera_limits() -> void:
	if not is_instance_valid(player):
		return
	var camera := player.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	camera.limit_left = 0
	camera.limit_right = 1920
	camera.limit_top = 0
	camera.limit_bottom = 1080


func _set_status(message: String, duration: float = 2.5) -> void:
	status_label.text = message
	_status_timer = duration


func _refresh_hud() -> void:
	if not is_instance_valid(player):
		return
	hearts.call("set_health", int(player.get("health")), int(player.get("maximum_health")))
	var skill_component: Node = player.get_node("SkillSystem")
	var ability_display := String(skill_component.call("get_traversal_ability_display"))
	spirit_label.text = "靈息　%d / %d　｜　F 風切　G 破雲斬　Q 治療　｜　探索：%s" % [
		int(player.call("get_spirit_charges")),
		int(player.call("get_maximum_spirit_charges")),
		ability_display
	]
	var checkpoint: Dictionary = SaveGame.get_checkpoint()
	var checkpoint_room := String(checkpoint.get("room_id", "SK-01"))
	var lit := SaveGame.has_world_flag("shrine_SK-03_lit")
	var save_message := "南町門息燈已點亮" if lit else "尚未點亮息燈（目前重生點：%s）" % checkpoint_room
	save_label.text = "存檔點：" + save_message
