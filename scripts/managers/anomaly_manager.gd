extends Node
class_name AnomalyManager

signal anomaly_spawned(info: Dictionary)
signal anomaly_resolved(info: Dictionary, success: bool)
signal deck_recycled

const AnomaliesData = preload("res://scripts/data/anomalies_data.gd")

var deck: Array = []
var discard: Array = []
var active_anomaly: Dictionary = {}
var active_instance: Node3D = null
var sector_parent: Node3D = null
var difficulty_profile: Dictionary = {}
var threat_manager: ThreatManager = null
var economy_manager: EconomyManager = null
var time_until_next: float = 10.0
var spin_speed: float = 0.0
var current_night: int = 1
var extra_instances: Array = []

func connect_systems(threat, economy) -> void:
	threat_manager = threat
	economy_manager = economy

func setup(night: int, profile: Dictionary, sector_anchor: Node3D) -> void:
	current_night = night
	difficulty_profile = profile
	sector_parent = sector_anchor
	deck = AnomaliesData.shuffle(AnomaliesData.for_night(night))
	discard.clear()
	active_anomaly.clear()
	_clear_active_instance()
	_schedule_next()

func update_tick(delta: float) -> void:
	if not active_anomaly.is_empty():
		active_anomaly["time_alive"] = active_anomaly.get("time_alive", 0.0) + delta
		if active_anomaly.get("time_alive", 0.0) >= active_anomaly.get("max_duration", 15.0):
			_resolve_active(false, true)
		_animate_active(delta)
		return

	time_until_next -= delta
	if time_until_next <= 0.0:
		_spawn_next()

func report_active(camera_transform: Transform3D, fov_deg: float, scope_mode: bool, at_scope_station: bool = false) -> bool:
	if active_anomaly.is_empty():
		if threat_manager:
			threat_manager.add(difficulty_profile.get("threat_gain_per_error", 1.0))
		emit_signal("anomaly_resolved", {}, false)
		_schedule_next()
		return false

	if not is_visible_from(camera_transform, fov_deg, scope_mode, at_scope_station):
		if threat_manager:
			threat_manager.add(difficulty_profile.get("threat_gain_per_error", 1.0))
		emit_signal("anomaly_resolved", active_anomaly, false)
		_schedule_next()
		return false

	_resolve_active(true, false)
	return true

func _spawn_next() -> void:
	if deck.is_empty():
		_rebuild_deck()
	if deck.is_empty():
		_schedule_next()
		return

	var data: Dictionary = deck.pop_front()
	active_anomaly = data.duplicate(true)
	active_anomaly["time_alive"] = 0.0
	spin_speed = randf_range(0.2, 1.0)
	_spawn_placeholder_mesh(active_anomaly)
	emit_signal("anomaly_spawned", active_anomaly)

func _resolve_active(success: bool, timed_out: bool) -> void:
	var info := active_anomaly.duplicate(true)
	if not info.is_empty():
		discard.append(info)

	if active_instance:
		active_instance.queue_free()
		active_instance = null

	if success:
		if threat_manager:
			threat_manager.reduce(difficulty_profile.get("threat_decay_on_success", 1.0))
		if economy_manager:
			var reward := int(info.get("reward", 20) * (1.0 + 0.05 * (current_night - 1)))
			economy_manager.add_money(reward)
	else:
		if threat_manager:
			threat_manager.add(info.get("threat_fail", difficulty_profile.get("threat_gain_per_error", 1.0)))
		if economy_manager:
			var penalty := int(info.get("penalty", 0))
			if penalty > 0:
				economy_manager.add_money(-penalty)

	active_anomaly.clear()
	_schedule_next()
	emit_signal("anomaly_resolved", info, success and not timed_out)

func _schedule_next() -> void:
	time_until_next = randf_range(
		difficulty_profile.get("min_anomaly_interval", 15.0),
		difficulty_profile.get("max_anomaly_interval", 28.0)
	)

