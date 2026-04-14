extends Control
class_name Logbook

signal close_requested

const AnomaliesData = preload("res://scripts/data/anomalies_data.gd")

@onready var list_container: VBoxContainer = %ListContainer
@onready var night_label: Label = %NightLabel
@onready var close_button: Button = %CloseButton

var current_night: int = 1

func setup(data: Dictionary) -> void:
	current_night = int(data.get("night", 1))

func _ready() -> void:
	_build_list()
	close_button.pressed.connect(func(): close_requested.emit())

func _build_list() -> void:
	if night_label:
		night_label.text = "Logbook — Noc %d" % current_night
	for child in list_container.get_children():
		child.queue_free()
	var anomalies := AnomaliesData.ANOMALIES
	var type_colors := {
		"passive": Color(0.5, 0.7, 1.0),
		"active": Color(0.95, 0.65, 0.3),
		"internal": Color(0.8, 0.4, 0.8)
	}
	for entry in anomalies:
		var night_min := int(entry.get("night_min", 1))
		var night_max := int(entry.get("night_max", 5))
		if current_night < night_min or current_night > night_max:
			continue
		var row := HBoxContainer.new()
		row.custom_minimum_size = Vector2(0, 20)
		var icon := ColorRect.new()
		icon.custom_minimum_size = Vector2(12, 12)
		icon.color = type_colors.get(entry.get("type", ""), Color(0.8, 0.8, 0.8))
		var name := Label.new()
		name.text = "%s" % entry.get("display_name", entry.get("id", "???"))
		name.autowrap_mode = TextServer.AUTOWRAP_WORD
		var code := Label.new()
		code.text = "Kod: %s" % entry.get("code", entry.get("id", "")).to_upper()
		var sector := Label.new()
		sector.text = "Sektor: %s" % entry.get("sector_id", "?")
		var type_lbl := Label.new()
		type_lbl.text = entry.get("type", "").capitalize()
		type_lbl.modulate = type_colors.get(entry.get("type", ""), Color.WHITE)
		var reward := Label.new()
		reward.text = "+%d$" % int(entry.get("reward", 0))
		var penalty := Label.new()
		var pen := int(entry.get("penalty", 0))
		penalty.text = "-%d$" % pen if pen > 0 else ""
		var threat := Label.new()
		threat.text = "Threat +%.1f" % float(entry.get("threat_fail", 1.0))
		row.add_child(icon)
		row.add_child(type_lbl)
		row.add_child(name)
		row.add_child(code)
		row.add_child(sector)
		row.add_child(reward)
		row.add_child(penalty)
		row.add_child(threat)
		list_container.add_child(row)
