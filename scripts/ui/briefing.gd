extends Control
class_name Briefing

signal finished

@onready var title_label: Label = %TitleLabel
@onready var weather_label: Label = %WeatherLabel
@onready var body_label: Label = %BodyLabel
@onready var controls_label: Label = %ControlsLabel
@onready var start_button: Button = %StartButton

var data: Dictionary = {}

func setup(d: Dictionary) -> void:
	data = d.duplicate(true)

func _ready() -> void:
	title_label.text = "Noc %d" % int(data.get("night", 1))
	weather_label.text = "Warunki: %s" % data.get("weather", "-")
	body_label.text = data.get("briefing", "Brak notatek.")
	controls_label.text = "Sterowanie: WASD ruch, E luneta, PPM wyjście, LPM oznacz, R raport, F interakcja, Esc pauza"
	start_button.pressed.connect(func():
		finished.emit()
		queue_free()
	)
