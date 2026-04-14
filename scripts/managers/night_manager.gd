extends Node3D
class_name NightManager

signal night_finished(result: Dictionary)

const DifficultyProfiles = preload("res://scripts/data/difficulty_profiles.gd")
const NightProfiles = preload("res://scripts/data/night_profiles.gd")

@onready var threat_manager: ThreatManager = $ThreatManager
@onready var anomaly_manager: AnomalyManager = $AnomalyManager
@onready var maintenance_manager: MaintenanceManager = $MaintenanceManager
@onready var economy_manager: EconomyManager = $EconomyManager
@onready var audio_manager: AudioManager = $AudioManager
@onready var player: PlayerController = get_node_or_null("Player") as PlayerController
@onready var hud: Node = $UIRoot/HUD
@onready var tutorial_panel: TutorialPanel = $UIRoot/TutorialPanel
@onready var overlay: Control = $UIRoot/Overlay
@onready var tutorial_manager: TutorialManager = $TutorialManager
@onready var window_viewport: SubViewport = $WindowViewport
@onready var window_camera: Camera3D = $WindowViewport/WindowCamera
@onready var scope_viewport: SubViewport = $ScopeViewport
@onready var scope_camera: Camera3D = $ScopeViewport/ScopeCamera

const RADIO_MINIGAME := preload("res://scenes/ui/radio_minigame.tscn")
const FUSE_MINIGAME := preload("res://scenes/ui/fuse_minigame.tscn")
const LOGBOOK := preload("res://scenes/ui/logbook.tscn")
const BRIEFING := preload("res://scenes/ui/briefing.tscn")

var current_night: int = 1
var difficulty_id: String = "standard"
var difficulty_profile: Dictionary = {}
var night_duration_seconds: float = 300.0
var time_left: float = 300.0
var running: bool = false
var settings_data: Dictionary = {}
var current_sector_id: String = ""
var radio_event_timer: float = 40.0
var fuse_event_timer: float = 60.0
var look_away_timer: float = 0.0
var look_away_tick: float = 0.0
var overlay_active: bool = false
var tutorial_active: bool = false
var night_profile: Dictionary = {}
var lightning_timer: float = 999.0
var lightning_duration: float = 0.0
var lightning_active: bool = false
var briefing_shown: bool = false
var start_money: int = 0
var radio_target_freq: float = 101.0
var paused: bool = false
var scope_ui_active: bool = false
var mouse_sensitivity: float = 1.0
@export_range(0.0, 180.0, 1.0) var scope_yaw_limit_deg: float = 80.0
@export_range(0.0, 89.0, 1.0) var scope_pitch_limit_deg: float = 50.0
var scope_yaw: float = 0.0
var scope_pitch: float = 0.0
var scope_base_transform: Transform3D = Transform3D.IDENTITY
var scope_base_basis: Basis = Basis.IDENTITY
var scope_base_origin: Vector3 = Vector3.ZERO
var scope_active_camera: Camera3D = null
var scope_base_rot_deg: Vector3 = Vector3.ZERO
var scope_home_rot_deg: Vector3 = Vector3.ZERO

func _ready() -> void:
	# Ensure we always receive mouse motion for scope look.
	set_process_input(true)
	set_process_unhandled_input(true)

func setup(data: Dictionary) -> void:
	current_night = data.get("night", 1)
	difficulty_id = data.get("difficulty_id", "standard")
	night_profile = NightProfiles.get_profile(current_night)
	night_duration_seconds = float(data.get("night_duration", night_profile.get("duration", 300.0)))
	settings_data = data.get("settings", {})
	difficulty_profile = DifficultyProfiles.get_profile(difficulty_id)
	_apply_night_profile_to_difficulty()
	time_left = night_duration_seconds

	economy_manager.apply_from_save(data.get("economy", {}))
	start_money = economy_manager.money
	maintenance_manager.setup(difficulty_profile, economy_manager.upgrades)
	radio_target_freq = maintenance_manager.radio_target_freq
	anomaly_manager.connect_systems(threat_manager, economy_manager)
	var sector_parent: Node3D = get_node_or_null("World/AnomalySpawns")
	anomaly_manager.setup(current_night, difficulty_profile, sector_parent)
	threat_manager.reset()
	_connect_device_indicators()
	_apply_settings_to_player()
	_apply_environment()
	_share_world_to_viewports()
	_setup_view_textures()
	_setup_lightning()
	_play_ambient()

	radio_event_timer = randf_range(35.0, 55.0)
	fuse_event_timer = randf_range(45.0, 70.0)
	if night_profile.get("radio_detune_interval", 0) < 900.0:
		radio_event_timer = night_profile.get("radio_detune_interval", radio_event_timer)
	if night_profile.get("fuse_event_min", 0) < 900.0:
		fuse_event_timer = randf_range(night_profile.get("fuse_event_min", fuse_event_timer), night_profile.get("fuse_event_max", fuse_event_timer))

	_setup_tutorial()

	_connect_signals()
	if hud and hud.has_method("setup"):
		hud.setup({
			"night": current_night,
			"difficulty_id": difficulty_id,
			"weather": night_profile.get("weather", "")
		})
		if hud.has_method("set_weather"):
			hud.set_weather(night_profile.get("weather", ""))

	_show_briefing()
	running = briefing_shown == false

