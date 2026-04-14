extends Interactable
class_name RadioConsole

@export var night_manager_path: NodePath
var night_manager: NightManager = null
@onready var indicator: DeviceLight = $Indicator

func _ready() -> void:
	if night_manager_path != NodePath():
		night_manager = get_node_or_null(night_manager_path)
	if indicator:
		indicator.set_on(true)

func use(player) -> void:
	if night_manager:
		night_manager.open_radio_minigame()
	super.use(player)

