extends Control

@onready var start_button: Button = $Frame/StartButton
@onready var settings_button: Button = $Frame/SettingsButton
@onready var quit_button: Button = $Frame/QuitButton
@onready var title_label: Label = $Frame/Title
@onready var subtitle_label: Label = $Frame/Subtitle
@onready var header_label: Label = $Frame/Header
@onready var profile_title_label: Label = $Frame/ProfilePanel/ProfileTitle
@onready var profile_body_label: Label = $Frame/ProfilePanel/ProfileBody
@onready var signal_title_label: Label = $Frame/SignalPanel/SignalTitle
@onready var signal_body_label: Label = $Frame/SignalPanel/SignalBody
@onready var threat_bar_label: Label = $Frame/SignalPanel/ThreatBars
@onready var hint_label: Label = $Frame/Hint
@onready var settings_panel: SettingsPanel = $SettingsPanel

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	AppSettings.language_changed.connect(_refresh_text)
	_refresh_text()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_settings_pressed() -> void:
	settings_panel.open()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _refresh_text() -> void:
	title_label.text = AppSettings.text_for("game_title")
	subtitle_label.text = AppSettings.text_for("subtitle")
	header_label.text = AppSettings.text_for("menu_header")
	profile_title_label.text = AppSettings.text_for("profile_title")
	profile_body_label.text = AppSettings.text_for("profile_body")
	signal_title_label.text = AppSettings.text_for("signal_title")
	signal_body_label.text = AppSettings.text_for("signal_body")
	threat_bar_label.text = AppSettings.text_for("threat_bar")
	start_button.text = AppSettings.text_for("start_run")
	settings_button.text = AppSettings.text_for("settings")
	quit_button.text = AppSettings.text_for("quit")
	hint_label.text = AppSettings.text_for("hint")
