extends Node
class_name ThreatManager

signal threat_changed(value: float)
signal threat_maxed

var max_threat: float = 10.0
var current: float = 0.0

func reset() -> void:
	current = 0.0
	emit_signal("threat_changed", current)

func add(amount: float) -> void:
	current = clamp(current + amount, 0.0, max_threat)
	emit_signal("threat_changed", current)
	if current >= max_threat:
		emit_signal("threat_maxed")

func reduce(amount: float) -> void:
	add(-amount)