func _connect_signals() -> void:
	if hud:
		threat_manager.threat_changed.connect(hud.set_threat)
		threat_manager.threat_changed.connect(_on_threat_audio)
		threat_manager.threat_maxed.connect(_on_threat_maxed)
		anomaly_manager.anomaly_spawned.connect(hud.show_anomaly)
		anomaly_manager.anomaly_resolved.connect(_on_anomaly_resolved)
		maintenance_manager.fuel_changed.connect(hud.set_fuel)
		maintenance_manager.power_state_changed.connect(hud.set_power)
		maintenance_manager.radio_state_changed.connect(hud.set_radio)
		maintenance_manager.fuse_state_changed.connect(hud.set_fuses)
		if hud.has_signal("report_pressed"):
			hud.report_pressed.connect(_on_report_pressed)
		if hud.has_signal("refuel_pressed"):
			hud.refuel_pressed.connect(_on_refuel_pressed)
		if hud.has_signal("reset_fuses_pressed"):
			hud.reset_fuses_pressed.connect(_on_reset_fuses)
		if hud.has_signal("tune_radio_pressed"):
			hud.tune_radio_pressed.connect(_on_tune_radio_pressed)
		if hud.has_signal("pause_pressed"):
			hud.pause_pressed.connect(_on_pause_pressed)
		if hud.has_signal("logbook_pressed"):
			hud.logbook_pressed.connect(_on_logbook_pressed)
		if hud.has_signal("scope_pressed"):
			hud.scope_pressed.connect(_on_scope_button_pressed)

	if player:
		if player.has_signal("interact_prompt"):
			player.interact_prompt.connect(_on_interact_prompt)
		if player.has_signal("interaction_cleared"):
			player.interaction_cleared.connect(_on_interaction_clear)
		if player.has_signal("scope_changed"):
			player.scope_changed.connect(_on_scope_changed)

	if maintenance_manager:
		maintenance_manager.fuel_changed.connect(_on_fuel_changed)
		maintenance_manager.radio_state_changed.connect(_on_radio_state_changed)
		maintenance_manager.fuse_state_changed.connect(_on_fuse_state_changed)
		maintenance_manager.radio_tuned.connect(func():
			if audio_manager:
				audio_manager.play_click()
		)

func _on_fuel_changed(current: float, capacity: float) -> void:
	if hud and hud.has_method("set_fuel"):
		hud.set_fuel(current, capacity)
	var gen: Node = get_node_or_null("World/Generator/Indicator")
	if gen:
		_set_indicator_on(gen, current > 0.0)
	if audio_manager and current > 0.0:
		audio_manager.play_device()

func _process(delta: float) -> void:
	if not running:
		return

	time_left = max(0.0, time_left - delta)
	maintenance_manager.process_tick(delta, threat_manager)
	anomaly_manager.update_tick(delta)
	_update_look_away(delta)
	_update_events(delta)
	_update_sector_focus()
	_tick_tutorial(delta)

	if hud and hud.has_method("set_timer"):
		hud.set_timer(time_left, night_duration_seconds)

	if time_left <= 0.0:
		_finish_night(true)

func _on_report_pressed() -> void:
	var view := _camera_state()
	var success := anomaly_manager.report_active(
		view.transform,
		view.fov,
		view.scoped or view.at_scope,
		view.at_scope
	)
	if hud and hud.has_method("notify_report_result"):
		hud.notify_report_result(success)
	if tutorial_active and tutorial_manager:
		tutorial_manager.notify_report(success)

