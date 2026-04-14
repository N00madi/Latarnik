extends Interactable
class_name RadioPanel

@export var night_manager_path: NodePath
@export var min_freq: float = 88.0
@export var max_freq: float = 108.0

var night_manager: NightManager = null
@onready var dial: Node3D = $"Panel/Dial"
@onready var indicator: DeviceLight = $Indicator
var current_freq: float = 98.0
var hovering: bool = false

func _ready() -> void:
	if night_manager_path != NodePath():
		night_manager = get_node_or_null(night_manager_path)
	if indicator:
		indicator.set_on(true)
	_update_dial()

func use(player) -> void:
	# Direct mini-logic: tweak frequency; if close enough mark tuned
	_adjust_freq(0.8 if Input.is_action_pressed("tune_plus") else -0.8)
	if indicator and indicator.has_method("set_pulsing"):
		indicator.set_pulsing(true)
	super.use(player)

func set_freq(value: float) -> void:
	current_freq = clamp(value, min_freq, max_freq)
	_update_dial()

func set_tuned(tuned: bool) -> void:
	if indicator:
		indicator.set_pulsing(not tuned)

func _update_dial() -> void:
	if dial:
		var t := (current_freq - min_freq) / (max_freq - min_freq)
		dial.rotation_degrees.y = lerp(-45.0, 45.0, t)

func _adjust_freq(delta_freq: float) -> void:
	set_freq(current_freq + delta_freq)
	if night_manager:
		night_manager.radio_manual_tune(current_freq)
