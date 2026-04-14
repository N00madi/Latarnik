extends Camera3D

@export var look_at_point: Vector3 = Vector3(0, 65, 0)

func _ready() -> void:
	look_at(look_at_point, Vector3.UP)