func _on_refuel_pressed() -> void:
	maintenance_manager.refuel()
	if audio_manager:
		audio_manager.play_device()

func _on_reset_fuses() -> void:
	maintenance_manager.reset_fuses()

func _on_tune_radio_pressed() -> void:
	maintenance_manager.tune_radio()

func _on_pause_pressed() -> void:
	if hud and hud.has_method("toggle_pause"):
		hud.toggle_pause()
		_toggle_mouse_for_pause()
	paused = get_tree().paused

func _on_scope_button_pressed() -> void:
	print("[NightManager] scope button pressed, current scope_ui_active=", scope_ui_active)
	# Use PlayerController as the single "scope toggle" source so that
	# keyboard/mouse and HUD button stay in sync.
	if player and player.has_method("_toggle_scope"):
		player._toggle_scope()
		return
	_toggle_scope_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_pause_pressed()
		return
	if get_tree().paused:
		return
	if scope_ui_active:
		if event is InputEventMouseButton and event.pressed:
			var btn := event as InputEventMouseButton
			if btn.button_index == MOUSE_BUTTON_LEFT:
				# LMB: mark/report anomaly while in scope.
				_on_report_pressed()
				get_viewport().set_input_as_handled()
				return
		if event is InputEventMouseMotion:
			_rotate_scope_view(event.relative)
			return
	if event.is_action_pressed("report"):
		_on_report_pressed()

func _input(event: InputEvent) -> void:
	# Intentionally left empty. Scope input is handled in _unhandled_input
	# to avoid double-processing events.
	pass

func _on_anomaly_resolved(info: Dictionary, success: bool) -> void:
	if hud and hud.has_method("clear_anomaly"):
		hud.clear_anomaly()

func _on_threat_maxed() -> void:
	_finish_night(false)

func _on_threat_audio(value: float) -> void:
	if audio_manager:
		audio_manager.notify_threat(value)

func _finish_night(success: bool) -> void:
	if not running:
		return
	running = false
	maintenance_manager.stop_systems()
	if audio_manager:
		audio_manager.stop_ambience()
	var result: Dictionary = {
		"success": success,
		"night": current_night,
		"next_night": current_night + 1 if success else current_night,
		"economy_state": economy_manager.serialize(),
		"threat": threat_manager.current,
		"fuel_left": maintenance_manager.fuel,
		"difficulty_id": difficulty_id,
		"money": economy_manager.money,
		"money_delta": economy_manager.money - start_money
	}
	night_finished.emit(result)

func _camera_state() -> Dictionary:
	if scope_ui_active and scope_camera:
		return {
			"transform": scope_camera.global_transform,
			"fov": scope_camera.fov,
			"scoped": true,
			"at_scope": true,
			"camera": scope_camera
		}
	if window_camera:
		return {
			"transform": window_camera.global_transform,
			"fov": window_camera.fov,
			"scoped": false,
			"at_scope": false,
			"camera": window_camera
		}
	if player:
		return {
			"transform": player.get_camera_transform(),
			"fov": player.get_camera_fov(),
			"scoped": player.is_scoping(),
			"at_scope": player.is_in_scope_station(),
			"camera": player.get_camera()
		}
	return {
		"transform": Transform3D.IDENTITY,
		"fov": 75.0,
		"scoped": false,
		"at_scope": false,
		"camera": null
	}

func _apply_settings_to_player() -> void:
	var settings: Dictionary = settings_data.get("settings", {})
	mouse_sensitivity = float(settings.get("mouseSensitivity", 1.0))
	if player and player.has_method("set_mouse_sensitivity"):
		player.set_mouse_sensitivity(mouse_sensitivity)
	if settings_data.has("difficultyProfile"):
		difficulty_id = settings_data.get("difficultyProfile", difficulty_id)

func _setup_tutorial() -> void:
	tutorial_active = (current_night == 1 and tutorial_manager != null)
	if not tutorial_active:
		return
	tutorial_manager.start(true)
	tutorial_manager.step_changed.connect(_on_tutorial_step)
	tutorial_manager.tutorial_completed.connect(_on_tutorial_done)
	maintenance_manager.refueled.connect(func(amount): tutorial_manager.notify_refuel())
	maintenance_manager.radio_tuned.connect(func(): tutorial_manager.notify_radio_tuned())
	maintenance_manager.fuses_reset.connect(func(): tutorial_manager.notify_fuses_reset())
	anomaly_manager.anomaly_resolved.connect(func(info, success): tutorial_manager.notify_report(success))
	if tutorial_panel:
		tutorial_panel.visible = true

