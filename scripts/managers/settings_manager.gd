extends Node
class_name SettingsManager

signal settings_changed

var difficulty_id: String = "standard"
var mouse_sensitivity: float = 1.0
var volume_master: float = 0.8
var volume_threat: float = 0.8
var language: String = "PL"
var save_slot: int = 1

func apply_from_save(save_data: Dictionary) -> void:
	difficulty_id = save_data.get("difficultyProfile", difficulty_id)
	save_slot = int(save_data.get("saveSlot", save_slot))
	var settings: Dictionary = save_data.get("settings", {})
	mouse_sensitivity = float(settings.get("mouseSensitivity", mouse_sensitivity))
	volume_master = float(settings.get("volumeMaster", volume_master))
	volume_threat = float(settings.get("volumeThreat", volume_threat))
	language = String(settings.get("language", language))
	emit_signal("settings_changed")

func serialize() -> Dictionary:
	return {
		"difficultyProfile": difficulty_id,
		"saveSlot": save_slot,
		"settings": {
			"mouseSensitivity": mouse_sensitivity,
			"volumeMaster": volume_master,
			"volumeThreat": volume_threat,
			"language": language
		}
	}

func apply_from_ui(data: Dictionary) -> void:
	difficulty_id = String(data.get("difficultyProfile", difficulty_id))
	mouse_sensitivity = float(data.get("mouseSensitivity", mouse_sensitivity))
	volume_master = float(data.get("volumeMaster", volume_master))
	volume_threat = float(data.get("volumeThreat", volume_threat))
	save_slot = clamp(int(data.get("saveSlot", save_slot)), 1, 3)
	emit_signal("settings_changed")

