extends Node2D

const PlayerScene := preload("res://scenes/player.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")
const BulletScene := preload("res://scenes/bullet.tscn")
const XPOrbScene := preload("res://scenes/xp_orb.tscn")
const UITheme := preload("res://ui/fungal_terminal_theme.tres")

@onready var world: Node2D = $World
@onready var stats_label: Label = $HUD/Stats
@onready var message_label: Label = $HUD/Message
@onready var pause_panel: Panel = $HUD/PausePanel
@onready var pause_title: Label = $HUD/PausePanel/PauseTitle
@onready var resume_button: Button = $HUD/PausePanel/ResumeButton
@onready var pause_settings_button: Button = $HUD/PausePanel/PauseSettingsButton
@onready var pause_restart_button: Button = $HUD/PausePanel/PauseRestartButton
@onready var pause_menu_button: Button = $HUD/PausePanel/PauseMenuButton
@onready var pause_stats_title: Label = $HUD/PausePanel/StatsTitle
@onready var pause_stats_text: Label = $HUD/PausePanel/StatsText
@onready var pause_items_title: Label = $HUD/PausePanel/ItemsTitle
@onready var pause_items_text: Label = $HUD/PausePanel/ItemsText
@onready var end_panel: Panel = $HUD/EndPanel
@onready var end_title: Label = $HUD/EndPanel/EndTitle
@onready var end_stats: Label = $HUD/EndPanel/EndStats
@onready var retry_button: Button = $HUD/EndPanel/RetryButton
@onready var end_menu_button: Button = $HUD/EndPanel/EndMenuButton
@onready var upgrade_panel: Panel = $HUD/UpgradePanel
@onready var upgrade_title: Label = $HUD/UpgradePanel/UpgradeTitle
@onready var upgrade_options: HBoxContainer = $HUD/UpgradePanel/UpgradeOptions
@onready var settings_panel: SettingsPanel = $HUD/SettingsPanel

