extends Control

# script reference
var BackgroundStoryManager = preload("res://script/ai/background_story/BackgroundStoryManager.gd")

# panel reference
@onready var left_panel = $HBoxContainer/LeftPanel
@onready var right_panel = $HBoxContainer/RightPanel
@onready var character_list = $HBoxContainer/LeftPanel/VBoxContainer/CharacterList
@onready var character_detail = $HBoxContainer/LeftPanel/VBoxContainer/CharacterDetail
@onready var toggle_ui_button = $HBoxContainer/RightPanel/VBoxContainer/ToggleUIButton

# popup reference
@onready var implant_memory_popup = $Popups/ImplantMemoryPopup
@onready var disease_popup = $Popups/DiseasePopup
@onready var money_popup = $Popups/MoneyPopup
@onready var emotion_popup = $Popups/EmotionPopup
@onready var task_popup = $Popups/TaskPopup
@onready var background_popup = $Popups/BackgroundPopup

# character detail panel reference
@onready var task_detail_list = $HBoxContainer/LeftPanel/VBoxContainer/CharacterDetail/TabContainer//TaskDetailList
@onready var ai_settings_container = $HBoxContainer/LeftPanel/VBoxContainer/CharacterDetail/TabContainer/AI/AISettingsContainer
@onready var avatar_sprite = $HBoxContainer/LeftPanel/VBoxContainer/CharacterDetail/HBoxContainer/Avatar/AnimatedSprite2D

# 
var selected_character = null
var all_characters = []
var ui_visible = true

func _ready():
	# 
	if avatar_sprite:
		avatar_sprite.visible = false
	
	# Connectbutton signal
	$HBoxContainer/RightPanel/VBoxContainer/ImplantMemoryButton.pressed.connect(_on_implant_memory_pressed)
	$HBoxContainer/RightPanel/VBoxContainer/DiseaseButton.pressed.connect(_on_disease_pressed)
	$HBoxContainer/RightPanel/VBoxContainer/MoneyButton.pressed.connect(_on_money_pressed)
	$HBoxContainer/RightPanel/VBoxContainer/EmotionButton.pressed.connect(_on_emotion_pressed)
	$HBoxContainer/RightPanel/VBoxContainer/TaskButton.pressed.connect(_on_task_pressed)
	$HBoxContainer/RightPanel/VBoxContainer/BackgroundButton.pressed.connect(_on_background_pressed)
	toggle_ui_button.pressed.connect(_on_toggle_ui_pressed)
	
	# Connect
	character_list.item_selected.connect(_on_character_selected)
	
	# Connectbutton signal
	implant_memory_popup.get_node("VBoxContainer/HBoxContainer/CancelButton").pressed.connect(func(): implant_memory_popup.hide())
	implant_memory_popup.get_node("VBoxContainer/HBoxContainer/ConfirmButton").pressed.connect(_on_implant_memory_confirm)
	
	disease_popup.get_node("VBoxContainer/HBoxContainer/CancelButton").pressed.connect(func(): disease_popup.hide())
	disease_popup.get_node("VBoxContainer/HBoxContainer/ConfirmButton").pressed.connect(_on_disease_confirm)
	
	money_popup.get_node("VBoxContainer/HBoxContainer/CancelButton").pressed.connect(func(): money_popup.hide())
	money_popup.get_node("VBoxContainer/HBoxContainer/ConfirmButton").pressed.connect(_on_money_confirm)
	
	emotion_popup.get_node("VBoxContainer/HBoxContainer/CancelButton").pressed.connect(func(): emotion_popup.hide())
	emotion_popup.get_node("VBoxContainer/HBoxContainer/ConfirmButton").pressed.connect(_on_emotion_confirm)
	
	task_popup.get_node("VBoxContainer/ButtonContainer/CloseButton").pressed.connect(func(): task_popup.hide())
	task_popup.get_node("VBoxContainer/ButtonContainer/RefreshButton").pressed.connect(_on_refresh_tasks)
	task_popup.get_node("VBoxContainer/AddTaskContainer/AddTaskButton").pressed.connect(_on_add_task)
	task_popup.get_node("VBoxContainer/AddTaskContainer/PriorityContainer/PrioritySlider").value_changed.connect(_on_priority_changed)
	
	# Connectclose_requested（X）
	implant_memory_popup.close_requested.connect(func(): implant_memory_popup.hide())
	disease_popup.close_requested.connect(func(): disease_popup.hide())
	money_popup.close_requested.connect(func(): money_popup.hide())
	emotion_popup.close_requested.connect(func(): emotion_popup.hide())
	task_popup.close_requested.connect(func(): task_popup.hide())
	background_popup.close_requested.connect(func(): background_popup.hide())
	
	# Connect
	disease_popup.get_node("VBoxContainer/SeveritySlider").value_changed.connect(_on_disease_severity_changed)
	emotion_popup.get_node("VBoxContainer/EmotionStrength").value_changed.connect(_on_emotion_strength_changed)
	
	# Initialize
	_init_task_system()
	
	# Initialize
	var disease_selector = disease_popup.get_node("VBoxContainer/DiseaseSelector")
	disease_selector.add_item("")
	disease_selector.add_item("")
	disease_selector.add_item("")
	disease_selector.add_item("")
	disease_selector.add_item("")
	disease_selector.add_item("")
	
	# Initialize
	var emotion_selector = emotion_popup.get_node("VBoxContainer/EmotionType")
	emotion_selector.add_item("")
	emotion_selector.add_item("")
	emotion_selector.add_item("")
	emotion_selector.add_item("")
	emotion_selector.add_item("")
	emotion_selector.add_item("")
	emotion_selector.add_item("")
	
	# Get
	_update_character_lists()
	
	# UI
	_toggle_ui(true)

