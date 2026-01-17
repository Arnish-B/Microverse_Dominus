extends Control

func _ready():
	# Connectbutton signal
	$NinePatchRect/VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$NinePatchRect/VBoxContainer/SettingsButton.pressed.connect(_on_settings_pressed)
	$NinePatchRect/VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)

func _on_start_pressed():
	# switch to map selection scene
	get_tree().change_scene_to_file("res://scene/MapSelection.tscn")

func _on_settings_pressed():
	# use global settings UI（dynamically get）
	var settings = get_node_or_null("/root/GlobalSettings")
	if settings and settings.has_method("show_settings"):
		settings.show_settings()
	else:
		# if global settings not found，GlobalSettingsUI
		get_tree().change_scene_to_file("res://scene/ui/GlobalSettingsUI.tscn")

func _on_quit_pressed():
	# 
	get_tree().quit()
