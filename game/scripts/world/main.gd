extends Node2D

const INPUT_SETUP = preload("res://scripts/systems/input_setup.gd")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const BOSS_SCENES: Array[PackedScene] = [
	preload("res://scenes/bosses/dragon_lion.tscn"),
	preload("res://scenes/bosses/tengu.tscn"),
	preload("res://scenes/bosses/hashihime.tscn")
]

@onready var actors: Node2D = $Actors
@onready var boss_container: Node2D = $BossContainer
@onready var shrine: Node2D = $Shrine
@onready var player_health_bar: ProgressBar = $HUD/Panel/PlayerHealth
@onready var player_health_text: Label = $HUD/Panel/PlayerHealthText
@onready var boss_health_bar: ProgressBar = $HUD/Panel/BossHealth
@onready var boss_health_text: Label = $HUD/Panel/BossHealthText
@onready var boss_title: Label = $HUD/Panel/BossTitle
@onready var status_label: Label = $HUD/Panel/Status
@onready var help_label: Label = $HUD/Panel/Help

var player: CharacterBody2D
var active_boss: CharacterBody2D
var selected_boss: int = 0
var _status_timer: float = 0.0


func _ready() -> void:
	INPUT_SETUP.ensure_defaults()
	get_window().title = "KUROGANE — 黒鉄 | 戰鬥測試場"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	_spawn_player()
	_select_boss(0)
	help_label.text = "移動 A/D 或 ←/→　跳躍 Space　刀擊 J／左鍵　閃避 Shift　彈刀 K／右鍵　治療 Q　息燈 E"
	status_label.text = "開發測試場｜暫代向量圖形，非正式美術"


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("select_boss_1"):
		_select_boss(0)
	elif Input.is_action_just_pressed("select_boss_2"):
		_select_boss(1)
	elif Input.is_action_just_pressed("select_boss_3"):
		_select_boss(2)

	if Input.is_action_just_pressed("restart_encounter"):
		_restart_encounter()

	if _status_timer > 0.0:
		_status_timer = maxf(0.0, _status_timer - delta)
		if _status_timer <= 0.0:
			status_label.text = "開發測試場｜數字鍵 1–3 切換 Boss，R 重置"

	_refresh_hud()


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate() as CharacterBody2D
	actors.add_child(player)
	player.global_position = Vector2(360, 850)
	player.call("set_respawn_point", shrine.global_position + Vector2(0, -54))
	player.connect("interact_requested", Callable(self, "_on_player_interact"))
	player.connect("player_defeated", Callable(self, "_on_player_defeated"))


func _select_boss(index: int) -> void:
	selected_boss = clampi(index, 0, BOSS_SCENES.size() - 1)
	if is_instance_valid(active_boss):
		active_boss.queue_free()

	active_boss = BOSS_SCENES[selected_boss].instantiate() as CharacterBody2D
	boss_container.add_child(active_boss)
	active_boss.global_position = Vector2(1510, 850)
	active_boss.connect("defeated", Callable(self, "_on_boss_defeated"))
	status_label.text = "已切換測試對象：" + str(active_boss.call("get_boss_display_name"))
	_status_timer = 2.5
	_refresh_hud()


func _restart_encounter() -> void:
	if is_instance_valid(player):
		player.call("rest_at_shrine", shrine.global_position + Vector2(0, -54))
		player.global_position = shrine.global_position + Vector2(0, -54)
		player.velocity = Vector2.ZERO
	_select_boss(selected_boss)
	status_label.text = "測試已重置"
	_status_timer = 2.0


func _on_player_interact() -> void:
	if not is_instance_valid(player):
		return
	if player.global_position.distance_to(shrine.global_position) <= 132.0:
		player.call("rest_at_shrine", shrine.global_position + Vector2(0, -54))
		status_label.text = "息燈已點亮：生命、靈息補滿，重生位置已記錄"
	else:
		status_label.text = "附近沒有可互動的物件"
	_status_timer = 2.8


func _on_player_defeated() -> void:
	status_label.text = "武士倒下了。稍後會在息燈旁重新站起"
	_status_timer = 2.8


func _on_boss_defeated(boss_name: String) -> void:
	status_label.text = boss_name + " 測試完成。按 R 可重新開始"
	_status_timer = 4.0


func _refresh_hud() -> void:
	if is_instance_valid(player):
		var hp: int = int(player.get("health"))
		var max_hp: int = int(player.get("maximum_health"))
		player_health_bar.max_value = max_hp
		player_health_bar.value = hp
		player_health_text.text = "生命　%d / %d　　靈息　%d / %d" % [
			hp, max_hp, int(player.get("heal_charges")), int(player.get("maximum_heal_charges"))
		]

	if is_instance_valid(active_boss):
		var boss_hp: int = int(active_boss.get("health"))
		var boss_max_hp: int = int(active_boss.get("maximum_health"))
		boss_health_bar.max_value = boss_max_hp
		boss_health_bar.value = boss_hp
		boss_title.text = str(active_boss.call("get_boss_display_name"))
		boss_health_text.text = "%d / %d" % [boss_hp, boss_max_hp]