func _update_events(delta: float) -> void:
	radio_event_timer -= delta
	fuse_event_timer -= delta
	if radio_event_timer <= 0.0:
		maintenance_manager.detune_radio()
		if hud and hud.has_method("notify_status"):
			hud.notify_status("Radio traci sygnał")
		if audio_manager:
			audio_manager.play_device()
		radio_event_timer = randf_range(30.0, 55.0)
	if fuse_event_timer <= 0.0:
		maintenance_manager.trip_fuses()
		if hud and hud.has_method("notify_status"):
			hud.notify_status("Bezpieczniki wybite")
		if audio_manager:
			audio_manager.play_device()
		fuse_event_timer = randf_range(50.0, 80.0)
	_update_lightning(delta)

func _update_look_away(delta: float) -> void:
	if not anomaly_manager.is_active():
		look_away_timer = 0.0
		look_away_tick = 0.0
		return
	var view := _camera_state()
	var visible := anomaly_manager.is_visible_from(view.transform, view.fov, view.scoped or view.at_scope, view.at_scope)
	if visible:
		look_away_timer = 0.0
		look_away_tick = 0.0
		return
	look_away_timer += delta
	var comfort: int = int(economy_manager.upgrades.get("comfortLevel", 0))
	var grace: float = difficulty_profile.get("look_away_grace", 8.0) + float(comfort)
	if look_away_timer < grace:
		return
	look_away_tick += delta
	if look_away_tick >= 1.0:
		var comfort_mult := 1.0 / (1.0 + 0.2 * comfort)
		threat_manager.add(difficulty_profile.get("look_away_threat_tick", 0.4) * comfort_mult)
		look_away_tick = 0.0

func _update_sector_focus() -> void:
	var sector_parent: Node3D = get_node_or_null("World/SectorAnchors")
	if sector_parent == null:
		return
	var view := _camera_state()
	var cam: Camera3D = view.camera
	if cam == null:
		return
	var best_dot: float = 0.0
	var best_id: String = ""
	for child in sector_parent.get_children():
		if child is Node3D:
			var dir: Vector3 = (child.global_transform.origin - cam.global_transform.origin).normalized()
			var forward: Vector3 = -cam.global_transform.basis.z
			var dot: float = dir.dot(forward)
			if dot > 0.6 and dot > best_dot:
				best_dot = dot
				best_id = child.name
	if best_id != current_sector_id:
		current_sector_id = best_id
		if hud and hud.has_method("set_sector"):
			hud.set_sector(current_sector_id)

func _on_interact_prompt(text: String) -> void:
	if hud and hud.has_method("set_prompt"):
		hud.set_prompt(text)

func _on_interaction_clear() -> void:
	if hud and hud.has_method("set_prompt"):
		hud.set_prompt("")

func _on_scope_changed(active: bool) -> void:
	_set_scope_ui_active(active)

func _on_radio_state_changed(tuned: bool) -> void:
	if hud and hud.has_method("set_radio"):
		hud.set_radio(tuned)
	var radio: Node = get_node_or_null("World/Radio/Indicator")
	if radio:
		_set_indicator_pulse(radio, not tuned)
	if audio_manager:
		audio_manager.play_device()

func _on_fuse_state_changed(ok: bool) -> void:
	if hud and hud.has_method("set_fuses"):
		hud.set_fuses(ok)
	var fuse: Node = get_node_or_null("World/FuseBox/Indicator")
	if fuse:
		_set_indicator_pulse(fuse, not ok)
	if audio_manager:
		audio_manager.play_device()

