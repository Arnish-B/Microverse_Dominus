extends Control

func _ready():
	# Connectmap selection button signal
	$MarginContainer/ScrollContainer/GridContainer/PanelContainer/VBoxContainer/OfficeButton.pressed.connect(_on_office_selected)
	$BackButton.pressed.connect(_on_back_pressed)

func _on_office_selected():
	# Settingsoffice story background
	BackgroundStoryManager.set_background("Office")
	# Loadoffice scene
	get_tree().change_scene_to_file("res://scene/maps/Office.tscn")

func _on_back_pressed():
	# Returnmain menu
	get_tree().change_scene_to_file("res://scene/MainMenu.tscn")
