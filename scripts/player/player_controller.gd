extends CharacterBody3D
class_name PlayerController

@export var move_speed: float = 4.0
@export var mouse_sensitivity: float = 0.12
@export var gravity: float = -9.8
@export var jump_velocity: float = 4.0
@export var scope_transition_time: float = 0.35

@onready var camera: Camera3D = $Camera3D
@onready var ray: RayCast3D = $Camera3D/RayCast3D

var scope_mode: bool = false
var default_fov: float = 75.0
var scope_fov: float = 35.0
var hovered_target = null
var input_enabled: bool = true
var in_scope_station: bool = false
var last_scope_anchor: Transform3D = Transform3D.IDENTITY
var camera_default_transform: Transform3D = Transform3D.IDENTITY
var scope_tween: Tween

signal interact_prompt(text: String)
signal interaction_cleared
signal scope_changed(active: bool)

func _ready() -> void:
	if camera:
		default_fov = camera.fov
		camera_default_transform = camera.transform
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED and scope_mode:
		_rotate_view(event.relative)
	if event.is_action_pressed("scope"):
		# RMB should only EXIT scope, not enter it.
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_RIGHT:
			if scope_mode:
				_toggle_scope()
			return
		_toggle_scope()
	if event.is_action_pressed("pause"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if event.is_action_pressed("interact"):
		_try_interact()

func _physics_process(delta: float) -> void:
	if not input_enabled:
		return
	velocity = Vector3.ZERO
	move_and_slide()
	_update_hover_prompt()

func _rotate_view(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity * 0.01)
	if camera:
		camera.rotate_x(-relative.y * mouse_sensitivity * 0.01)
		camera.rotation_degrees.x = clamp(camera.rotation_degrees.x, -70.0, 70.0)

func _toggle_scope() -> void:
	var prev := scope_mode
	scope_mode = not scope_mode
	if not scope_mode:
		in_scope_station = false
		if scope_tween and scope_tween.is_running():
			scope_tween.kill()
		if camera:
			camera.transform = camera_default_transform
			camera.fov = default_fov
	if camera:
		camera.fov = scope_fov if scope_mode else default_fov
	if prev != scope_mode:
		scope_changed.emit(scope_mode)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if scope_mode else Input.MOUSE_MODE_VISIBLE)

func enter_scope_station(anchor: Transform3D) -> void:
	var prev := scope_mode
	last_scope_anchor = anchor
	global_transform = anchor
	scope_mode = true
	in_scope_station = true
	if camera:
		if scope_tween and scope_tween.is_running():
			scope_tween.kill()
		# Smooth transition of camera to the station pose and zoom.
		var cam_target: Transform3D = anchor
		cam_target.origin += Vector3(0, 0.05, 0) # slight offset for eye height
		scope_tween = create_tween()
		scope_tween.tween_property(camera, "global_transform", cam_target, scope_transition_time)
		scope_tween.parallel().tween_property(camera, "fov", scope_fov, scope_transition_time)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if prev != scope_mode:
		scope_changed.emit(scope_mode)

func _try_interact() -> void:
	if ray == null:
		return
	ray.force_raycast_update()
	var target := ray.get_collider()
	if target and target.has_method("use"):
		target.use(self)

func is_scoping() -> bool:
	return scope_mode

func get_camera() -> Camera3D:
	return camera

func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = value

func get_view_dir() -> Vector3:
	if camera:
		return -camera.global_transform.basis.z
	return -global_transform.basis.z

func get_view_origin() -> Vector3:
	if camera:
		return camera.global_transform.origin
	return global_transform.origin

func get_camera_transform() -> Transform3D:
	if camera:
		return camera.global_transform
	return global_transform

func get_camera_fov() -> float:
	if camera:
		return camera.fov
	return 75.0

func is_in_scope_station() -> bool:
	return in_scope_station

func set_input_enabled(enabled: bool) -> void:
	var prev := scope_mode
	input_enabled = enabled
	if not enabled:
		scope_mode = false
		in_scope_station = false
		if scope_tween and scope_tween.is_running():
			scope_tween.kill()
		if camera:
			camera.transform = camera_default_transform
			camera.fov = default_fov
	if prev != scope_mode:
		scope_changed.emit(scope_mode)
	if not enabled:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _update_hover_prompt() -> void:
	if ray == null:
		return
	if not input_enabled:
		return
	ray.force_raycast_update()
	var target := ray.get_collider()
	if target == hovered_target:
		return
	hovered_target = target
	var text := ""
	if hovered_target and hovered_target.has_method("get_prompt"):
		text = hovered_target.get_prompt()
	elif hovered_target:
		var maybe = hovered_target.get("prompt") if hovered_target.has_method("get") else null
		if typeof(maybe) == TYPE_STRING:
			text = maybe
	if text != "":
		interact_prompt.emit(text)
	else:
		interaction_cleared.emit()
