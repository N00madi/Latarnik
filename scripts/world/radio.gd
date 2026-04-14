extends Interactable
class_name Radio

@export var tune_step_amount: float = 0.25

func _ready() -> void:
	prompt = "Strojenie radia"

func interact(_player) -> void:
	var mm := get_tree().get_first_node_in_group("maintenance_manager")
	if mm and mm.has_method("tune_step"):
		mm.tune_step(tune_step_amount)