func _connect_device_indicators() -> void:
	var gen: Node = get_node_or_null("World/Generator/Indicator")
	if gen and maintenance_manager:
		maintenance_manager.fuel_changed.connect(func(cur, cap): _set_indicator_on(gen, cur > 0.0))
	var radio: Node = get_node_or_null("World/Radio/Indicator")
	if radio and maintenance_manager:
		maintenance_manager.radio_state_changed.connect(func(tuned): _set_indicator_pulse(radio, not tuned))
	var fuse: Node = get_node_or_null("World/FuseBox/Indicator")
	if fuse and maintenance_manager:
		maintenance_manager.fuse_state_changed.connect(func(ok): _set_indicator_pulse(fuse, not ok))

	var dial := get_node_or_null("World/Radio/Dial")
	if dial and dial is Node3D:
		_update_radio_dial_visual(dial, maintenance_manager.radio_current_freq)

	var fpanel := get_node_or_null("World/FuseBox")
	if fpanel and fpanel.has_method("set_switch_state"):
		fpanel.set_switch_state(maintenance_manager.fuse_state)

func _set_indicator_on(light: Node, on: bool) -> void:
	if light.has_method("set_on"):
		light.set_on(on)

func _set_indicator_pulse(light: Node, pulsing: bool) -> void:
	if light.has_method("set_pulsing"):
		light.set_pulsing(pulsing)
	if light.has_method("set_on"):
		light.set_on(true)

func _apply_night_profile_to_difficulty() -> void:
	if night_profile.is_empty():
		return
	var anomaly_mult: float = night_profile.get("anomaly_mult", 1.0)
	difficulty_profile["min_anomaly_interval"] = difficulty_profile.get("min_anomaly_interval", 15.0) * anomaly_mult
	difficulty_profile["max_anomaly_interval"] = difficulty_profile.get("max_anomaly_interval", 28.0) * anomaly_mult
	difficulty_profile["fuel_drain_multiplier"] = difficulty_profile.get("fuel_drain_multiplier", 1.0) * night_profile.get("fuel_mult", 1.0)
	difficulty_profile["fuel_extra_multiplier"] = night_profile.get("fuel_mult", 1.0)
	difficulty_profile["radio_detune_interval"] = night_profile.get("radio_detune_interval", 50.0)

func radio_manual_tune(freq: float) -> void:
	if maintenance_manager == null:
		return
	maintenance_manager.radio_adjust(freq - maintenance_manager.radio_current_freq)
	var dial := get_node_or_null("World/Radio/Dial")
	if dial and dial is Node3D:
		_update_radio_dial_visual(dial, maintenance_manager.radio_current_freq)

func fuse_manual_set(states: Array) -> void:
	if maintenance_manager == null:
		return
	if states.size() >= 3:
		for i in min(states.size(), maintenance_manager.fuse_state.size()):
			maintenance_manager.fuse_state[i] = states[i]
		maintenance_manager.fuses_ok = maintenance_manager._fuses_match()
		maintenance_manager._update_power_state()
		maintenance_manager.emit_signal("fuse_state_changed", maintenance_manager.fuses_ok)

func _update_radio_dial_visual(dial: Node3D, freq: float) -> void:
	var t: float = (freq - maintenance_manager.radio_min_freq()) / (maintenance_manager.radio_max_freq() - maintenance_manager.radio_min_freq())
	dial.rotation_degrees.y = lerp(-45.0, 45.0, clamp(t, 0.0, 1.0))

func _apply_environment() -> void:
	var env_node: WorldEnvironment = get_node_or_null("Env")
	if env_node == null or env_node.environment == null:
		return
	var env: Environment = env_node.environment
	env.ambient_light_energy = night_profile.get("ambient_energy", 1.0)
	env.fog_enabled = true
	env.fog_density = night_profile.get("fog_density", 0.0)

func _play_ambient() -> void:
	if audio_manager == null:
		return
	var is_storm := current_night >= 4
	audio_manager.play_ambience(is_storm)

func _setup_lightning() -> void:
	lightning_timer = randf_range(
		night_profile.get("lightning_min", 999.0),
		night_profile.get("lightning_max", 999.0)
	)
	lightning_duration = 0.0
	lightning_active = false

func _update_lightning(delta: float) -> void:
	if lightning_timer >= 900.0:
		return
	lightning_timer -= delta
	if lightning_timer <= 0.0 and not lightning_active:
		_trigger_lightning()
	if lightning_active:
		lightning_duration -= delta
		if lightning_duration <= 0.0:
			_end_lightning()

