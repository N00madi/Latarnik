extends Control
class_name GameOver

signal back_to_menu

var reason: String = "Niepowodzenie"
var summary: Dictionary = {}

@onready var title_label: Label = %TitleLabel
@onready var summary_label: Label = %SummaryLabel
@onready var menu_button: Button = %MenuButton

func setup(data: Dictionary) -> void:
	reason = data.get("reason", reason)
	summary = data.get("summary", {})

func _ready() -> void:
	title_label.text = reason
	summary_label.text = "Threat: %.1f\nNoc: %d" % [summary.get("threat", 0.0), summary.get("night", 1)]
	menu_button.pressed.connect(func(): back_to_menu.emit())
