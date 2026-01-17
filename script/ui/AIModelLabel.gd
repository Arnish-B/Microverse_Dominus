extends Label

# character name（for getting character independentAI）
var character_name: String = ""

# current settings
var current_settings = {
	"api_type": "Ollama",
	"model": "qwen2.5:1.5b",
	"api_key": ""
}

func _ready():
	# Getcharacter name
	var parent_character = get_parent()
	if parent_character:
		character_name = parent_character.name
	
	# Loadcurrent settings
	load_and_update_display()
	
	# Settings
	setup_label_style()
	
	# ConnectSettingsManager
	var settings_manager = get_node_or_null("/root/SettingsManager")
	if settings_manager and settings_manager.has_signal("settings_changed"):
		settings_manager.settings_changed.connect(_on_settings_updated)

func setup_label_style():
	# Settings
	modulate = Color.WHITE  # 
	
	# Settingsfont size
	add_theme_font_size_override("font_size", 16)
	
	# Settings
	add_theme_color_override("font_outline_color", Color.NAVY_BLUE)
	add_theme_constant_override("outline_size", 1)

func load_and_update_display():
	# Load
	load_settings()
	
	# CheckAI（）
	var settings_manager = get_node_or_null("/root/SettingsManager")
	var should_show = true
	if settings_manager:
		var global_settings = settings_manager.get_settings()
		should_show = global_settings.get("show_ai_model_label", true)
	visible = should_show
	
	# Update
	update_display_text()

func load_settings():
	# SettingsManagerAI
	var settings_manager = get_node_or_null("/root/SettingsManager")
	if settings_manager:
		if character_name != "":
			current_settings = settings_manager.get_character_ai_settings(character_name)
			print("[AIModelLabel]  ", character_name, " AI - API：", current_settings.api_type, "，：", current_settings.model)
		else:
			current_settings = settings_manager.get_settings()
			print("[AIModelLabel] AI - API：", current_settings.api_type, "，：", current_settings.model)
	else:
		print("[AIModelLabel] SettingsManager，")

func update_display_text():
	# Format
	# var display_text = current_settings.api_type + ": " + current_settings.model
	var display_text = current_settings.model
	text = display_text
	
	# 
	adjust_offset_for_text()

func _on_settings_updated(new_settings):
	# 
	load_settings()
	update_display_text()
	
	# CheckAI（）
	var should_show = new_settings.get("show_ai_model_label", true)
	visible = should_show

# 
func adjust_offset_for_text():
	# 
	await get_tree().process_frame
	
	# Get
	var text_size = get_theme_font("font").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size("font_size"))
	
	# Calculate（ + ）
	var required_width = text_size.x + 10  # 5
	var half_width = required_width / 2.0
	
	# ，
	offset_left = -half_width
	offset_right = half_width

# ：（）
func refresh_display():
	load_and_update_display()