var player: Player
var elapsed_time := 0.0
var run_duration := 60.0
var spawn_timer := 0.0
var shoot_timer := 0.0
var kills := 0
var ended := false
var pending_upgrades := 0
var is_user_paused := false
var items: Array[String] = []
var upgrade_pool: Array[Dictionary] = [
	{
		"id": "damage",
		"title_key": "damage",
		"body_key": "damage_body"
	},
	{
		"id": "attack_speed",
		"title_key": "attack_speed",
		"body_key": "attack_speed_body"
	},
	{
		"id": "max_health",
		"title_key": "max_health",
		"body_key": "max_health_body"
	},
	{
		"id": "move_speed",
		"title_key": "move_speed",
		"body_key": "move_speed_body"
	},
	{
		"id": "pickup_range",
		"title_key": "pickup_range",
		"body_key": "pickup_range_body"
	},
	{
		"id": "armor",
		"title_key": "armor",
		"body_key": "armor_body"
	}
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	player = PlayerScene.instantiate()
	player.position = Vector2(640, 360)
	player.died.connect(_on_player_died)
	player.leveled_up.connect(_on_player_leveled_up)
	world.add_child(player)
	resume_button.pressed.connect(_resume_run)
	pause_settings_button.pressed.connect(_open_settings_from_pause)
	pause_restart_button.pressed.connect(_restart_run)
	pause_menu_button.pressed.connect(_go_to_main_menu)
	retry_button.pressed.connect(_restart_run)
	end_menu_button.pressed.connect(_go_to_main_menu)
	settings_panel.closed.connect(_on_settings_closed)
	AppSettings.language_changed.connect(_refresh_text)
	_refresh_text()
	_update_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if ended or upgrade_panel.visible or settings_panel.visible:
			return

		if is_user_paused:
			_resume_run()
		else:
			_pause_run()

func _physics_process(delta: float) -> void:
	if ended or get_tree().paused:
		return

	elapsed_time += delta
	spawn_timer -= delta
	shoot_timer -= delta

	if spawn_timer <= 0.0:
		_spawn_enemy()
		spawn_timer = max(0.25, 1.0 - elapsed_time * 0.01)

	if shoot_timer <= 0.0:
		_fire_at_nearest_enemy()
		shoot_timer = 0.45 / player.attack_speed_multiplier

	if elapsed_time >= run_duration:
		_end_run(AppSettings.text_for("victory"))

	_update_hud()

func _spawn_enemy() -> void:
	var enemy: Enemy = EnemyScene.instantiate()
	enemy.target = player
	enemy.killed.connect(_on_enemy_killed.bind(enemy))

	var side := randi() % 4
	var margin := 80.0
	var viewport := get_viewport_rect().size
	if side == 0:
		enemy.position = Vector2(randf_range(-margin, viewport.x + margin), -margin)
	elif side == 1:
		enemy.position = Vector2(viewport.x + margin, randf_range(-margin, viewport.y + margin))
	elif side == 2:
		enemy.position = Vector2(randf_range(-margin, viewport.x + margin), viewport.y + margin)
	else:
		enemy.position = Vector2(-margin, randf_range(-margin, viewport.y + margin))

	world.add_child(enemy)

func _fire_at_nearest_enemy() -> void:
	var nearest: Node2D = null
	var nearest_distance := INF

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var distance := player.global_position.distance_squared_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance

	if nearest == null:
		return

	var bullet: Bullet = BulletScene.instantiate()
	bullet.position = player.global_position
	bullet.direction = (nearest.global_position - player.global_position).normalized()
	bullet.damage = 1.0 * player.damage_multiplier
	world.add_child(bullet)

func _on_enemy_killed(enemy: Enemy) -> void:
	kills += 1
	_spawn_xp_orb(enemy.global_position, enemy.experience_value)

func _spawn_xp_orb(spawn_position: Vector2, value: int) -> void:
	var orb: XPOrb = XPOrbScene.instantiate()
	orb.position = spawn_position
	orb.value = value
	orb.target = player
	world.add_child(orb)

func _on_player_leveled_up() -> void:
	pending_upgrades += 1
	if not upgrade_panel.visible:
		_show_upgrade_choices()

func _show_upgrade_choices() -> void:
	get_tree().paused = true
	is_user_paused = false
	upgrade_panel.visible = true
	upgrade_title.text = AppSettings.text_for("choose_upgrade")

	for child in upgrade_options.get_children():
		child.queue_free()

	var choices := upgrade_pool.duplicate()
	choices.shuffle()
	for index in range(min(3, choices.size())):
		var upgrade: Dictionary = choices[index]
		var button := Button.new()
		button.custom_minimum_size = Vector2(224, 260)
		button.process_mode = Node.PROCESS_MODE_ALWAYS
		button.theme = UITheme
		button.text = "%s\n\n%s" % [
			AppSettings.text_for(upgrade["title_key"]),
			AppSettings.text_for(upgrade["body_key"])
		]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.pressed.connect(_select_upgrade.bind(upgrade["id"]))
		upgrade_options.add_child(button)

func _select_upgrade(upgrade_id: String) -> void:
	player.apply_upgrade(upgrade_id)
	pending_upgrades = int(max(0, pending_upgrades - 1))
	_update_hud()

	if pending_upgrades > 0:
		_show_upgrade_choices()
	else:
		upgrade_panel.visible = false
		get_tree().paused = false

func _pause_run() -> void:
	is_user_paused = true
	get_tree().paused = true
	pause_panel.visible = true
	_update_pause_panel()

func _resume_run() -> void:
	is_user_paused = false
	pause_panel.visible = false
	settings_panel.visible = false
	get_tree().paused = false

func _open_settings_from_pause() -> void:
	settings_panel.open()

func _on_settings_closed() -> void:
	if is_user_paused:
		pause_panel.visible = true

func _restart_run() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _go_to_main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _on_player_died() -> void:
	if ended:
		return

	_end_run(AppSettings.text_for("defeat"))

func _end_run(text: String) -> void:
	ended = true
	pause_panel.visible = false
	upgrade_panel.visible = false
	settings_panel.visible = false
	message_label.visible = false
	end_title.text = text
	end_stats.text = _run_summary_text()
	end_panel.visible = true
	get_tree().paused = true

func _update_hud() -> void:
	var remaining: int = max(0, int(ceil(run_duration - elapsed_time)))
	if player == null:
		stats_label.text = "Loading"
		return

	stats_label.text = "%s %d/%d | %s %d | %s %d/%d | %s %d | %s %d" % [
		AppSettings.text_for("hp"),
		player.health,
		player.max_health,
		AppSettings.text_for("level"),
		player.level,
		AppSettings.text_for("xp"),
		player.experience,
		player.experience_to_next,
		AppSettings.text_for("time"),
		remaining,
		AppSettings.text_for("kills"),
		kills
	]

func _update_pause_panel() -> void:
	if player == null:
		return

	pause_stats_text.text = _player_stats_text()
	if items.size() > 0:
		pause_items_text.text = "\n".join(PackedStringArray(items))
	else:
		pause_items_text.text = AppSettings.text_for("no_items")

func _player_stats_text() -> String:
	return "%s: %d/%d\n%s: %d\n%s: %d/%d\n%s: %.2fx\n%s: %.2fx\n%s: %.0f\n%s: %d\n%s: %.0f\n%s: %d" % [
		AppSettings.text_for("hp"),
		player.health,
		player.max_health,
		AppSettings.text_for("level"),
		player.level,
		AppSettings.text_for("xp"),
		player.experience,
		player.experience_to_next,
		AppSettings.text_for("damage_stat"),
		player.damage_multiplier,
		AppSettings.text_for("attack_speed_stat"),
		player.attack_speed_multiplier,
		AppSettings.text_for("move_speed_stat"),
		player.speed,
		AppSettings.text_for("armor_stat"),
		player.armor,
		AppSettings.text_for("pickup_range_stat"),
		player.pickup_range,
		AppSettings.text_for("kills"),
		kills
	]

func _run_summary_text() -> String:
	return "%s: %ds\n%s: %d\n%s: %d" % [
		AppSettings.text_for("time"),
		int(floor(elapsed_time)),
		AppSettings.text_for("level"),
		player.level if player else 1,
		AppSettings.text_for("kills"),
		kills
	]

func _refresh_text() -> void:
	pause_title.text = AppSettings.text_for("pause")
	resume_button.text = AppSettings.text_for("resume")
	pause_settings_button.text = AppSettings.text_for("settings")
	pause_restart_button.text = AppSettings.text_for("restart")
	pause_menu_button.text = AppSettings.text_for("main_menu")
	pause_stats_title.text = AppSettings.text_for("current_stats")
	pause_items_title.text = AppSettings.text_for("items")
	retry_button.text = AppSettings.text_for("restart")
	end_menu_button.text = AppSettings.text_for("main_menu")
	upgrade_title.text = AppSettings.text_for("choose_upgrade")
	_update_hud()
	if is_user_paused:
		_update_pause_panel()
	if end_panel.visible:
		end_stats.text = _run_summary_text()
