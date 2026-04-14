extends Node
class_name MaintenanceManager

signal fuel_changed(current: float, capacity: float)
signal power_state_changed(on: bool)
signal radio_state_changed(tuned: bool)
signal fuse_state_changed(ok: bool)
signal refueled(amount: float)
signal radio_tuned
signal fuses_reset

var fuel_capacity: float = 100.0
var fuel: float = fuel_capacity
var fuel_drain_per_sec: float = 0.6
var threat_gain_no_power_per_second: float = 1.0
var radio_tune_progress: float = 1.0

var has_power: bool = true
var radio_is_tuned: bool = true
var fuses_ok: bool = true
var running: bool = false

var radio_target_freq: float = 101.0
var radio_current_freq: float = 100.0
var radio_tolerance: float = 0.6
var radio_detune_interval: float = 50.0
var radio_detune_timer: float = 50.0

var fuse_state: Array = [true, true, true]
var fuse_target: Array = [true, true, true]
var extra_fuel_mult: float = 1.0
var auto_reset_fuses: int = 0

func setup(profile: Dictionary, upgrades: Dictionary) -> void:
	fuel_capacity = 100.0 + 20.0 * (int(upgrades.get("fuelTankLevel", 1)) - 1)
	fuel = fuel_capacity
	extra_fuel_mult = profile.get("fuel_extra_multiplier", 1.0)
	fuel_drain_per_sec = 0.6 * profile.get("fuel_drain_multiplier", 1.0) * extra_fuel_mult
	threat_gain_no_power_per_second = profile.get("threat_gain_no_power_per_second", 1.0)
	radio_is_tuned = true
	radio_tune_progress = 1.0
	fuses_ok = true
	has_power = true
	running = true
	radio_detune_interval = profile.get("radio_detune_interval", radio_detune_interval)
	auto_reset_fuses = int(upgrades.get("backupFuses", 0))
	_reset_radio_target()
	_pick_fuse_target()
	emit_signal("fuel_changed", fuel, fuel_capacity)
	emit_signal("power_state_changed", has_power)
	emit_signal("radio_state_changed", radio_is_tuned)
	emit_signal("fuse_state_changed", fuses_ok)
	add_to_group("maintenance_manager")

func process_tick(delta: float, threat_manager) -> void:
	if not running:
		return
	fuel = max(0.0, fuel - fuel_drain_per_sec * delta)
	emit_signal("fuel_changed", fuel, fuel_capacity)

	if fuel <= 0.0 and has_power:
		has_power = false
		emit_signal("power_state_changed", has_power)

	if not has_power:
		if threat_manager:
			threat_manager.add(threat_gain_no_power_per_second * delta)

	radio_detune_timer -= delta
	if radio_detune_timer <= 0.0:
		detune_radio()

func refuel(amount: float = 30.0) -> void:
	if not running:
		return
	fuel = clamp(fuel + amount, 0.0, fuel_capacity)
	emit_signal("refueled", amount)
	if not has_power and fuel > 0.0:
		has_power = true
	emit_signal("fuel_changed", fuel, fuel_capacity)
	emit_signal("power_state_changed", has_power)

func trip_fuses() -> void:
	fuses_ok = false
	has_power = false
	emit_signal("fuse_state_changed", fuses_ok)
	emit_signal("power_state_changed", has_power)
	if auto_reset_fuses > 0:
		auto_reset_fuses -= 1
		reset_fuses()

func reset_fuses() -> void:
	fuses_ok = true
	if fuel > 0.0:
		has_power = true
	emit_signal("fuse_state_changed", fuses_ok)
	emit_signal("power_state_changed", has_power)
	emit_signal("fuses_reset")

func detune_radio() -> void:
	radio_is_tuned = false
	radio_tune_progress = 0.0
	radio_detune_timer = radio_detune_interval
	_reset_radio_target()
	emit_signal("radio_state_changed", radio_is_tuned)

func tune_radio() -> void:
	radio_current_freq = radio_target_freq
	radio_tune_progress = 1.0
	_check_radio_tune()
	if radio_is_tuned:
		emit_signal("radio_tuned")

func stop_systems() -> void:
	running = false

func tune_step(amount: float = 0.25) -> void:
	if radio_is_tuned:
		return
	radio_tune_progress = clamp(radio_tune_progress + amount, 0.0, 1.0)
	if radio_tune_progress >= 0.999:
		tune_radio()

func radio_adjust(delta_freq: float) -> void:
	if not running:
		return
	radio_current_freq = clamp(radio_current_freq + delta_freq, radio_min_freq(), radio_max_freq())
	_check_radio_tune()

func _check_radio_tune() -> void:
	var tuned: bool = abs(radio_current_freq - radio_target_freq) <= radio_tolerance
	if tuned != radio_is_tuned:
		radio_is_tuned = tuned
		emit_signal("radio_state_changed", radio_is_tuned)

func _reset_radio_target() -> void:
	radio_target_freq = randf_range(88.0, 108.0)

func radio_min_freq() -> float:
	return 88.0

func radio_max_freq() -> float:
	return 108.0

func _pick_fuse_target() -> void:
	fuse_target = [
		randf() > 0.5,
		randf() > 0.5,
		randf() > 0.5
	]
	fuse_state = [true, true, true]
	fuses_ok = _fuses_match()

func toggle_fuse(index: int) -> void:
	if index < 0 or index >= fuse_state.size():
		return
	fuse_state[index] = not fuse_state[index]
	fuses_ok = _fuses_match()
	_update_power_state()
	emit_signal("fuse_state_changed", fuses_ok)

func _fuses_match() -> bool:
	for i in fuse_state.size():
		if fuse_state[i] != fuse_target[i]:
			return false
	return true

func _update_power_state() -> void:
	has_power = fuel > 0.0 and fuses_ok
	emit_signal("power_state_changed", has_power)
