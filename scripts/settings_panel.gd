extends Panel
class_name SettingsPanel

signal closed

@onready var title_label: Label = $Title
@onready var language_label: Label = $LanguageLabel
@onready var language_option: OptionButton = $LanguageOption
@onready var close_button: Button = $CloseButton

func _ready() -> void:
	language_option.add_item(AppSettings.text_for("english"), 0)
	language_option.add_item(AppSettings.text_for("chinese"), 1)
	language_option.item_selected.connect(_on_language_selected)
	close_button.pressed.connect(_on_close_pressed)
	AppSettings.language_changed.connect(_refresh_text)
	_refresh_text()

func open() -> void:
	visible = true
	_refresh_text()

func _refresh_text() -> void:
	title_label.text = AppSettings.text_for("settings_title")
	language_label.text = AppSettings.text_for("language")
	close_button.text = AppSettings.text_for("close")
	language_option.set_item_text(0, AppSettings.text_for("english"))
	language_option.set_item_text(1, AppSettings.text_for("chinese"))
	language_option.select(1 if AppSettings.language == "zh" else 0)

func _on_language_selected(index: int) -> void:
	AppSettings.set_language("zh" if index == 1 else "en")

func _on_close_pressed() -> void:
	visible = false
	closed.emit()
