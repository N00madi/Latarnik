extends Control
class_name FuseMinigame

signal finished(success: bool)

const FUSE_COUNT := 4

@onready var status_label: Label = %StatusLabel
@onready var grid: GridContainer = %Grid
@onready var exit_button: Button = %ExitButton

var target_pattern: Array = []
var toggles: Array = []

func _ready() -> void:
	_generate_pattern()
	_build_buttons()
	_update_status()
	exit_button.pressed.connect(func(): _close(false))

func _generate_pattern() -> void:
	target_pattern.clear()
	for i in FUSE_COUNT:
		target_pattern.append(randi_range(0, 1) == 1)

func _build_buttons() -> void:
	grid.columns = 2
	for child in grid.get_children():
		child.queue_free()
	toggles.clear()
	for i in FUSE_COUNT:
		var btn := Button.new()
		btn.toggle_mode = true
		btn.text = "OFF"
		btn.pressed.connect(func(b = btn): _toggle(b))
		grid.add_child(btn)
		toggles.append(btn)

func _toggle(btn: Button) -> void:
	btn.text = "ON" if btn.button_pressed else "OFF"
	_check_pattern()

func _check_pattern() -> void:
	var ok := true
	for i in FUSE_COUNT:
		var desired: bool = target_pattern[i]
		var current: bool = toggles[i].button_pressed
		if desired != current:
			ok = false
			break
	if ok:
		status_label.text = "Schemat przywrócony"
		await get_tree().create_timer(0.25).timeout
		_close(true)
	else:
		_update_status()

func _update_status() -> void:
	status_label.text = "Ustaw schemat (%d ON)" % target_pattern.count(true)

func _close(success: bool) -> void:
	finished.emit(success)
	queue_free()
