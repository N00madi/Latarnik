extends Control
class_name NightIntro

signal begin_night
signal back_to_menu

var night: int = 1
var difficulty_id: String = "standard"
var weather: String = ""
var briefing: String = ""

@onready var title_label: Label = %TitleLabel
@onready var info_label: Label = %InfoLabel
@onready var start_button: Button = %StartButton
@onready var back_button: Button = %BackButton

func setup(data: Dictionary) -> void:
	night = data.get("night", 1)
	difficulty_id = data.get("difficulty_id", "standard")
	weather = data.get("weather", "")
	briefing = data.get("briefing", "")

func _ready() -> void:
	title_label.text = "Noc %d" % night
	info_label.text = "Profil: %s\nWarunki: %s\nFaks: %s" % [difficulty_id.capitalize(), weather, briefing]
	start_button.pressed.connect(func(): begin_night.emit())
	back_button.pressed.connect(func(): back_to_menu.emit())
