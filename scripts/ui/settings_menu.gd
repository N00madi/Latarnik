extends Control
class_name SettingsMenu

signal apply_settings(data: Dictionary)
signal back

@onready var difficulty_option: OptionButton = %DifficultyOption
@onready var slot_option: OptionButton = %SlotOption
@onready var sensitivity_slider: HSlider = %SensitivitySlider
@onready var master_slider: HSlider = %MasterSlider
@onready var threat_slider: HSlider = %ThreatSlider
@onready var apply_button: Button = %ApplyButton
@onready var back_button: Button = %BackButton

var data: Dictionary = {
	"difficultyProfile": "standard",
	"saveSlot": 1,
	"settings": {
		"mouseSensitivity": 1.0,
		"volumeMaster": 0.8,
		"volumeThreat": 0.8,
		"language": "PL"
	}
}

func setup(d: Dictionary) -> void:
	data = d.duplicate(true)

func _ready() -> void:
	_populate()
	apply_button.pressed.connect(_on_apply)
	back_button.pressed.connect(func(): back.emit())

func _populate() -> void:
	difficulty_option.clear()
	difficulty_option.add_item("Standard", 0)
	difficulty_option.add_item("Intense", 1)
	slot_option.clear()
	slot_option.add_item("Slot 1", 1)
	slot_option.add_item("Slot 2", 2)
	slot_option.add_item("Slot 3", 3)

	var diff_id := data.get("difficultyProfile", "standard")
	difficulty_option.select(0 if diff_id == "standard" else 1)
	slot_option.select(int(data.get("saveSlot", 1)) - 1)
	var settings: Dictionary = data.get("settings", {})
	sensitivity_slider.value = float(settings.get("mouseSensitivity", 1.0))
	master_slider.value = float(settings.get("volumeMaster", 0.8))
	threat_slider.value = float(settings.get("volumeThreat", 0.8))

func _on_apply() -> void:
	data["difficultyProfile"] = "standard" if difficulty_option.get_selected_id() == 0 else "intense"
	data["saveSlot"] = slot_option.get_selected_id()
	data["settings"] = {
		"mouseSensitivity": sensitivity_slider.value,
		"volumeMaster": master_slider.value,
		"volumeThreat": threat_slider.value,
		"language": "PL"
	}
	apply_settings.emit(data)