func _trigger_lightning() -> void:
	lightning_active = true
	lightning_duration = 1.4
	var env_node: WorldEnvironment = get_node_or_null("Env")
	if env_node and env_node.environment:
		env_node.environment.ambient_light_energy = night_profile.get("ambient_energy", 1.0) * 2.5
	if hud and hud.has_method("notify_status"):
		hud.notify_status("Błyskawica rozświetla horyzont!")
	lightning_timer = randf_range(
		night_profile.get("lightning_min", 20.0),
		night_profile.get("lightning_max", 30.0)
	)

func _end_lightning() -> void:
	lightning_active = false
	var env_node: WorldEnvironment = get_node_or_null("Env")
	if env_node and env_node.environment:
		env_node.environment.ambient_light_energy = night_profile.get("ambient_energy", 1.0)

func open_radio_minigame() -> void:
	var ui := RADIO_MINIGAME.instantiate()
	if ui and economy_manager:
		if ui.has_variable("tolerance_override"):
			var level := int(economy_manager.upgrades.get("radioSpeedLevel", 1))
			ui.tolerance_override = max(0.025, 0.06 - 0.01 * (level - 1))
	_show_overlay(ui, true)

func _on_radio_finished(success: bool) -> void:
	_clear_overlay()
	if success:
		maintenance_manager.tune_radio()
		if hud and hud.has_method("notify_status"):
			hud.notify_status("Radio zestrojone")

func open_fuse_minigame() -> void:
	_show_overlay(FUSE_MINIGAME.instantiate(), true)

func _on_fuse_finished(success: bool) -> void:
	_clear_overlay()
	if success:
		maintenance_manager.reset_fuses()
		if hud and hud.has_method("notify_status"):
			hud.notify_status("Zasilanie przywrócone")

func _on_logbook_pressed() -> void:
	var ui := LOGBOOK.instantiate()
	if ui and ui.has_method("setup"):
		ui.setup({"night": current_night})
	_show_overlay(ui, true)
	if ui and ui.has_signal("close_requested"):
		ui.close_requested.connect(func(): _clear_overlay())
	if tutorial_active and tutorial_manager:
		tutorial_manager.notify_logbook()

func _show_overlay(ui: Control, lock_player: bool) -> void:
	if overlay == null or ui == null:
		return
	for child in overlay.get_children():
		child.queue_free()
	overlay.add_child(ui)
	overlay.visible = true
	overlay_active = true
	if hud:
		hud.visible = false
	if player:
		player.set_input_enabled(not lock_player)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _clear_overlay() -> void:
	if overlay == null:
		return
	for child in overlay.get_children():
		child.queue_free()
	overlay.visible = false
	overlay_active = false
	if hud:
		hud.visible = true
	if player:
		player.set_input_enabled(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if scope_ui_active else Input.MOUSE_MODE_VISIBLE)

func _toggle_mouse_for_pause() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _share_world_to_viewports() -> void:
	if window_viewport:
		window_viewport.world_3d = get_viewport().world_3d
	if scope_viewport:
		scope_viewport.world_3d = get_viewport().world_3d

func _setup_view_textures() -> void:
	if hud:
		if hud.has_method("set_window_texture") and window_viewport:
			hud.set_window_texture(window_viewport.get_texture())
		if hud.has_method("set_scope_texture") and scope_viewport:
			hud.set_scope_texture(scope_viewport.get_texture())

func _rotate_scope_view(relative: Vector2) -> void:
	var cam: Camera3D = scope_active_camera
	if cam == null:
		return
	var sens := mouse_sensitivity
	var dyaw_deg := -relative.x * sens * 0.1
	var dpitch_deg := -relative.y * sens * 0.1
	# Limits are in degrees PER SIDE (e.g. 80° means ±80° total range of 160°).
	var yaw_limit: float = max(0.0, scope_yaw_limit_deg)
	var pitch_limit: float = max(0.0, scope_pitch_limit_deg)
	var new_yaw = scope_yaw + dyaw_deg
	var new_pitch = scope_pitch + dpitch_deg
	var old_yaw = scope_yaw
	var old_pitch = scope_pitch
	scope_yaw = clamp(new_yaw, -yaw_limit, yaw_limit)
	scope_pitch = clamp(new_pitch, -pitch_limit, pitch_limit)
	# Apply rotation: rotation_degrees is (pitch_x, yaw_y, roll_z)
	cam.rotation_degrees = scope_base_rot_deg + Vector3(scope_pitch, scope_yaw, 0.0)
	# Debug: print if we hit the limit or every 10th frame
	if abs(new_yaw - scope_yaw) > 0.01 or abs(new_pitch - scope_pitch) > 0.01:
		print("[NightManager] CLAMPED! yaw: %.1f->%.1f (limit=±%.1f), pitch: %.1f->%.1f (limit=±%.1f)" % [new_yaw, scope_yaw, yaw_limit, new_pitch, scope_pitch, pitch_limit])

