extends Control
class_name HUD

signal report_pressed
signal refuel_pressed
signal reset_fuses_pressed
signal tune_radio_pressed
signal pause_pressed
signal logbook_pressed
signal scope_pressed

const SCOPE_TEX_CENTER := Vector2(0.74, 0.58)
const SCOPE_TEX_SIZE := Vector2(320.0, 320.0)
const DEBUG_LOG := true

@onready var gameplay_bg: TextureRect = %GameplayBg
@onready var scope_overlay: Control = %ScopeOverlay
@onready var scope_view: TextureRect = %ScopeView
@onready var threat_label: Label = %ThreatLabel
@onready var time_label: Label = %TimeLabel
@onready var fuel_label: Label = %FuelLabel
@onready var power_label: Label = %PowerLabel
@onready var weather_label: Label = %WeatherLabel
@onready var radio_label: Label = %RadioLabel
@onready var fuses_label: Label = %FusesLabel
@onready var anomaly_label: Label = %AnomalyLabel
@onready var prompt_label: Label = %PromptLabel
@onready var sector_label: Label = %SectorLabel
@onready var title_label: Label = %TitleLabel
@onready var info_panel: MarginContainer = %MarginContainer
@onready var report_button: Button = %ReportButton
@onready var refuel_button: Button = %RefuelButton
@onready var fuses_button: Button = %FusesButton
@onready var tune_button: Button = %TuneButton
@onready var pause_button: Button = %PauseButton
@onready var logbook_button: Button = %LogbookButton
@onready var window_view: TextureRect = %WindowView
@onready var scope_button: Button = %ScopeButton
@onready var scope_texture_button: TextureButton = %ScopeTextureButton
@onready var scope_material: ShaderMaterial = scope_texture_button.material if scope_texture_button and scope_texture_button.material is ShaderMaterial else null

