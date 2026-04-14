extends Control
class_name NightEnd

signal continue_to_shop
signal back_to_menu

var result: Dictionary = {}

@onready var title_label: Label = %TitleLabel
@onready var summary_label: Label = %SummaryLabel
@onready var continue_button: Button = %ContinueButton
@onready var menu_button: Button = %MenuButton

func setup(data: Dictionary) -> void:
	result = data.duplicate(true)

func _ready() -> void:
	var night := result.get("night", 1)
	var success := result.get("success", false)
	title_label.text = success ? "Noc %d ukończona" % night : "Noc %d przerwana" % night
	summary_label.text = "Threat końcowe: %.1f\nPaliwo: %.0f\nBudżet: %d (%+d)" % [
		result.get("threat", 0.0),
		result.get("fuel_left", 0.0),
		int(result.get("money", 0)),
		int(result.get("money_delta", 0))
	]
	continue_button.text = "Do sklepu"
	continue_button.pressed.connect(func(): continue_to_shop.emit())
	menu_button.pressed.connect(func(): back_to_menu.emit())

