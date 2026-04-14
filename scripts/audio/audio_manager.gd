extends Node
class_name AudioManager

@export var ambient_bus: String = "Master"
@export var sfx_bus: String = "Master"

@export var ambience_idle: AudioStream
@export var ambience_storm: AudioStream
@export var threat_steps: AudioStream
@export var device_hum: AudioStream
@export var click_sfx: AudioStream

@onready var ambience_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var threat_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var device_player: AudioStreamPlayer = AudioStreamPlayer.new()
@onready var ui_player: AudioStreamPlayer = AudioStreamPlayer.new()

func _ready() -> void:
	ambience_player.bus = ambient_bus
	threat_player.bus = sfx_bus
	device_player.bus = sfx_bus
	ui_player.bus = sfx_bus
	add_child(ambience_player)
	add_child(threat_player)
	add_child(device_player)
	add_child(ui_player)

func play_ambience(storm: bool) -> void:
	if storm and ambience_storm:
		ambience_player.stream = ambience_storm
	else:
		ambience_player.stream = ambience_idle
	if ambience_player.stream:
		ambience_player.loop = true
		ambience_player.play()

func stop_ambience() -> void:
	ambience_player.stop()

func play_threat() -> void:
	if threat_steps:
		threat_player.stream = threat_steps
		threat_player.play()

func notify_threat(value: float) -> void:
	# Simple pulse when crossing mid/high thresholds
	if value >= 8.0:
		play_threat()
	elif value >= 4.0 and int(value) % 2 == 0:
		play_threat()

func play_device() -> void:
	if device_hum:
		device_player.stream = device_hum
		device_player.play()

func play_click() -> void:
	if click_sfx:
		ui_player.stream = click_sfx
		ui_player.play()