# ，
func _process(_delta):
	# 
	if Engine.get_process_frames() % 60 == 0:  # 1
		_update_character_lists()

func _update_character_lists():
	# Get
	var new_characters = get_tree().get_nodes_in_group("controllable_characters")
	
	# Check
	var has_changes = false
	if new_characters.size() != all_characters.size():
		has_changes = true
	else:
		for i in range(new_characters.size()):
			if not (i < all_characters.size() and new_characters[i] == all_characters[i]):
				has_changes = true
				break
	
	if not has_changes:
		return
		
	# Update
	all_characters = new_characters
	
	# Clear
	character_list.clear()
	
	# Update
	var popup_selectors = [
		implant_memory_popup.get_node("VBoxContainer/CharacterSelector"),
		disease_popup.get_node("VBoxContainer/CharacterSelector"),
		money_popup.get_node("VBoxContainer/CharacterSelector"),
		emotion_popup.get_node("VBoxContainer/CharacterSelectorA"),
		emotion_popup.get_node("VBoxContainer/CharacterSelectorB"),
		task_popup.get_node("VBoxContainer/CharacterSelector")
	]
	
	for selector in popup_selectors:
		selector.clear()
	
	# Add
	for character in all_characters:
		var name = character.name
		character_list.add_item(name)
		
		for selector in popup_selectors:
			selector.add_item(name)
	
	# ，
	if selected_character:
		var index = all_characters.find(selected_character)
		if index >= 0:
			character_list.select(index)
		else:
			selected_character = null
			_update_character_detail() # Clear

func _on_character_selected(index):
	if index >= 0 and index < all_characters.size():
		selected_character = all_characters[index]
		_update_character_detail()

