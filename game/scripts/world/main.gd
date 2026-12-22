extends Node2D

const INPUT_SETUP = preload("res://scripts/systems/input_setup.gd")
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemies/chaos_ronin.tscn")
const BOSS_SCENES: Array[PackedScene] = [
	preload("res://scenes/bosses/dragon_lion.tscn"),
	preload("res://scenes/bosses/tengu.tscn"),
	preload("res://scenes/bosses/hashihime.tscn")
]

@onready var actors: Node2D = $Actors
@onready var boss_container: Node2D = $BossContainer
@onready var shrine: Node2D = $Shrine
@onready var player_hearts: Control = $HUD/Panel/PlayerHearts
@onready var player_health_text: Label = $HUD/Panel/PlayerHealthText
@onready var boss_health_bar: ProgressBar = $HUD/Panel/BossHealth
@onready var boss_health_text: Label = $HUD/Panel/BossHealthText
@onready var boss_title: Label = $HUD/Panel/BossTitle
@onready var status_label: Label = $HUD/Panel/Status
@onready var help_label: Label = $HUD/Panel/Help

var player: CharacterBody2D
var active_boss: CharacterBody2D
var active_enemy: CharacterBody2D
var selected_boss: int = 0
var _status_timer: float = 0.0


func _ready() -> void:
	INPUT_SETUP.ensure_defaults()
	get_tree().root.title = "KUROGANE — 黒鉄 | 戰鬥測試場"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_spawn_player()
	_spawn_enemy()
	_select_boss(0)
	help_label.text = "A/D 移動　Space 跳躍　J 刀擊　Shift 閃避　K 彈刀　Q 治療　F 風切　G 破雲斬　E 息燈"
	status_label.text = "戰鬥系統測試｜碰撞判定與敵人皆為程式原型，非正式美術"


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
			status_label.text = "測試場｜擊敗混沌浪人、測試兩招秘技；1–3 切換 Boss，R 重置"
	_refresh_hud()


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate() as CharacterBody2D
	actors.add_child(player)
	player.global_position = Vector2(360, 850)
	player.call("set_respawn_point", shrine.global_position + Vector2(0, -54))
	player.connect("interact_requested", Callable(self, "_on_player_interact"))
	player.connect("player_defeated", Callable(self, "_on_player_defeated"))
	player.connect("skill_performed", Callable(self, "_on_skill_performed"))


func _spawn_enemy() -> void:
	if is_instance_valid(active_enemy):
		active_enemy.queue_free()
	active_enemy = ENEMY_SCENE.instantiate() as CharacterBody2D
	actors.add_child(active_enemy)
	active_enemy.global_position = Vector2(1010, 850)
	active_enemy.connect("defeated", Callable(self, "_on_enemy_defeated"))


func _select_boss(index: int) -> void:
	selected_boss = clampi(index, 0, BOSS_SCENES.size() - 1)
	if is_instance_valid(active_boss):
		active_boss.queue_free()
	active_boss = BOSS_SCENES[selected_boss].instantiate() as CharacterBody2D
	boss_container.add_child(active_boss)
	active_boss.global_position = Vector2(1510, 825)
	active_boss.connect("defeated", Callable(self, "_on_boss_defeated"))
	status_label.text = "已切換測試對象：" + str(active_boss.call("get_boss_display_name"))
	_status_timer = 2.5
	_refresh_hud()


func _restart_encounter() -> void:
	if is_instance_valid(player):
		player.call("reset_for_test", shrine.global_position + Vector2(0, -54))
	_spawn_enemy()
	_select_boss(selected_boss)
	status_label.text = "測試已重置：混沌浪人與 Boss 已重置"
	_status_timer = 2.0


func _on_player_interact() -> void:
	if not is_instance_valid(player):
		return
	if player.global_position.distance_to(shrine.global_position) <= 132.0:
		player.call("rest_at_shrine", shrine.global_position + Vector2(0, -54))
		status_label.text = "息燈已點亮：生命與靈息補滿，重生位置已記錄"
	else:
		status_label.text = "附近沒有可互動的物件"
	_status_timer = 2.8


func _on_player_defeated() -> void:
	status_label.text = "武士倒下了。稍後會在息燈旁重新站起"
	_status_timer = 2.8


func _on_enemy_defeated() -> void:
	status_label.text = "混沌浪人已被擊敗。按 R 可重新測試"
	_status_timer = 3.5


func _on_skill_performed(display_name: String) -> void:
	status_label.text = "施展秘技：" + display_name
	_status_timer = 1.8


func _on_boss_defeated(boss_name: String) -> void:
	status_label.text = boss_name + " 測試完成。按 R 可重新開始"
	_status_timer = 4.0


func _refresh_hud() -> void:
	if is_instance_valid(player):
		player_hearts.call("set_health", int(player.get("health")), int(player.get("maximum_health")))
		player_health_text.text = "靈息　%d / %d　｜　F 風切　G 破雲斬" % [
			int(player.call("get_spirit_charges")), int(player.call("get_maximum_spirit_charges"))
		]
	if is_instance_valid(active_boss):
		var boss_hp: int = int(active_boss.get("health"))
		var boss_max_hp: int = int(active_boss.get("maximum_health"))
		boss_health_bar.max_value = boss_max_hp
		boss_health_bar.value = boss_hp
		boss_title.text = str(active_boss.call("get_boss_display_name"))
		boss_health_text.text = "%d / %d" % [boss_hp, boss_max_hp]
