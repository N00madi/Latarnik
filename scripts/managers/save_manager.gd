extends Node
class_name SaveManager

var save_slot: int = 1

func _path_for_slot() -> String:
	return "user://save_game_slot_%d.json" % save_slot

func default_save() -> Dictionary:
	return {
		"saveSlot": 1,
		"currentNight": 1,
		"money": 120,
		"difficultyProfile": "standard",
		"purchasedUpgrades": {
			"fuelTankLevel": 1,
			"radioSpeedLevel": 1,
			"comfortLevel": 0,
			"backupFuses": 0
		},
		"settings": {
			"volumeMaster": 0.8,
			"volumeThreat": 0.8,
			"mouseSensitivity": 1.0,
			"language": "PL"
		}
	}

func load_save() -> Dictionary:
	var path := _path_for_slot()
	if not FileAccess.file_exists(path):
		return default_save()
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return default_save()
	var text := file.get_as_text()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return default_save()
	var save: Dictionary = default_save()
	save.merge(parsed, true)
	return save

func save(data: Dictionary) -> void:
	var file := FileAccess.open(_path_for_slot(), FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()

func set_slot(slot: int) -> void:
	save_slot = clamp(slot, 1, 3)