func _update_character_detail():
	if not selected_character:
		# Clear
		character_detail.get_node("NameLabel").text = "："
		character_detail.get_node("HBoxContainer/VBoxContainer/MoneyLabel").text = "：0"
		character_detail.get_node("HBoxContainer/VBoxContainer/MoodLabel").text = "："
		character_detail.get_node("HBoxContainer/VBoxContainer/HealthLabel").text = "："
		character_detail.get_node("TabContainer//PersonalityText").text = "..."
		_clear_children(character_detail.get_node("TabContainer//MemoryList"))
		_clear_children(character_detail.get_node("TabContainer//RelationList"))
		
		# HiddenAvatar
		if avatar_sprite:
			avatar_sprite.stop()
			avatar_sprite.visible = false
		
		# ClearAI
		if ai_settings_container and ai_settings_container.has_method("set_character"):
			ai_settings_container.set_character("")
		
		return
	
	# 
	character_detail.get_node("NameLabel").text = "：" + selected_character.name
	
	# ，
	var money = selected_character.get_meta("money", 0)
	var mood = selected_character.get_meta("mood", "")
	var health = selected_character.get_meta("health", "")
	
	character_detail.get_node("HBoxContainer/VBoxContainer/MoneyLabel").text = "：" + str(money)
	character_detail.get_node("HBoxContainer/VBoxContainer/MoodLabel").text = "：" + str(mood)
	character_detail.get_node("HBoxContainer/VBoxContainer/HealthLabel").text = "：" + str(health)
	
	# 
	var personality_data = CharacterPersonality.get_personality(selected_character.name)
	var personality_text = ""
	if personality_data.has("personality"):
		personality_text = "：" + personality_data["personality"] + "\n\n"
	if personality_data.has("position"):
		personality_text += "：" + personality_data["position"] + "\n\n"
	if personality_data.has("speaking_style"):
		personality_text += "：" + personality_data["speaking_style"] + "\n\n"
	if personality_data.has("work_duties"):
		personality_text += "：" + personality_data["work_duties"] + "\n\n"
	if personality_data.has("work_habits"):
		personality_text += "：" + personality_data["work_habits"]
	
	if personality_text.is_empty():
		personality_text = ""
	
	character_detail.get_node("TabContainer//PersonalityText").text = personality_text
	
	# Memory - MemoryManager
	var memory_list = character_detail.get_node("TabContainer//MemoryList")
	_clear_children(memory_list)
	
	
	var memories = MemoryManager.get_character_memories(selected_character)
	for memory in memories:
		var memory_label = Label.new()
		# Handle
		var memory_text = ""
		if typeof(memory) == TYPE_DICTIONARY:
			# MemoryManagerDictionary
			memory_text = MemoryManager._format_memory_for_display(memory)
		elif typeof(memory) == TYPE_STRING:
			# String
			memory_text = memory
		else:
			# 
			memory_text = str(memory)
		
		memory_label.text = memory_text
		memory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		memory_list.add_child(memory_label)
		memory_list.add_child(HSeparator.new())
	
	# 
	var relation_list = character_detail.get_node("TabContainer//RelationList")
	_clear_children(relation_list)
	
	var relations = selected_character.get_meta("relations", {})
	for target_name in relations:
		var relation = relations[target_name]
		var relation_label = Label.new()
		var emotion_text = relation["type"] if relation.has("type") else ""
		var strength = relation["strength"] if relation.has("strength") else 0
		relation_label.text = " " + target_name + " ：" + emotion_text + " (：" + str(strength) + ")"
		relation_list.add_child(relation_label)
	
	# UpdateAvatar
	_update_avatar_animation()
	
	# Update
	_update_task_detail()
	
	# UpdateAI
	if ai_settings_container and ai_settings_container.has_method("set_character"):
		ai_settings_container.set_character(selected_character.name)

# UpdateAvatar
func _update_avatar_animation():
	if not avatar_sprite or not selected_character:
		return
	
	# Avatar
	avatar_sprite.visible = true
	
	# Rootcharacter name
	#  "_idle"（）
	var animation_name = selected_character.name.to_lower() + "_idle"
	
	# Check
	if avatar_sprite.sprite_frames and avatar_sprite.sprite_frames.has_animation(animation_name):
		avatar_sprite.play(animation_name)
	else:
		# ，
		if avatar_sprite.sprite_frames and avatar_sprite.sprite_frames.has_animation("default"):
			avatar_sprite.play("default")
		else:
			# ，
			var animations = avatar_sprite.sprite_frames.get_animation_names()
			if animations.size() > 0:
				avatar_sprite.play(animations[0])
			else:
				print("：")

func _clear_children(node):
	for child in node.get_children():
		child.queue_free()

func _on_toggle_ui_pressed():
	_toggle_ui(!ui_visible)

func _toggle_ui(show):
	ui_visible = show
	left_panel.visible = show
	right_panel.visible = show # Ensure
	toggle_ui_button.visible = true # 
	toggle_ui_button.text = " UI" if show else " UI"

func _on_implant_memory_pressed():
	implant_memory_popup.popup_centered()

func _on_disease_pressed():
	disease_popup.popup_centered()

func _on_money_pressed():
	money_popup.popup_centered()

func _on_emotion_pressed():
	emotion_popup.popup_centered()
	
func _on_task_pressed():
	task_popup.popup_centered()
	_update_task_list()

func _on_implant_memory_confirm():
	var character_selector = implant_memory_popup.get_node("VBoxContainer/CharacterSelector")
	var memory_input = implant_memory_popup.get_node("VBoxContainer/MemoryInput")
	
	if character_selector.selected < 0 or all_characters.size() <= character_selector.selected:
		return
	
	var character = all_characters[character_selector.selected]
	var memory_text = memory_input.text
	
	if memory_text.strip_edges().is_empty():
		return
	
	# MemoryManager，（）
	MemoryManager.add_memory(character, memory_text, MemoryManager.MemoryType.PERSONAL, MemoryManager.MemoryImportance.HIGH)
	print("MemoryManager: ", memory_text)
	
	# Update
	if selected_character == character:
		_update_character_detail()
	
	memory_input.text = ""
	implant_memory_popup.hide()

