extends Area3D
class_name Interactable

@export var prompt: String = "Interakcja"

signal interacted(player)

func use(player) -> void:
	interacted.emit(player)

func get_prompt() -> String:
	return prompt

