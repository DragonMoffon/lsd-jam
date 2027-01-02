extends WeightManager

const SETTINGS_PATH = "user://settings.tres"
const SAVE1_PATH = "user://save1.tres"
const SAVE2_PATH = "user://save2.tres"
const SAVE3_PATH = "user://save3.tres"

@export var settings_override: Settings
@export var save_override: SaveData
@export var duplicate_settings: bool = false
@export var duplicate_save: bool = false
var settings: Settings

@onready var save_timer: Timer = $SaveTimer

signal settings_loaded
signal save_loaded

# | -- GODOT EVENTS -- |

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_pause"):
		write_state()

func _ready():
	_load_settings()
	if settings.load_automatically:
		get_tree().paused = true
		if save_override != null:
			load_save(save_override)
		elif settings.active_save_path != "" and settings.active_save_path != null:
			load_save_path(settings.active_save_path)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		write_state()

# | -- UTIL METHODS -- |

func update_weights(...modifiers: Array):
	if save == null:
		push_warning("No save loaded no weights were updated")
		return
	for modifier in modifiers:
		if modifier.has_method("update_weights"):
			modifier.update_weights(save)
	weights_changed.emit()
	
func is_save_loaded() -> bool:
	return save != null
	
func has_key(key_name: String) -> bool:
	if save == null:
		return false
	return key_name in save.collected_keys

# | -- SETTINGS AND SAVE LOADING -- |

func write_state():
	_write_settings()
	if save != null:
		write_save(save)

func _load_settings():
	if settings != null:
		settings.changed.disconnect(_write_settings)
	
	if settings_override != null:
		settings = settings_override
	elif ResourceLoader.exists(SETTINGS_PATH, "Settings"):
		settings = ResourceLoader.load(SETTINGS_PATH)
	else:
		settings = Settings.new()
		_write_settings()
	
	settings.changed.connect(_write_settings)
	settings_loaded.emit()

func _write_settings():
	 # If we are duplicating the settings then we don't want to actually change what is on disk
	if duplicate_settings:
		return
	var save_path = SETTINGS_PATH if settings_override == null else settings.resource_path
	ResourceSaver.save(settings, save_path)

func find_save() -> SaveData:
	if save != null:
		return save
	
	if save_override != null:
		return save_override

	if settings.active_save_path != null and settings.active_save_path != "" and ResourceLoader.exists(settings.active_save_path, "SaveData"):
		return ResourceLoader.load(settings.active_save_path)
		
	if ResourceLoader.exists(SAVE1_PATH, "SaveData"):
		return ResourceLoader.load(SAVE1_PATH)
	
	var save_data = SaveData.new()
	if not duplicate_save: # only save the data if we want changes to stick.
		ResourceSaver.save(save_data, SAVE1_PATH)
	return save_data

func load_save(save_data: SaveData) -> bool:
	if save_data == null:
		save_data = find_save()
	if settings == null:
		push_warning("No settings resource created cannot load save")
		return false
	if save == save_data:
		return false
	_unload_save()
	save = save_data
	settings.active_save_path = save.resource_path
	_connect_save_signals()
	# TODO: Actual save loading steps
	get_tree().call_group("environment_loader", "navigate_dream", save.last_link)
	save.set_timer(save_timer)
	
	save_loaded.emit()
	return true

func load_save_path(save_path: String) -> bool:
	if not ResourceLoader.exists(save_path, "SaveData"):
		push_warning("Invalid Save Path '%s'. Was it moved or deleted?" % save)
		return false
	return load_save(ResourceLoader.load(save_path))
	
func unload_save():
	_unload_save()
	get_tree().call_group("environment_loader", "navigate_scene", "res://menus/main_menu_scene.tscn")
	
func _unload_save():
	if save == null:
		return
		
	write_save(save)
	_disconnect_save_signals()
	save.set_timer(null)
	save = null
	
func write_save(save_data: SaveData):
	 # If we are duplicating the save then we don't want to actually change what is on disk
	if duplicate_save:
		return
	ResourceSaver.save(save_data)
