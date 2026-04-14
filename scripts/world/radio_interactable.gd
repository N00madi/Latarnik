extends Node3D

var maintenance_manager: MaintenanceManager = null
var player_ref = null

func set_maintenance_manager(mgr: MaintenanceManager) -> void:
	maintenance_manager = mgr

func interact(player) -> void:
	player_ref = player
	if player_ref and player_ref.has_method("start_radio_tuning"):
		player_ref.start_radio_tuning(self)

func adjust(delta_freq: float) -> void:
	if maintenance_manager:
		maintenance_manager.radio_adjust(delta_freq)

