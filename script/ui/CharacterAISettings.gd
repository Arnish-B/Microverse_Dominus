extends VBoxContainer

# UIcontrol widget
@onready var use_default_checkbox = $UseDefaultCheckBox
@onready var api_type_option = $APITypeContainer/APITypeOption
@onready var model_option = $ModelContainer/ModelOption
@onready var api_key_input = $APIKeyContainer/APIKeyInput
@onready var save_button = $ButtonContainer/SaveButton
@onready var reset_button = $ButtonContainer/ResetButton

# current selected character name
var current_character_name: String = ""

# APItype mapping（SettingsManager）
var api_types: Array[String] = []

func _ready():
	# SettingsManagerAPI
	api_types = SettingsManager.api_types
	
	# InitializeAPI
	for api_type in api_types:
		api_type_option.add_item(api_type)
	
	# Connect
	use_default_checkbox.toggled.connect(_on_use_default_toggled)
	api_type_option.item_selected.connect(_on_api_type_selected)
	save_button.pressed.connect(_on_save_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	
	# Connectchange signal
	SettingsManager.settings_changed.connect(_on_settings_changed)
	
	# Initialize
	_update_ui_state()

func set_character(character_name: String):
	""""""
	# ，
	if not current_character_name.is_empty() and current_character_name != character_name:
		_auto_save_current_settings()
	
	current_character_name = character_name
	_load_character_settings()

func _auto_save_current_settings():
	"""current settings"""
	if current_character_name.is_empty():
		return
	
	if use_default_checkbox.button_pressed:
		# ，
		SettingsManager.remove_character_ai_settings(current_character_name)
		print("[CharacterAISettings] ： ", current_character_name, " AI")
	else:
		# ，UI
		var settings = {
			"api_type": api_types[api_type_option.selected] if api_type_option.selected >= 0 else "Ollama",
			"model": model_option.get_item_text(model_option.selected) if model_option.selected >= 0 else "",
			"api_key": api_key_input.text
		}
		
		SettingsManager.set_character_ai_settings(current_character_name, settings)
		print("[CharacterAISettings] ： ", current_character_name, " AI - API：", settings.api_type, "，：", settings.model)

func _load_character_settings():
	""""""
	if current_character_name.is_empty():
		return
	
	# Check
	var has_independent_settings = SettingsManager.has_character_ai_settings(current_character_name)
	use_default_checkbox.button_pressed = not has_independent_settings
	
	if has_independent_settings:
		# Load
		var character_settings = SettingsManager.get_character_ai_settings(current_character_name)
		_apply_settings_to_ui(character_settings)
	else:
		# Load
		var default_settings = SettingsManager.current_settings
		_apply_settings_to_ui(default_settings)
	
	_update_ui_state()

func _apply_settings_to_ui(settings: Dictionary):
	"""UI"""
	# SettingsAPI
	var api_type = settings.get("api_type", "Ollama")
	var api_type_index = api_types.find(api_type)
	if api_type_index >= 0:
		api_type_option.selected = api_type_index
	
	# Update
	_update_model_list(api_type)
	
	# Settings
	var model = settings.get("model", "")
	if not model.is_empty():
		for i in range(model_option.get_item_count()):
			if model_option.get_item_text(i) == model:
				model_option.selected = i
				break
	
	# SettingsAPI
	var api_key = settings.get("api_key", "")
	api_key_input.text = api_key

func _update_model_list(api_type: String):
	""""""
	model_option.clear()
	
	var models = SettingsManager.get_available_models(api_type)
	for model in models:
		model_option.add_item(model)

func _update_ui_state():
	"""UI"""
	var use_default = use_default_checkbox.button_pressed
	
	# Disabled/control widget
	api_type_option.disabled = use_default
	model_option.disabled = use_default
	api_key_input.editable = not use_default
	save_button.disabled = use_default
	reset_button.disabled = use_default or not SettingsManager.has_character_ai_settings(current_character_name)

func _on_use_default_toggled(button_pressed: bool):
	""""""
	if button_pressed:
		# 
		var default_settings = SettingsManager.current_settings
		_apply_settings_to_ui(default_settings)
	else:
		# 
		if SettingsManager.has_character_ai_settings(current_character_name):
			# ，
			var character_settings = SettingsManager.character_ai_settings.get(current_character_name, {})
			_apply_settings_to_ui(character_settings)
		else:
			# ，
			var default_settings = SettingsManager.current_settings
			_apply_settings_to_ui(default_settings)
	
	_update_ui_state()

func _on_api_type_selected(index: int):
	"""API"""
	var api_type = api_types[index]
	_update_model_list(api_type)
	
	# ClearAPI（API）
	if api_type == "Ollama":
		api_key_input.text = ""
		api_key_input.placeholder_text = "OllamaAPI"
	else:
		api_key_input.placeholder_text = "" + api_type + "API"

func _on_save_pressed():
	""""""
	if current_character_name.is_empty():
		print("：")
		return
	
	if use_default_checkbox.button_pressed:
		# Delete
		SettingsManager.remove_character_ai_settings(current_character_name)
		print(" ", current_character_name, " AI")
	else:
		# Save
		var settings = {
			"api_type": api_types[api_type_option.selected],
			"model": model_option.get_item_text(model_option.selected) if model_option.selected >= 0 else "",
			"api_key": api_key_input.text
		}
		
		SettingsManager.set_character_ai_settings(current_character_name, settings)
		print(" ", current_character_name, " AI - API：", settings.api_type, "，：", settings.model)
	
	_update_ui_state()

func _on_reset_pressed():
	""""""
	if current_character_name.is_empty():
		return
	
	# Delete
	SettingsManager.remove_character_ai_settings(current_character_name)
	
	# 
	use_default_checkbox.button_pressed = true
	_on_use_default_toggled(true)
	
	print(" ", current_character_name, " AI")

func _on_settings_changed(new_settings = null):
	""""""
	if use_default_checkbox.button_pressed:
		# ，
		var default_settings = new_settings if new_settings else SettingsManager.current_settings
		_apply_settings_to_ui(default_settings)
