extends Node3D

@export var fuel_amount: float = 30.0
var maintenance_manager: MaintenanceManager = null

func set_maintenance_manager(mgr: MaintenanceManager) -> void:
	maintenance_manager = mgr

func interact(_player) -> void:
	if maintenance_manager:
		maintenance_manager.refuel(fuel_amount)

