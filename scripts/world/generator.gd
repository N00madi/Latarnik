extends Interactable
class_name Generator

@export var maintenance_path: NodePath
@export var refuel_amount: float = 35.0

var maintenance: MaintenanceManager = null
@onready var indicator: DeviceLight = $Indicator

func _ready() -> void:
	if maintenance_path != NodePath():
		maintenance = get_node_or_null(maintenance_path)
	if indicator:
		indicator.set_on(true)

func use(player) -> void:
	if maintenance:
		maintenance.refuel(refuel_amount)
	super.use(player)