func _on_disease_confirm():
	var character_selector = disease_popup.get_node("VBoxContainer/CharacterSelector")
	var disease_selector = disease_popup.get_node("VBoxContainer/DiseaseSelector")
	var severity_slider = disease_popup.get_node("VBoxContainer/SeveritySlider")
	
	if character_selector.selected < 0 or all_characters.size() <= character_selector.selected:
		return
	
	var character = all_characters[character_selector.selected]
	var disease_type = disease_selector.get_item_text(disease_selector.selected)
	var severity = int(severity_slider.value)
	
	# Settings
	var health_info = disease_type + " (：" + str(severity) + "/10)"
	character.set_meta("health", health_info)
	
	# Add
	var character_data = character.get_meta("character_data", {})
	if not character_data.has("memories"):
		character_data["memories"] = []
	
	var current_time = Time.get_datetime_dict_from_system()
	var time_str = "%04d-%02d-%02d %02d:%02d" % [
		current_time.year, current_time.month, current_time.day,
		current_time.hour, current_time.minute
	]
	
	var severity_text = ""
	if severity > 3 and severity <= 7:
		severity_text = ""
	elif severity > 7:
		severity_text = ""
		
	# MemoryManager
	var memory_text = "，%s%s" % [severity_text, disease_type]
	MemoryManager.add_memory(character, memory_text, MemoryManager.MemoryType.PERSONAL, MemoryManager.MemoryImportance.HIGH)
	
	# Update
	if selected_character == character:
		_update_character_detail()
	
	disease_popup.hide()

func _on_money_confirm():
	var character_selector = money_popup.get_node("VBoxContainer/CharacterSelector")
	var money_input = money_popup.get_node("VBoxContainer/MoneyInput")
	var reason_input = money_popup.get_node("VBoxContainer/ReasonInput")
	
	if character_selector.selected < 0 or all_characters.size() <= character_selector.selected:
		return
	
	var character = all_characters[character_selector.selected]
	var amount = int(money_input.value)
	var reason = reason_input.text
	
	# Debug：
	print(": '", reason, "'")
	print(": ", reason.length())
	print(": '", reason.strip_edges(), "'")
	
	if reason.strip_edges().is_empty():
		reason = ""
		print("，: ", reason)
	else:
		print(": ", reason)
	
	# Modify
	if not character.has_meta("money"):
		character.set_meta("money", 0)
	
	var current_money = character.get_meta("money", 0)
	current_money += amount
	character.set_meta("money", current_money)
	
	# Add
	var character_data = character.get_meta("character_data", {})
	if not character_data.has("memories"):
		character_data["memories"] = []
	
	var current_time = Time.get_datetime_dict_from_system()
	var time_str = "%04d-%02d-%02d %02d:%02d" % [
		current_time.year, current_time.month, current_time.day,
		current_time.hour, current_time.minute
	]
	
	var memory_text = ""
	if amount > 0:
		memory_text = " " + str(amount) + " ，：" + reason
	else:
		memory_text = " " + str(abs(amount)) + " ，：" + reason
	
	# MemoryManager
	MemoryManager.add_memory(character, memory_text, MemoryManager.MemoryType.PERSONAL, MemoryManager.MemoryImportance.NORMAL)
	print("MemoryManager: ", memory_text)
	
	# Update
	if selected_character == character:
		_update_character_detail()
	
	money_input.value = 0
	reason_input.text = ""
	money_popup.hide()

func _on_emotion_confirm():
	var selector_a = emotion_popup.get_node("VBoxContainer/CharacterSelectorA")
	var selector_b = emotion_popup.get_node("VBoxContainer/CharacterSelectorB")
	var emotion_type = emotion_popup.get_node("VBoxContainer/EmotionType")
	var emotion_strength = emotion_popup.get_node("VBoxContainer/EmotionStrength")
	
	if selector_a.selected < 0 or selector_b.selected < 0 or all_characters.size() <= selector_a.selected or all_characters.size() <= selector_b.selected:
		return
	
	var character_a = all_characters[selector_a.selected]
	var character_b = all_characters[selector_b.selected]
	
	if character_a == character_b:
		return
	
	var type = emotion_type.get_item_text(emotion_type.selected)
	var strength = int(emotion_strength.value)
	
	# Settings
	if not character_a.has_meta("relations"):
		character_a.set_meta("relations", {})
	
	var relations = character_a.get_meta("relations", {})
	relations[character_b.name] = {
		"type": type,
		"strength": strength
	}
	character_a.set_meta("relations", relations)
	
	# Add
	if not character_a.has_meta("memories"):
		character_a.set_meta("memories", [])
	
	var current_time = Time.get_datetime_dict_from_system()
	var time_str = "%04d-%02d-%02d %02d:%02d" % [
		current_time.year, current_time.month, current_time.day,
		current_time.hour, current_time.minute
	]
	
	var strength_text = ""
	if strength < -5:
		strength_text = ""
	elif strength < 0:
		strength_text = ""
	elif strength == 0:
		strength_text = ""
	elif strength <= 5:
		strength_text = ""
	else:
		strength_text = ""
	
	var emotion_text = ""
	if strength < 0:
		emotion_text = "%s%s%s" % [character_b.name, strength_text, type]
	elif strength == 0:
		emotion_text = "%s%s" % [character_b.name, type]
	else:
		emotion_text = "%s%s%s" % [character_b.name, strength_text, type]
	
	# MemoryManager
	MemoryManager.add_memory(character_a, emotion_text, MemoryManager.MemoryType.EMOTION, MemoryManager.MemoryImportance.NORMAL)
	
	# Update
	if selected_character == character_a:
		_update_character_detail()
	
	emotion_popup.hide()

