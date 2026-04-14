extends Control
class_name RadioMinigame

signal finished(success: bool)

@onready var slider: HSlider = %FreqSlider
@onready var status_label: Label = %StatusLabel
@onready var exit_button: Button = %ExitButton

var target: float = 0.5
var tolerance: float = 0.06
var locked: bool = false
var tolerance_override: float = -1.0

func _ready() -> void:
	target = randf()
	slider.value = randf()
	if tolerance_override > 0:
		tolerance = tolerance_override
	_update_status()
	slider.value_changed.connect(_on_value_changed)
	exit_button.pressed.connect(func(): _close(false))

func _on_value_changed(value: float) -> void:
	if locked:
		return
	_update_status()
	if abs(value - target) <= tolerance:
		status_label.text = "LOCK"
		locked = true
		await get_tree().create_timer(0.3).timeout
		_close(true)

func _update_status() -> void:
	var diff: float = abs(slider.value - target)
	status_label.text = "Odchyłka: %.2f" % diff

func _close(success: bool) -> void:
	finished.emit(success)
	queue_free()
