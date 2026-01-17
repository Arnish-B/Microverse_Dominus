# SaveLoadUIManager.gd - save/load UI manager
# CanvasLayerUI，for displaying save interface in game

extends CanvasLayer

@onready var save_load_ui = $SaveLoadUI

func _ready():
	hide_ui()
	
	# Settingsas singleton，
	set_process_input(true)

# Handle
func _input(event):
	if event.is_action_pressed("toggle_save_load"):  # F3
		if save_load_ui.visible:
			hide_ui()
		else:
			show_ui()
		get_viewport().set_input_as_handled()
	
	# HandleESC
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if save_load_ui.visible:
			hide_ui()
			get_viewport().set_input_as_handled()

# 
func show_ui():
	save_load_ui.show()
	save_load_ui.refresh_save_list()

# Hidden
func hide_ui():
	save_load_ui.hide()