func _on_disease_severity_changed(value):
	var severity_text = ""
	if value <= 3:
		severity_text = ""
	elif value <= 7:
		severity_text = ""
	else:
		severity_text = ""
	
	disease_popup.get_node("VBoxContainer/SeverityLabel").text = severity_text + " (" + str(int(value)) + "/10)"

func _on_emotion_strength_changed(value):
	var strength_text = ""
	if value < -5:
		strength_text = ""
	elif value < 0:
		strength_text = ""
	elif value == 0:
		strength_text = ""
	elif value <= 5:
		strength_text = ""
	else:
		strength_text = ""
	
	emotion_popup.get_node("VBoxContainer/StrengthLabel").text = strength_text + " (" + str(int(value)) + "/10)"

# Initialize
func _init_task_system():
	# 
	for character in all_characters:
		if not character.has_meta("tasks"):
			character.set_meta("tasks", [])
			
		# 
		if not character.has_meta("last_task_refresh"):
			character.set_meta("last_task_refresh", Time.get_unix_time_from_system())

# UpdateUI
func _update_task_list():
	var character_selector = task_popup.get_node("VBoxContainer/CharacterSelector")
	if character_selector.selected < 0 or character_selector.selected >= all_characters.size():
		return
		
	var selected_character = all_characters[character_selector.selected]
	
	# Get
	var character_data = selected_character.get_meta("character_data", {})
	var tasks = character_data.get("tasks", [])
	
	# Clear
	var task_container = task_popup.get_node("VBoxContainer/TaskList/TaskContainer")
	for child in task_container.get_children():
		child.queue_free()
		
	# （）
	tasks.sort_custom(func(a, b): return a["priority"] > b["priority"])
	
	# AddUI
	for i in range(tasks.size()):
		var task = tasks[i]
		
		# Create
		var task_item = HBoxContainer.new()
		task_item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		# Create
		var task_label = Label.new()
		task_label.text = "%d. %s (: %d/10)" % [i + 1, task["description"], task["priority"]]
		task_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		task_item.add_child(task_label)
		
		# Create
		var complete_button = Button.new()
		complete_button.text = ""
		complete_button.pressed.connect(_on_complete_task.bind(i))
		task_item.add_child(complete_button)
		
		# Create
		var delete_button = Button.new()
		delete_button.text = ""
		delete_button.pressed.connect(_on_delete_task.bind(i))
		task_item.add_child(delete_button)
		
		# Add
		task_container.add_child(task_item)
		
	# Check
	_check_daily_task_refresh(selected_character)

# Add
func _on_add_task():
	var character_selector = task_popup.get_node("VBoxContainer/CharacterSelector")
	if character_selector.selected < 0 or character_selector.selected >= all_characters.size():
		return
		
	var selected_character = all_characters[character_selector.selected]
	
	# Get
	var task_input = task_popup.get_node("VBoxContainer/AddTaskContainer/TaskInput")
	var priority_slider = task_popup.get_node("VBoxContainer/AddTaskContainer/PriorityContainer/PrioritySlider")
	
	var task_description = task_input.text.strip_edges()
	var priority = int(priority_slider.value)
	
	if task_description.is_empty():
		return
		
	# Create
	var new_task = {
		"description": task_description,
		"priority": priority,
		"created_at": Time.get_unix_time_from_system(),
		"completed": false
	}
	
	# Add
	var tasks = selected_character.get_meta("tasks", [])
	tasks.append(new_task)
	selected_character.set_meta("tasks", tasks)
	
	# Clear
	task_input.text = ""
	priority_slider.value = 5
	
	# UpdateUI
	_update_task_list()
	
	# Add
	var current_time = Time.get_datetime_dict_from_system()
	var time_str = "%04d-%02d-%02d %02d:%02d" % [
		current_time.year, current_time.month, current_time.day,
		current_time.hour, current_time.minute
	]
	var memory_text = "：%s（：%d/10）" % [task_description, priority]
	
	# MemoryManager
	MemoryManager.add_memory(selected_character, memory_text, MemoryManager.MemoryType.TASK, MemoryManager.MemoryImportance.NORMAL)
	
	# ，
	if selected_character == selected_character:
		_update_character_detail()