func _ready() -> void:
	set_process_input(true)
	set_process_unhandled_input(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	report_button.pressed.connect(func(): report_pressed.emit())
	refuel_button.pressed.connect(func(): refuel_pressed.emit())
	fuses_button.pressed.connect(func(): reset_fuses_pressed.emit())
	tune_button.pressed.connect(func(): tune_radio_pressed.emit())
	pause_button.pressed.connect(func(): pause_pressed.emit())
	logbook_button.pressed.connect(func(): logbook_pressed.emit())
	if scope_button:
		scope_button.pressed.connect(_on_scope_pressed)
	if scope_texture_button:
		scope_texture_button.pressed.connect(_on_scope_pressed)
		scope_texture_button.mouse_entered.connect(func(): scope_texture_button.self_modulate = Color(1, 1, 1, 1))
		scope_texture_button.mouse_exited.connect(func(): scope_texture_button.self_modulate = Color(0.9, 0.9, 0.9, 1))
		_setup_scope_button_styles()
		_set_scope_outline(false)
	call_deferred("_update_scope_texture_layout")
	_update_scope_texture_layout()
	_set_overlay_viewport()
	_update_bg_layout()
	resized.connect(_on_resized)
	_debug("HUD ready vp=%s mouse_mode=%d" % [str(get_viewport_rect().size), Input.get_mouse_mode()])

func _debug(msg: String) -> void:
	if DEBUG_LOG:
		print("[HUD]", msg)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var btn := event as InputEventMouseButton
		var over_scope := scope_texture_button and scope_texture_button.visible and scope_texture_button.get_global_rect().has_point(btn.position)
		_debug("Mouse btn %d at %s over_scope=%s mouse_mode=%d" % [btn.button_index, str(btn.position), str(over_scope), Input.get_mouse_mode()])
		if over_scope and btn.button_index == MOUSE_BUTTON_LEFT:
			_debug("Scope pressed via _input fallback")
			_on_scope_pressed()
	if event is InputEventMouseMotion and scope_texture_button and scope_texture_button.visible:
		# Ensure outline follows hover even if theme hover fails.
		var over := scope_texture_button.get_global_rect().has_point(event.position)
		_set_scope_outline(over)

func _on_scope_pressed() -> void:
	_debug("Scope pressed (HUD)")
	scope_pressed.emit()

func _set_scope_outline(active: bool) -> void:
	if scope_material:
		scope_material.set_shader_parameter("outline_px", 2.0 if active else 0.0)
		scope_material.set_shader_parameter("glow_px", 12.0 if active else 0.0)
		scope_material.set_shader_parameter("glow_softness", 1.1)
		scope_material.set_shader_parameter("glow_strength", 1.0)
		scope_material.set_shader_parameter("glow_color", Color(1.0, 0.82, 0.35, 0.9))

func _on_resized() -> void:
	_set_overlay_viewport()
	_update_bg_layout()
	_update_scope_texture_layout()

func _set_overlay_viewport() -> void:
	if scope_view and scope_view.material:
		var mat := scope_view.material
		if mat is ShaderMaterial:
			mat.set_shader_parameter("viewport_size", get_viewport_rect().size)
			# enforce full vignette black mask
			mat.set_shader_parameter("radius", 0.65)
			mat.set_shader_parameter("feather", 0.08)
			mat.set_shader_parameter("vignette_alpha", 1.0)

func _update_bg_layout() -> void:
	if gameplay_bg:
		# Ensure it fills the entire viewport while keeping aspect.
		gameplay_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		gameplay_bg.offset_left = 0
		gameplay_bg.offset_top = 0
		gameplay_bg.offset_right = 0
		gameplay_bg.offset_bottom = 0
		gameplay_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED

func setup(info: Dictionary) -> void:
	title_label.text = "Noc %d — %s" % [info.get("night", 1), info.get("difficulty_id", "standard").capitalize()]
	set_weather(info.get("weather", ""))

func set_timer(time_left: float, duration: float) -> void:
	time_label.text = "Czas: %.0fs" % time_left

func set_threat(value: float, max_value: float = 10.0) -> void:
	threat_label.text = "Threat: %.1f / %.1f" % [value, max_value]

func set_fuel(current: float, capacity: float) -> void:
	fuel_label.text = "Paliwo: %.0f / %.0f" % [current, capacity]

func set_power(on: bool) -> void:
	power_label.text = "Zasilanie: %s" % ("ON" if on else "OFF")

func set_weather(text: String) -> void:
	if weather_label:
		weather_label.text = "Warunki: %s" % text

func set_radio(tuned: bool) -> void:
	radio_label.text = "Radio: %s" % ("Zestrojone" if tuned else "Szum")

func set_fuses(ok: bool) -> void:
	fuses_label.text = "Bezpieczniki: %s" % ("OK" if ok else "WYBITE")

func show_anomaly(info: Dictionary) -> void:
	anomaly_label.text = "Anomalia: %s (%s)" % [info.get("display_name", "???"), info.get("sector_id", "?")]

func clear_anomaly() -> void:
	anomaly_label.text = "Anomalia: -"

func set_sector(sector_id: String) -> void:
	sector_label.text = "Sektor: %s" % (sector_id if sector_id != "" else "-")

func notify_report_result(success: bool) -> void:
	prompt_label.text = "Zgłoszono poprawnie" if success else "Błędny raport"

func notify_status(text: String) -> void:
	prompt_label.text = text

func set_prompt(text: String) -> void:
	prompt_label.text = text

func toggle_pause() -> void:
	var paused := not get_tree().paused
	get_tree().paused = paused
	prompt_label.text = "PAUZA" if paused else ""

func set_scope_overlay(active: bool) -> void:
	if scope_overlay:
		scope_overlay.visible = active
	if scope_view:
		scope_view.visible = active
	if scope_texture_button:
		scope_texture_button.visible = not active
	if gameplay_bg:
		gameplay_bg.visible = not active
	if not active:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _setup_scope_button_styles() -> void:
	if scope_texture_button == null:
		return
	var base := StyleBoxFlat.new()
	base.bg_color = Color(1, 1, 1, 0.0)
	base.border_width_bottom = 0
	base.border_width_top = 0
	base.border_width_left = 0
	base.border_width_right = 0
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(1, 1, 1, 0.0)
	hover.border_color = Color(1, 1, 1, 0.8)
	hover.border_width_top = 3
	hover.border_width_bottom = 3
	hover.border_width_left = 3
	hover.border_width_right = 3
	hover.corner_radius_top_left = 12
	hover.corner_radius_top_right = 12
	hover.corner_radius_bottom_left = 12
	hover.corner_radius_bottom_right = 12
	scope_texture_button.add_theme_stylebox_override("normal", base)
	scope_texture_button.add_theme_stylebox_override("hover", hover)
	scope_texture_button.add_theme_stylebox_override("pressed", hover)
	scope_texture_button.add_theme_stylebox_override("focus", hover)
	scope_texture_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	scope_texture_button.disabled = false

func _update_scope_texture_layout() -> void:
	if scope_texture_button == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var center := vp * SCOPE_TEX_CENTER
	var size := SCOPE_TEX_SIZE
	scope_texture_button.anchor_left = 0.0
	scope_texture_button.anchor_right = 0.0
	scope_texture_button.anchor_top = 0.0
	scope_texture_button.anchor_bottom = 0.0
	scope_texture_button.mouse_filter = Control.MOUSE_FILTER_STOP
	scope_texture_button.focus_mode = Control.FOCUS_ALL
	var pos: Vector2 = -size * 0.5
	scope_texture_button.offset_left = center.x + pos.x
	scope_texture_button.offset_top = center.y + pos.y
	scope_texture_button.offset_right = center.x + pos.x + size.x
	scope_texture_button.offset_bottom = center.y + pos.y + size.y
	_debug("Layout scope btn center=%s size=%s vp=%s" % [str(center), str(size), str(vp)])

func set_window_texture(tex: Texture2D) -> void:
	if window_view:
		window_view.texture = tex

func set_scope_texture(tex: Texture2D) -> void:
	if scope_view:
		scope_view.texture = tex

func is_scope_active() -> bool:
	return scope_view != null and scope_view.visible
