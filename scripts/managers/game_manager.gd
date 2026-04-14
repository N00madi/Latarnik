extends Node
class_name GameManager

enum GameState { BOOT, MAIN_MENU, SETTINGS, NIGHT_INTRO, NIGHT_PLAY, NIGHT_END, SHOP, GAME_OVER }

signal state_changed(state: int)

const SaveManagerRes = preload("res://scripts/managers/save_manager.gd")
const SettingsManagerRes = preload("res://scripts/managers/settings_manager.gd")
const EconomyManagerRes = preload("res://scripts/managers/economy_manager.gd")

const MAIN_MENU_SCENE := "res://scenes/states/main_menu.tscn"
const NIGHT_INTRO_SCENE := "res://scenes/states/night_intro.tscn"
const NIGHT_SCENE := "res://scenes/states/night_scene.tscn"
const NIGHT_END_SCENE := "res://scenes/states/night_end.tscn"
const SHOP_SCENE := "res://scenes/states/shop.tscn"
const GAME_OVER_SCENE := "res://scenes/states/game_over.tscn"
const SETTINGS_SCENE := "res://scenes/states/settings_menu.tscn"

var current_state: int = GameState.BOOT
var current_scene: Node = null
var current_night: int = 1
var max_nights: int = 5
var last_result: Dictionary = {}

var save_manager: SaveManager = null
var settings_manager: SettingsManager = null
var economy_manager: EconomyManager = null
var return_state_after_settings: int = GameState.MAIN_MENU

func _ready() -> void:
	save_manager = SaveManagerRes.new()
	settings_manager = SettingsManagerRes.new()
	economy_manager = EconomyManagerRes.new()

	add_child(save_manager)
	add_child(settings_manager)
	add_child(economy_manager)

	_ensure_input_actions()
	_load_save()
	change_state(GameState.MAIN_MENU)

func _load_save() -> void:
	save_manager.set_slot(settings_manager.save_slot)
	var save: Dictionary = save_manager.load_save()
	current_night = int(save.get("currentNight", 1))
	settings_manager.apply_from_save(save)
	economy_manager.apply_from_save(save)

func _persist_state() -> void:
	save_manager.save({
		"currentNight": current_night,
		"difficultyProfile": settings_manager.difficulty_id,
		"money": economy_manager.money,
		"purchasedUpgrades": economy_manager.upgrades,
		"settings": settings_manager.serialize().get("settings", {})
	})

func change_state(new_state: int, data: Dictionary = {}) -> void:
	if current_scene:
		current_scene.queue_free()
		current_scene = null
	current_state = new_state
	state_changed.emit(current_state)

	match new_state:
		GameState.MAIN_MENU:
			current_scene = _instance_scene(MAIN_MENU_SCENE, {
				"can_continue": current_night > 1,
				"difficultyProfile": settings_manager.difficulty_id,
				"saveSlot": settings_manager.save_slot,
				"settings": settings_manager.serialize().get("settings", {})
			})
		GameState.NIGHT_INTRO:
			current_scene = _instance_scene(NIGHT_INTRO_SCENE, {
				"night": current_night,
				"difficulty_id": settings_manager.difficulty_id,
				"weather": NightProfiles.get_profile(current_night).get("weather", ""),
				"briefing": NightProfiles.get_profile(current_night).get("briefing", "")
			})
		GameState.NIGHT_PLAY:
			current_scene = _instance_scene(NIGHT_SCENE, {
				"night": current_night,
				"difficulty_id": settings_manager.difficulty_id,
				"economy": economy_manager.serialize(),
				"night_duration": data.get("night_duration", 300.0),
				"settings": settings_manager.serialize()
			})
		GameState.NIGHT_END:
			current_scene = _instance_scene(NIGHT_END_SCENE, last_result)
		GameState.SHOP:
			current_scene = _instance_scene(SHOP_SCENE, economy_manager.serialize())
		GameState.GAME_OVER:
			current_scene = _instance_scene(GAME_OVER_SCENE, data)
		GameState.SETTINGS:
			current_scene = _instance_scene(SETTINGS_SCENE, {
				"difficultyProfile": settings_manager.difficulty_id,
				"settings": settings_manager.serialize().get("settings", {}),
				"saveSlot": settings_manager.save_slot
			})

