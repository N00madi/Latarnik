@tool
extends MeshInstance3D

@export var water_color: Color = Color(0.04, 0.14, 0.24, 1.0) : set = set_water_color
@export var wave_amp: float = 0.28 : set = set_wave_amp
@export var swell_amp: float = 0.05 : set = set_swell_amp
@export var swell_freq: float = 0.4 : set = set_swell_freq
@export var swell_speed: float = 0.4 : set = set_swell_speed
@export var noise_amp: float = 0.35 : set = set_noise_amp
@export var noise_scale: float = 0.05 : set = set_noise_scale
@export var noise_speed: float = 0.8 : set = set_noise_speed
@export var noise_octaves: int = 3 : set = set_noise_octaves
@export var noise_roughness: float = 0.55 : set = set_noise_roughness
@export var specular_strength: float = 0.9 : set = set_specular_strength
@export var roughness_base: float = 0.18 : set = set_roughness_base
@export var fresnel_power: float = 3.0 : set = set_fresnel_power
@export var fresnel_strength: float = 0.35 : set = set_fresnel_strength

func _ready() -> void:
	_apply()

func set_water_color(v: Color) -> void:
	water_color = v
	_apply()

func set_wave_amp(v: float) -> void:
	wave_amp = v
	_apply()

func set_swell_amp(v: float) -> void:
	swell_amp = v
	_apply()

func set_swell_freq(v: float) -> void:
	swell_freq = v
	_apply()

func set_swell_speed(v: float) -> void:
	swell_speed = v
	_apply()

func set_noise_amp(v: float) -> void:
	noise_amp = v
	_apply()

func set_noise_scale(v: float) -> void:
	noise_scale = v
	_apply()

func set_noise_speed(v: float) -> void:
	noise_speed = v
	_apply()

func set_noise_octaves(v: int) -> void:
	noise_octaves = v
	_apply()

func set_noise_roughness(v: float) -> void:
	noise_roughness = v
	_apply()

func set_specular_strength(v: float) -> void:
	specular_strength = v
	_apply()

func set_roughness_base(v: float) -> void:
	roughness_base = v
	_apply()

func set_fresnel_power(v: float) -> void:
	fresnel_power = v
	_apply()

func set_fresnel_strength(v: float) -> void:
	fresnel_strength = v
	_apply()

func _apply() -> void:
	if not material_override:
		return
	var mat := material_override as ShaderMaterial
	if mat == null:
		return
	mat.set_shader_parameter("water_color", water_color)
	mat.set_shader_parameter("wave_amp", wave_amp)
	mat.set_shader_parameter("swell_amp", swell_amp)
	mat.set_shader_parameter("swell_freq", swell_freq)
	mat.set_shader_parameter("swell_speed", swell_speed)
	mat.set_shader_parameter("noise_amp", noise_amp)
	mat.set_shader_parameter("noise_scale", noise_scale)
	mat.set_shader_parameter("noise_speed", noise_speed)
	mat.set_shader_parameter("noise_octaves", noise_octaves)
	mat.set_shader_parameter("noise_roughness", noise_roughness)
	mat.set_shader_parameter("specular_strength", specular_strength)
	mat.set_shader_parameter("roughness_base", roughness_base)
	mat.set_shader_parameter("fresnel_power", fresnel_power)
	mat.set_shader_parameter("fresnel_strength", fresnel_strength)