func _rebuild_deck() -> void:
	var reusable := discard.filter(func(a): return not a.get("one_time", false))
	deck = AnomaliesData.shuffle(reusable)
	discard.clear()
	if not deck.is_empty():
		emit_signal("deck_recycled")

func _spawn_placeholder_mesh(data: Dictionary) -> void:
	_clear_active_instance()
	if sector_parent == null:
		return

	var anchor := _get_anchor(data.get("spawn_id", data.get("sector_id", "")))
	var spawn_pos: Vector3
	if anchor:
		spawn_pos = anchor.global_transform.origin + Vector3(0, 1.0, 0)
	else:
		spawn_pos = Vector3.ZERO

	# Create main container for anomaly
	var container := Node3D.new()
	container.name = "Anomaly_" + data.get("id", "unknown")
	container.global_transform.origin = spawn_pos

	# Determine colors and effects based on type
	var base_color: Color
	var particle_color: Color
	match data.get("type", "passive"):
		"passive":
			base_color = Color(0.4, 0.7, 1.0)  # Niebieski
			particle_color = Color(0.3, 0.6, 1.0)
		"active":
			base_color = Color(0.9, 0.6, 0.2)  # Pomarańczowy
			particle_color = Color(1.0, 0.7, 0.3)
		"internal":
			base_color = Color(0.8, 0.2, 0.7)  # Fioletowy
			particle_color = Color(0.9, 0.3, 0.8)
		_:
			base_color = Color(0.8, 0.8, 0.8)  # Szary
			particle_color = Color(0.9, 0.9, 0.9)

	# Create main visual mesh (sphere for better visibility)
	var mesh := SphereMesh.new()
	mesh.radius = 1.5
	mesh.height = 3.0
	mesh.radial_segments = 16
	mesh.rings = 8
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = base_color
	mat.emission_enabled = true
	mat.emission = base_color
	mat.emission_energy = 3.0
	mat.disable_receive_shadows = true
	mat.disable_ambient_light = false
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color.a = 0.6
	mesh.material = mat

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = mesh
	container.add_child(mesh_instance)

	# Add pulsing point light
	var light := OmniLight3D.new()
	light.light_color = base_color
	light.light_energy = 4.0
	light.omni_range = 20.0
	light.shadow_enabled = false
	container.add_child(light)

	# Create particle system for visual effects
	var particles := GPUParticles3D.new()
	particles.emitting = true
	particles.amount = 150
	particles.lifetime = 2.5
	particles.one_shot = false
	
	# Process material for particles
	var particle_material := ParticleProcessMaterial.new()
	particle_material.direction = Vector3(0, 1, 0)
	particle_material.initial_velocity_min = 0.3
	particle_material.initial_velocity_max = 1.5
	particle_material.gravity = Vector3(0, -0.3, 0)
	particle_material.scale_min = 0.2
	particle_material.scale_max = 0.6
	particle_material.color = particle_color
	particle_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	particle_material.emission_sphere_radius = 2.5
	particles.process_material = particle_material
	
	# Draw pass for particles - create mesh for particles
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.15
	particle_mesh.height = 0.3
	particle_mesh.radial_segments = 8
	particle_mesh.rings = 4
	
	var particle_mat := StandardMaterial3D.new()
	particle_mat.albedo_color = particle_color
	particle_mat.emission_enabled = true
	particle_mat.emission = particle_color
	particle_mat.emission_energy = 3.0
	particle_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_mesh.material = particle_mat
	particles.draw_pass_1 = particle_mesh
	
	container.add_child(particles)

	# Add outer glow ring (for active anomalies)
	if data.get("type", "passive") == "active":
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 1.5
		ring_mesh.outer_radius = 2.0
		ring_mesh.radial_segments = 32
		ring_mesh.rings = 8
		
		var ring_mat := StandardMaterial3D.new()
		ring_mat.albedo_color = base_color
		ring_mat.emission_enabled = true
		ring_mat.emission = base_color
		ring_mat.emission_energy = 4.0
		ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring_mat.albedo_color.a = 0.4
		ring_mesh.material = ring_mat
		
		var ring_instance := MeshInstance3D.new()
		ring_instance.mesh = ring_mesh
		ring_instance.rotation_degrees.x = 90.0
		container.add_child(ring_instance)

	sector_parent.add_child(container)
	active_instance = container