# 
func _on_complete_task(task_index):
	var character_selector = task_popup.get_node("VBoxContainer/CharacterSelector")
	if character_selector.selected < 0 or character_selector.selected >= all_characters.size():
		return
		
	var selected_character = all_characters[character_selector.selected]
	
	# Get
	var character_data = selected_character.get_meta("character_data", {})
	var tasks = character_data.get("tasks", [])
	
	if task_index < 0 or task_index >= tasks.size():
		return
		
	# 
	var task = tasks[task_index]
	task["completed"] = true
	task["completed_at"] = Time.get_unix_time_from_system()
	
	# Add
	var memory_text = "：%s" % [task["description"]]
	
	# MemoryManager
	MemoryManager.add_memory(selected_character, memory_text, MemoryManager.MemoryType.TASK, MemoryManager.MemoryImportance.NORMAL)
	
	# 
	tasks.remove_at(task_index)
	character_data["tasks"] = tasks
	selected_character.set_meta("character_data", character_data)
	
	# UpdateUI
	_update_task_list()
	
	# ，
	if selected_character == selected_character:
		_update_character_detail()

# Delete
func _on_delete_task(task_index):
	var character_selector = task_popup.get_node("VBoxContainer/CharacterSelector")
	if character_selector.selected < 0 or character_selector.selected >= all_characters.size():
		return
		
	var selected_character = all_characters[character_selector.selected]
	
	# Get
	var character_data = selected_character.get_meta("character_data", {})
	var tasks = character_data.get("tasks", [])
	
	if task_index < 0 or task_index >= tasks.size():
		return
		
	# 
	tasks.remove_at(task_index)
	character_data["tasks"] = tasks
	selected_character.set_meta("character_data", character_data)
	
	# UpdateUI
	_update_task_list()

# 
func _on_refresh_tasks():
	var character_selector = task_popup.get_node("VBoxContainer/CharacterSelector")
	if character_selector.selected < 0 or character_selector.selected >= all_characters.size():
		return
		
	var selected_character = all_characters[character_selector.selected]
	
	# 
	_refresh_daily_tasks(selected_character)
	
	# UpdateUI
	_update_task_list()

# Check
func _check_daily_task_refresh(character_node):
	if not character_node:
		return
		
	# Get
	var character_data = character_node.get_meta("character_data", {})
	
	# Get
	var last_refresh = character_data.get("last_task_refresh", 0)
	var current_time = Time.get_unix_time_from_system()
	
	# Calculate（）
	var time_diff = current_time - last_refresh
	
	# 24（86400），
	if time_diff >= 86400:
		_refresh_daily_tasks(character_node)

# 
func _refresh_daily_tasks(character_node):
	if not character_node:
		return
		
	# Get
	var character_data = character_node.get_meta("character_data", {})
	
	# Get
	var tasks = character_data.get("tasks", [])
	
	# 
	var incomplete_tasks = []
	for task in tasks:
		if not task.get("completed", false):
			incomplete_tasks.append(task)
			
	# （）
	incomplete_tasks.sort_custom(func(a, b): return a["priority"] > b["priority"])
	
	# 10，
	while incomplete_tasks.size() < 10:
		# Generate
		var new_task = _generate_random_task(character_node)
		incomplete_tasks.append(new_task)
		
	# Update
	character_data["tasks"] = incomplete_tasks
	
	# Update
	character_data["last_task_refresh"] = Time.get_unix_time_from_system()
	character_node.set_meta("character_data", character_data)
	
	# Add
	var memory_text = "，%d" % [incomplete_tasks.size()]
	
	# MemoryManager
	MemoryManager.add_memory(character_node, memory_text, MemoryManager.MemoryType.TASK, MemoryManager.MemoryImportance.NORMAL)

# Generate
func _generate_random_task(character_node):
	if not character_node:
		return null
		
	# 
	var tasks_pool = [
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		"",
		""
	]
	
	# 
	var random_task = tasks_pool[randi() % tasks_pool.size()]
	
	# （1-10）
	var random_priority = randi() % 10 + 1
	
	# Create
	return {
		"description": random_task,
		"priority": random_priority,
		"created_at": Time.get_unix_time_from_system(),
		"completed": false
	}

