extends OmniLight3D
class_name DeviceLight

@export var on_color: Color = Color(0.6, 1.0, 0.6)
@export var off_color: Color = Color(0.3, 0.3, 0.3)
@export var pulse_speed: float = 3.0

var is_on: bool = true
var pulsing: bool = false

func set_on(on: bool) -> void:
	is_on = on
	_update_color()

func set_pulsing(active: bool) -> void:
	pulsing = active

func _process(delta: float) -> void:
	if pulsing and is_on:
		var intensity := 0.8 + 0.2 * sin(Time.get_ticks_msec() / (1000.0 / pulse_speed))
		light_energy = intensity

func _update_color() -> void:
	light_color = on_color if is_on else off_color
	light_energy = 1.0 if is_on else 0.2