func _instance_scene(path: String, data: Dictionary) -> Node:
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("Missing scene: %s" % path)
		return null
	var scene := packed.instantiate()
	add_child(scene)
	if scene.has_method("setup"):
		scene.setup(data)
	_wire_scene(scene)
	return scene

func _wire_scene(scene: Node) -> void:
	if scene.has_signal("start_new_game"):
		scene.start_new_game.connect(_on_start_new_game)
	if scene.has_signal("continue_game"):
		scene.continue_game.connect(_on_continue_game)
	if scene.has_signal("begin_night"):
		scene.begin_night.connect(_on_begin_night)
	if scene.has_signal("night_finished"):
		scene.night_finished.connect(_on_night_finished)
	if scene.has_signal("continue_to_shop"):
		scene.continue_to_shop.connect(_on_continue_to_shop)
	if scene.has_signal("shop_finished"):
		scene.shop_finished.connect(_on_shop_finished)
	if scene.has_signal("back_to_menu"):
		scene.back_to_menu.connect(_on_back_to_menu)
	if scene.has_signal("quit_game"):
		scene.quit_game.connect(_on_quit_requested)
	if scene.has_signal("open_settings"):
		scene.open_settings.connect(_on_open_settings)
	if scene.has_signal("apply_settings"):
		scene.apply_settings.connect(_on_apply_settings)
	if scene.has_signal("back"):
		scene.back.connect(_on_settings_back)

func _on_start_new_game() -> void:
	current_night = 1
	economy_manager.apply_from_save(save_manager.default_save())
	settings_manager.apply_from_save(save_manager.default_save())
	_persist_state()
	change_state(GameState.NIGHT_INTRO)

func _on_continue_game() -> void:
	change_state(GameState.NIGHT_INTRO)

func _on_open_settings() -> void:
	return_state_after_settings = current_state
	change_state(GameState.SETTINGS)

func _on_begin_night() -> void:
	change_state(GameState.NIGHT_PLAY)

func _on_night_finished(result: Dictionary) -> void:
	last_result = result
	if result.get("success", false):
		current_night = clamp(int(result.get("next_night", current_night + 1)), 1, max_nights)
		economy_manager.apply_from_save(result.get("economy_state", {}))
		_persist_state()
		if current_night > max_nights:
			change_state(GameState.GAME_OVER, {"reason": "Kampania ukończona", "summary": result})
		else:
			change_state(GameState.NIGHT_END)
	else:
		change_state(GameState.GAME_OVER, {"reason": "Zbyt wysokie zagrożenie", "summary": result})

func _on_continue_to_shop() -> void:
	change_state(GameState.SHOP)

func _on_shop_finished(data: Dictionary) -> void:
	economy_manager.apply_from_save(data)
	_persist_state()
	change_state(GameState.NIGHT_INTRO)

func _on_back_to_menu() -> void:
	change_state(GameState.MAIN_MENU)

func _on_quit_requested() -> void:
	_persist_state()
	get_tree().quit()

func _on_apply_settings(data: Dictionary) -> void:
	var slot := int(data.get("saveSlot", settings_manager.save_slot))
	save_manager.set_slot(slot)
	var save := save_manager.load_save()
	save["difficultyProfile"] = data.get("difficultyProfile", save.get("difficultyProfile", settings_manager.difficulty_id))
	save["settings"] = data.get("settings", save.get("settings", {}))
	save["saveSlot"] = slot
	settings_manager.apply_from_save(save)
	economy_manager.apply_from_save(save)
	current_night = int(save.get("currentNight", current_night))
	_persist_state()
	change_state(return_state_after_settings)

func _on_settings_back() -> void:
	change_state(return_state_after_settings)

func _ensure_input_actions() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_backward", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("scope", KEY_E)
	_add_mouse_action("scope", MOUSE_BUTTON_RIGHT)
	_add_key_action("interact", KEY_F)
	_add_key_action("interact", KEY_E)
	_add_key_action("report", KEY_R)
	_add_key_action("pause", KEY_ESCAPE)
	_add_key_action("tune_plus", KEY_X)
	_add_key_action("tune_minus", KEY_Z)

func _add_key_action(action: String, keycode: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.keycode = keycode
	InputMap.action_add_event(action, ev)

func _add_mouse_action(action: String, button: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventMouseButton.new()
	ev.button_index = button
	InputMap.action_add_event(action, ev)