# Update
func _update_task_detail():
	if not selected_character:
		return
		
	# Clear
	_clear_children(task_detail_list)
	
	# Get
	var character_data = selected_character.get_meta("character_data", {})
	var tasks = character_data.get("tasks", [])
	
	if tasks.is_empty():
		var no_task_label = Label.new()
		no_task_label.text = ""
		task_detail_list.add_child(no_task_label)
		return
		
	# （）
	tasks.sort_custom(func(a, b): return a["priority"] > b["priority"])
	
	# 
	var stats_label = Label.new()
	stats_label.text = "：%d" % tasks.size()
	stats_label.add_theme_font_size_override("font_size", 14)
	task_detail_list.add_child(stats_label)
	
	# Add
	var separator = HSeparator.new()
	task_detail_list.add_child(separator)
	
	# 5
	var display_count = min(5, tasks.size())
	for i in range(display_count):
		var task = tasks[i]
		
		# Create
		var task_container = VBoxContainer.new()
		task_container.add_theme_constant_override("separation", 2)
		
		# 
		var task_title = Label.new()
		task_title.text = "%d. %s" % [i + 1, task["description"]]
		task_title.add_theme_font_size_override("font_size", 12)
		task_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		task_container.add_child(task_title)
		
		# 
		var task_info = Label.new()
		var priority_text = "：%d/10" % task["priority"]
		
		# Add
		var created_time = Time.get_datetime_dict_from_unix_time(task["created_at"])
		var time_str = "%02d-%02d %02d:%02d" % [created_time.month, created_time.day, created_time.hour, created_time.minute]
		priority_text += " | ：%s" % time_str
		
		task_info.text = priority_text
		task_info.add_theme_font_size_override("font_size", 10)
		task_info.modulate = Color(0.7, 0.7, 0.7)
		task_container.add_child(task_info)
		
		# Add
		task_detail_list.add_child(task_container)
		
		# Add（）
		if i < display_count - 1:
			var task_separator = HSeparator.new()
			task_detail_list.add_child(task_separator)
			
	# ，
	if tasks.size() > display_count:
		var more_label = Label.new()
		more_label.text = "... %d " % (tasks.size() - display_count)
		more_label.add_theme_font_size_override("font_size", 10)
		more_label.modulate = Color(0.6, 0.6, 0.6)
		more_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		task_detail_list.add_child(more_label)

# Update
func _on_priority_changed(value):
	var priority_value_label = task_popup.get_node("VBoxContainer/AddTaskContainer/PriorityContainer/PriorityValueLabel")
	priority_value_label.text = "%d/10" % int(value)

func _input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_F1:
			# CheckUI
			var settings_ui_visible = false
			var settings = get_node_or_null("/root/GlobalSettings")
			if settings != null and settings.has_method("is_settings_visible"):
				settings_ui_visible = settings.is_settings_visible()
			
			if not settings_ui_visible:
				_toggle_ui(!ui_visible)

# 
func _on_background_pressed():
	background_popup.popup_centered()
	_init_background_popup()

# Initialize
func _init_background_popup():
	# Initialize
	var map_selector = background_popup.get_node("VBoxContainer/MapSelectionContainer/MapSelector")
	map_selector.clear()
	var available_maps = BackgroundStoryManager.get_available_maps()
	for map_name in available_maps:
		map_selector.add_item(map_name)
	
	# Settings
	var current_map = BackgroundStoryManager.get_current_map_name()
	for i in range(map_selector.get_item_count()):
		if map_selector.get_item_text(i) == current_map:
			map_selector.selected = i
			break
	
	# Connect
	if not map_selector.item_selected.is_connected(_on_map_selected):
		map_selector.item_selected.connect(_on_map_selected)
	
	# Connectbutton signal
	var add_rule_button = background_popup.get_node("VBoxContainer/AddRuleContainer/AddRuleButton")
	var clear_rules_button = background_popup.get_node("VBoxContainer/ButtonContainer/ClearRulesButton")
	var refresh_button = background_popup.get_node("VBoxContainer/ButtonContainer/RefreshButton")
	var close_button = background_popup.get_node("VBoxContainer/ButtonContainer/CloseButton")
	var add_rule_input = background_popup.get_node("VBoxContainer/AddRuleContainer/AddRuleInput")
	
	if not add_rule_button.pressed.is_connected(_on_add_rule_pressed):
		add_rule_button.pressed.connect(_on_add_rule_pressed)
	if not clear_rules_button.pressed.is_connected(_on_clear_rules_pressed):
		clear_rules_button.pressed.connect(_on_clear_rules_pressed)
	if not refresh_button.pressed.is_connected(_on_refresh_background_pressed):
		refresh_button.pressed.connect(_on_refresh_background_pressed)
	if not close_button.pressed.is_connected(func(): background_popup.hide()):
		close_button.pressed.connect(func(): background_popup.hide())
	if not add_rule_input.text_submitted.is_connected(_on_rule_input_submitted):
		add_rule_input.text_submitted.connect(_on_rule_input_submitted)
	
	# 
	_refresh_background_display()

