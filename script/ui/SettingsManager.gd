# SettingsManager.gd - settings manager singleton
# unified management of game settings，

extends Node

# Settingschange signal
signal settings_changed(new_settings)

# Settingsfile path
const CONFIG_FILE = "user://settings.cfg"
const CHARACTER_AI_CONFIG_FILE = "user://character_ai_settings.cfg"

# current settings（AI）
var current_settings = {
	"api_type": "Ollama",
	"model": "qwen2.5:1.5b",
	"api_key": "",
	"show_ai_model_label": true,
	# 
	"window_mode": "windowed", # windowed | fullscreen | exclusive_fullscreen
	"screen_width": 1280,
	"screen_height": 720
}

# AI
var character_ai_settings = {}

# API（APIConfigunified management）
var api_types: Array[String] = []
var _api_config_loaded: bool = false

func _ready():
	_load_api_config()
	load_settings()
	print("[SettingsManager] ")

# LoadAPI
func _load_api_config():
	if not _api_config_loaded:
		api_types = APIConfig.get_api_types()
		_api_config_loaded = true

# Getcurrent settings
func get_settings() -> Dictionary:
	return current_settings.duplicate()

# Update
func update_settings(new_settings: Dictionary):
	current_settings = new_settings.duplicate()
	save_settings()
	settings_changed.emit(current_settings.duplicate())
	print("[SettingsManager] ")
	# Apply
	apply_display_settings()

# GetAPI
func get_models_for_api(api_type: String) -> Array:
	_load_api_config()
	return APIConfig.get_models_for_api(api_type)

# Get（）
func get_available_models(api_type: String) -> Array:
	return get_models_for_api(api_type)

# Save
func save_settings():
	var file = FileAccess.open(CONFIG_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(current_settings))
		file.close()
		print("[SettingsManager] ")
	else:
		print("[SettingsManager] ：", CONFIG_FILE)
	
	# SaveAI
	save_character_ai_settings()

# 
func load_settings():
	if FileAccess.file_exists(CONFIG_FILE):
		var file = FileAccess.open(CONFIG_FILE, FileAccess.READ)
		if file:
			var content = file.get_as_text()
			file.close()
			
			if content.strip_edges() != "":
				var data = JSON.parse_string(content)
				if data:
					current_settings = data
					print("[SettingsManager] ")
				else:
					print("[SettingsManager] JSON，")
			else:
				print("[SettingsManager] ，")
		else:
			print("[SettingsManager] ：", CONFIG_FILE)
	else:
		print("[SettingsManager] ，")
	
	# LoadAI
	load_character_ai_settings()
	# Apply
	apply_display_settings()

# GetAI（，）
func get_character_ai_settings(character_name: String) -> Dictionary:
	if character_ai_settings.has(character_name):
		return character_ai_settings[character_name].duplicate()
	else:
		return current_settings.duplicate()

# SettingsAI
func set_character_ai_settings(character_name: String, settings: Dictionary):
	character_ai_settings[character_name] = settings.duplicate()
	save_character_ai_settings()
	settings_changed.emit(current_settings.duplicate())
	print("[SettingsManager]  ", character_name, " AI")

# DeleteAI（）
func remove_character_ai_settings(character_name: String):
	if character_ai_settings.has(character_name):
		character_ai_settings.erase(character_name)
		save_character_ai_settings()
		settings_changed.emit(current_settings.duplicate())
		print("[SettingsManager]  ", character_name, " AI")

# CheckAI
func has_character_ai_settings(character_name: String) -> bool:
	return character_ai_settings.has(character_name)

# GetAI
func get_characters_with_ai_settings() -> Array:
	return character_ai_settings.keys()

# SaveAI
func save_character_ai_settings():
	var file = FileAccess.open(CHARACTER_AI_CONFIG_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(character_ai_settings))
		file.close()
		print("[SettingsManager] AI")
	else:
		print("[SettingsManager] AI：", CHARACTER_AI_CONFIG_FILE)

# AI
func load_character_ai_settings():
	if FileAccess.file_exists(CHARACTER_AI_CONFIG_FILE):
		var file = FileAccess.open(CHARACTER_AI_CONFIG_FILE, FileAccess.READ)
		if file:
			var content = file.get_as_text()
			file.close()
			
			if content.strip_edges() != "":
				var data = JSON.parse_string(content)
				if data:
					character_ai_settings = data
					print("[SettingsManager] AI")
				else:
					print("[SettingsManager] AIJSON")
			else:
				print("[SettingsManager] AI")
		else:
			print("[SettingsManager] AI：", CHARACTER_AI_CONFIG_FILE)
	else:
		print("[SettingsManager] AI，")

# Apply
func apply_display_settings(settings: Dictionary = {}):
	var s = settings if not settings.is_empty() else current_settings
	var win := get_tree().root
	if not win:
		return

	var mode: String = s.get("window_mode", "windowed")
	match mode:
		"exclusive_fullscreen":
			win.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
			var w = int(s.get("screen_width", 1920))
			var h = int(s.get("screen_height", 1080))
			win.size = Vector2i(w, h)
		"fullscreen":
			win.mode = Window.MODE_FULLSCREEN
		"windowed":
			win.mode = Window.MODE_WINDOWED
			win.borderless = false
			var w2 = int(s.get("screen_width", 1280))
			var h2 = int(s.get("screen_height", 720))
			win.size = Vector2i(w2, h2)
			var screen = win.current_screen
			var scr = DisplayServer.screen_get_size(screen)
			win.position = (scr - win.size) / 2

	# 
	win.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	win.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