func _clear_active_instance() -> void:
	if active_instance:
		active_instance.queue_free()
		active_instance = null
	for inst in extra_instances:
		if inst:
			inst.queue_free()
	extra_instances.clear()

func is_active() -> bool:
	return not active_anomaly.is_empty()

func get_active_position() -> Vector3:
	if active_instance:
		return active_instance.global_transform.origin
	return Vector3.ZERO

func _get_anchor(anchor_id: String) -> Node3D:
	if sector_parent == null:
		return null
	if anchor_id != "":
		var direct := sector_parent.get_node_or_null(anchor_id)
		if direct and direct is Node3D:
			return direct
	# Fallback: first child named anomalyspawn*
	for child in sector_parent.get_children():
		if child is Node3D and child.name.begins_with("anomalyspawn"):
			return child
	return null

func spawn_scene_at_anchor(anchor_id: String, scene: PackedScene) -> Node:
	if sector_parent == null or scene == null:
		return null
	var anchor := _get_anchor(anchor_id)
	if anchor == null:
		return null
	var inst := scene.instantiate()
	if inst is Node3D:
		inst.global_transform.origin = anchor.global_transform.origin
	sector_parent.add_child(inst)
	extra_instances.append(inst)
	return inst

func is_visible_from(camera_transform: Transform3D, fov_deg: float, scope_mode: bool, at_scope_station: bool = false) -> bool:
	if active_anomaly.is_empty():
		return false
	if not scope_mode and not at_scope_station:
		return false
	if at_scope_station:
		return true
	var pos := get_active_position()
	var to_anomaly := (pos - camera_transform.origin).normalized()
	var forward := -camera_transform.basis.z
	var angle := rad_to_deg(acos(clamp(forward.dot(to_anomaly), -1.0, 1.0)))
	return angle <= (fov_deg * 0.5 + 25.0)

func _animate_active(delta: float) -> void:
	if not active_instance:
		return
	
	var time_ms := Time.get_ticks_msec()
	var time_sec := time_ms / 1000.0
	
	# Rotate main container
	active_instance.rotate_y(spin_speed * delta)
	
	# Pulsing scale animation
	var pulse_speed := 2.0
	var base_scale := 0.9 + 0.15 * sin(time_sec * pulse_speed)
	active_instance.scale = Vector3.ONE * base_scale
	
	# Animate light intensity
	var light := active_instance.get_node_or_null("OmniLight3D")
	if light and light is OmniLight3D:
		var light_pulse := 3.5 + 1.5 * sin(time_sec * pulse_speed * 1.3)
		light.light_energy = light_pulse
	
	# Animate mesh emission
	var mesh_instance := active_instance.get_node_or_null("MeshInstance3D")
	if mesh_instance and mesh_instance is MeshInstance3D:
		var mesh: Mesh = mesh_instance.mesh
		if mesh and mesh.material:
			var mat := mesh.material as StandardMaterial3D
			if mat:
				var emission_pulse := 2.5 + 1.0 * sin(time_sec * pulse_speed * 0.8)
				mat.emission_energy = emission_pulse
				# Subtle color shift
				var color_shift := 0.1 * sin(time_sec * 0.5)
				mat.emission = mat.albedo_color.lerp(Color.WHITE, color_shift)
	
	# Animate ring if present (for active anomalies)
	var ring := active_instance.get_node_or_null("MeshInstance3D2")
	if ring and ring is MeshInstance3D:
		ring.rotate_y(delta * 0.5)
		var ring_scale := 1.0 + 0.2 * sin(time_sec * pulse_speed * 0.6)
		ring.scale = Vector3(ring_scale, 1.0, ring_scale)