func _set_scope_ui_active(active: bool) -> void:
	if scope_ui_active == active:
		return
	scope_ui_active = active
	if hud and hud.has_method("set_scope_overlay"):
		hud.set_scope_overlay(scope_ui_active)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if scope_ui_active else Input.MOUSE_MODE_VISIBLE)
	if scope_ui_active:
		scope_active_camera = scope_camera
		if scope_active_camera:
			# Initialize home rotation if not set yet (camera might not be ready in _ready).
			# Check if home_rot is uninitialized (using length check since Vector3.ZERO might not match exactly)
			# Also re-read it every time to ensure it matches the camera's current state after look_at()
			scope_home_rot_deg = scope_active_camera.rotation_degrees
			if scope_home_rot_deg.length_squared() < 0.0001:
				print("[NightManager] WARNING: scope_home_rot_deg is near zero! Camera may not be initialized.")
			# Always clamp relative to the same "home" orientation so the player
			# can't exceed limits by leaving/entering scope.
			scope_base_rot_deg = scope_home_rot_deg
			scope_active_camera.rotation_degrees = scope_base_rot_deg
			scope_base_transform = scope_active_camera.global_transform
			scope_base_basis = scope_active_camera.global_transform.basis
			scope_base_origin = scope_active_camera.global_transform.origin
			scope_yaw = 0.0
			scope_pitch = 0.0
			scope_active_camera.current = true
			print("[NightManager] Scope activated: home_rot=%s, base_rot=%s, yaw_limit=±%.1f, pitch_limit=±%.1f, current_cam_rot=%s, scope_yaw=%.1f, scope_pitch=%.1f" % [scope_home_rot_deg, scope_base_rot_deg, scope_yaw_limit_deg, scope_pitch_limit_deg, scope_active_camera.rotation_degrees, scope_yaw, scope_pitch])
		if hud and hud.has_method("set_scope_texture") and scope_viewport:
			hud.set_scope_texture(scope_viewport.get_texture())
	else:
		if scope_active_camera:
			scope_active_camera.current = false
			# Reset to center when leaving scope for consistency.
			scope_active_camera.rotation_degrees = scope_home_rot_deg
		if hud and hud.has_method("set_scope_texture") and scope_viewport:
			hud.set_scope_texture(scope_viewport.get_texture())
		scope_active_camera = null
	print("[NightManager] _set_scope_ui_active -> scope_ui_active=", scope_ui_active, " mouse_mode=", Input.get_mouse_mode())
	if tutorial_active and tutorial_manager and scope_ui_active:
		tutorial_manager.notify_scope()

func _toggle_scope_ui() -> void:
	_set_scope_ui_active(not scope_ui_active)

func _show_briefing() -> void:
	if BRIEFING == null:
		running = true
		return
	var ui := BRIEFING.instantiate()
	if ui and ui.has_method("setup"):
		ui.setup({
			"night": current_night,
			"weather": night_profile.get("weather", ""),
			"briefing": night_profile.get("briefing", "")
		})
	_show_overlay(ui, true)
	briefing_shown = true
	if ui and ui.has_signal("finished"):
		ui.finished.connect(_on_briefing_done)

func _on_briefing_done() -> void:
	_clear_overlay()
	briefing_shown = false
	running = true
	if audio_manager:
		audio_manager.play_ambience(current_night >= 4)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _tick_tutorial(delta: float) -> void:
	if not tutorial_active or tutorial_manager == null:
		return
	if scope_ui_active:
		tutorial_manager.notify_scope()

func _on_tutorial_step(text: String) -> void:
	if hud and hud.has_method("set_prompt"):
		hud.set_prompt(text)
	if tutorial_panel and tutorial_active:
		tutorial_panel.set_step(text, tutorial_manager.current_index + 1, tutorial_manager.steps.size())

func _on_tutorial_done() -> void:
	if hud and hud.has_method("set_prompt"):
		hud.set_prompt("")
	if tutorial_panel:
		tutorial_panel.hide_panel()
