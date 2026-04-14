extends Control
class_name TutorialPanel

@onready var step_label: Label = %StepLabel
@onready var body_label: Label = %BodyLabel

func set_step(text: String, index: int, total: int) -> void:
	if step_label:
		step_label.text = "Krok %d / %d" % [index, total]
	if body_label:
		body_label.text = text
	visible = true

func hide_panel() -> void:
	visible = false

