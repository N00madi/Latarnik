extends Interactable
class_name FusePanel

@export var night_manager_path: NodePath
var night_manager: NightManager = null
@onready var indicator: DeviceLight = $Indicator
@onready var switches: Array = [
	$"Panel/Switch1", $"Panel/Switch2", $"Panel/Switch3"
]
var states := [true, true, true]

func _ready() -> void:
	if night_manager_path != NodePath():
		night_manager = get_node_or_null(night_manager_path)
	if indicator:
		indicator.set_on(true)
	_update_switches()

func use(player) -> void:
	_toggle_next()
	super.use(player)

func set_fuses_ok(ok: bool) -> void:
	if indicator:
		indicator.set_pulsing(not ok)

func set_switch_state(states: Array) -> void:
	for i in switches.size():
		if i < states.size() and switches[i] and switches[i] is Node3D:
			(switches[i] as Node3D).rotation_degrees.y = 0 if states[i] else -30

func _toggle_next() -> void:
	for i in states.size():
		states[i] = not states[i]
		break
	_update_switches()
	if night_manager:
		night_manager.fuse_manual_set(states)

func _update_switches() -> void:
	set_switch_state(states)