# 
func _on_map_selected(index: int):
	var map_selector = background_popup.get_node("VBoxContainer/MapSelectionContainer/MapSelector")
	var selected_map = map_selector.get_item_text(index)
	BackgroundStoryManager.set_background(selected_map)
	_refresh_background_display()

# 
func _refresh_background_display():
	# Update
	var map_info_label = background_popup.get_node("VBoxContainer/BackgroundInfoContainer/MapInfoLabel")
	var company_info_label = background_popup.get_node("VBoxContainer/BackgroundInfoContainer/CompanyInfoLabel")
	
	map_info_label.text = "：" + BackgroundStoryManager.get_current_map_name()
	company_info_label.text = "：" + BackgroundStoryManager.get_current_company_name()
	
	# Update
	_update_preset_rules_display()
	
	# Update
	_update_custom_rules_display()

# Update
func _update_preset_rules_display():
	var preset_rules_list = background_popup.get_node("VBoxContainer/PresetRulesContainer/PresetRulesScroll/PresetRulesList")
	
	# Clear
	for child in preset_rules_list.get_children():
		child.queue_free()
	
	# Add
	var preset_rules = BackgroundStoryManager.get_preset_rules()
	for i in range(preset_rules.size()):
		var rule = preset_rules[i]
		var rule_label = Label.new()
		rule_label.text = "%d. %s" % [i + 1, rule]
		rule_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rule_label.add_theme_color_override("font_color", Color.CYAN)
		preset_rules_list.add_child(rule_label)

# Update
func _update_custom_rules_display():
	var custom_rules_list = background_popup.get_node("VBoxContainer/CustomRulesContainer/CustomRulesScroll/CustomRulesList")
	
	# Clear
	for child in custom_rules_list.get_children():
		child.queue_free()
	
	# Add
	var custom_rules = BackgroundStoryManager.get_custom_rules()
	for i in range(custom_rules.size()):
		var rule = custom_rules[i]
		
		# Create
		var rule_container = HBoxContainer.new()
		
		# 
		var rule_label = Label.new()
		rule_label.text = "%d. %s" % [i + 1, rule]
		rule_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rule_label.add_theme_color_override("font_color", Color.YELLOW)
		rule_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		
		# Delete
		var delete_button = Button.new()
		delete_button.text = ""
		delete_button.size_flags_horizontal = Control.SIZE_SHRINK_END
		delete_button.pressed.connect(func(): _on_delete_rule_pressed(i))
		
		rule_container.add_child(rule_label)
		rule_container.add_child(delete_button)
		custom_rules_list.add_child(rule_container)

# Add
func _on_add_rule_pressed():
	var add_rule_input = background_popup.get_node("VBoxContainer/AddRuleContainer/AddRuleInput")
	var rule_text = add_rule_input.text.strip_edges()
	if rule_text.is_empty():
		return
	
	if BackgroundStoryManager.add_custom_rule(rule_text):
		add_rule_input.text = ""
		_update_custom_rules_display()

# 
func _on_rule_input_submitted(text: String):
	_on_add_rule_pressed()

# Delete
func _on_delete_rule_pressed(index: int):
	if BackgroundStoryManager.remove_custom_rule(index):
		_update_custom_rules_display()

# Clear
func _on_clear_rules_pressed():
	# 
	var dialog = AcceptDialog.new()
	dialog.dialog_text = "？。"
	dialog.title = ""
	
	# Add
	dialog.add_cancel_button("")
	
	get_tree().current_scene.add_child(dialog)
	dialog.popup_centered()
	
	# Connect
	dialog.confirmed.connect(func():
		BackgroundStoryManager.clear_custom_rules()
		_update_custom_rules_display()
		dialog.queue_free()
	)
	
	# Connect
	dialog.canceled.connect(func():
		dialog.queue_free()
	)

# 
func _on_refresh_background_pressed():
	_refresh_background_display()

# Clear（CharacterManager）
func clear_character_selection():
	selected_character = null
	# Clear
	if character_list:
		character_list.deselect_all()
	# Update
	_update_character_detail()
