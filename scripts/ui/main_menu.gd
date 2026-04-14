extends Control
class_name MainMenu

signal start_new_game
signal continue_game
signal quit_game
signal open_settings

var can_continue: bool = false

@onready var start_button: Button = %StartButton
@onready var continue_button: Button = %ContinueButton
@onready var quit_button: Button = %QuitButton
@onready var settings_button: Button = %SettingsButton

func setup(data: Dictionary) -> void:
	can_continue = data.get("can_continue", false)

func _ready() -> void:
	continue_button.disabled = not can_continue
	start_button.pressed.connect(func(): start_new_game.emit())
	continue_button.pressed.connect(func(): continue_game.emit())
	quit_button.pressed.connect(func(): quit_game.emit())
	settings_button.pressed.connect(func(): open_settings.emit())
