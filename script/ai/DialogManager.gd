extends Node

# dialog service instance
var dialog_service: DialogService

# current settings（SettingsManager）
var current_settings = {}

# compatibility variable（）
var current_speaker: CharacterBody2D = null
var current_listener: CharacterBody2D = null
var is_in_conversation = false

func _ready():
	# Create
	dialog_service = DialogService.new()
	add_child(dialog_service)
	
	# Connect
	dialog_service.conversation_started.connect(_on_conversation_started)
	dialog_service.conversation_ended.connect(_on_conversation_ended)
	dialog_service.dialog_generated.connect(_on_dialog_generated)
	
	set_process_input(true)
	
	# Connect
	SettingsManager.settings_changed.connect(_on_settings_changed)
	current_settings = SettingsManager.get_settings()
	print("[DialogManager] ")

# Get
func get_company_employees_info() -> String:
	var employees_info = "\n\n："
	
	# CharacterPersonality
	for character_name in CharacterPersonality.PERSONALITY_CONFIG:
		var personality = CharacterPersonality.PERSONALITY_CONFIG[character_name]
		employees_info += "\n- " + character_name + "：" + personality["position"]
	
	employees_info += "\n：，，。"
	return employees_info

# Get
func get_company_basic_info() -> String:
	var company_info = "\n\n："
	company_info += "\n《CountSheep》。"
	company_info += "\n：Can't Sleep? Count Sheep"
	company_info += "\n：，。"
	company_info += "\n，。"
	return company_info

# Get
func get_character_status_info(character: CharacterBody2D) -> String:
	if not character:
		return "\n。"
	
	# 
	var money = character.get_meta("money", 0)
	var mood = character.get_meta("mood", "")
	var health = character.get_meta("health", "")
	var memories = character.get_meta("memories", [])
	var relations = character.get_meta("relations", {})
	
	var status_info = "\n\n【】"
	status_info += "\n💰 ：%d" % money
	status_info += "\n😊 ：%s" % mood
	status_info += "\n❤️ ：%s" % health
	
	status_info += "\n\n【】"
	if memories.size() > 0:
		for i in range(min(3, memories.size())):
			status_info += "\n- " + memories[i]
	else:
		status_info += "\n- "
	
	status_info += "\n\n【】"
	if relations.size() > 0:
		for person_name in relations:
			var relation = relations[person_name]
			var emotion_type = relation["type"] if relation.has("type") else ""
			var strength = relation["strength"] if relation.has("strength") else 0
			status_info += "\n- %s：%s (：%d)" % [person_name, emotion_type, strength]
	else:
		status_info += "\n- "
	
	return status_info

# Handle
func _input(event):
	if event.is_action_pressed("start_dialog"):  # T
		# ，is_in_conversation
		_try_start_conversation()
	elif event.is_action_pressed("end_dialog"):  # L
		# End，
		_end_current_character_conversation()
	elif event.is_action_pressed("ui_cancel"):  # ESC
		# 
		var settings_ui = get_node_or_null("/root/Office/SettingsUI")
		if settings_ui:
			settings_ui.toggle_settings_ui()

# try to start conversation
func _try_start_conversation():
	# Get
	var character_manager = get_node("/root/CharacterManager")
	if not character_manager or not character_manager.current_character:
		return
	
	# Get
	var nearby_character = character_manager.get_nearby_character(character_manager.current_character)
	if nearby_character:
		# 
		var success = dialog_service.try_start_conversation(character_manager.current_character, nearby_character)
		if success:
			print("[DialogManager] ")
			# 
			_add_memory_to_current_character(character_manager.current_character, "%s。" % nearby_character.name)
			# 
			_add_memory_to_current_character(nearby_character, "%s。" % character_manager.current_character.name)
		else:
			print("[DialogManager] ")

# End
func _end_current_character_conversation():
	var character_manager = get_node("/root/CharacterManager")
	if not character_manager or not character_manager.current_character:
		print("[DialogManager] ")
		return
	# ，
	var current_character = character_manager.current_character
	var active_conversations = dialog_service.get_active_conversations_info()
	
	for conversation_info in active_conversations:
		var speaker_name = conversation_info["speaker"]
		var listener_name = conversation_info["listener"]
		
		# ，
		if speaker_name == current_character.name or listener_name == current_character.name:
			_add_conversation_memory_to_participants(speaker_name, listener_name, "")
   
	# End
	dialog_service.end_character_conversations(current_character)
	print("[DialogManager] ")

# End（）
func _end_conversation():
	# ，
	if dialog_service.get_active_conversation_count() > 0:
		dialog_service.cleanup_all_conversations()
		print("[DialogManager] ")
	else:
		print("[DialogManager] ")

# FindNPC
func _find_nearest_npc(player: Node2D) -> Node2D:
	var npcs = get_tree().get_nodes_in_group("npc")
	var nearest_distance = INF
	var nearest_npc = null
	
	for npc in npcs:
		var distance = player.global_position.distance_to(npc.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_npc = npc
	
	return nearest_npc

# Check
func _is_in_range(node1: Node2D, node2: Node2D) -> bool:
	var max_dialog_distance = 100  # 
	return node1.global_position.distance_to(node2.global_position) <= max_dialog_distance

# Settings
func _on_settings_changed(new_settings: Dictionary):
	current_settings = new_settings.duplicate()
	print("[DialogManager]  - API：", current_settings.api_type, "，：", current_settings.model)

# 
func _on_conversation_started(conversation_id: String, speaker_name: String, listener_name: String):
	print("[DialogManager] ：%s <-> %s (ID: %s)" % [speaker_name, listener_name, conversation_id])
	
	# Add
	_add_conversation_memory_to_participants(speaker_name, listener_name, "")
	
	# Updatecompatibility variable（）
	var conversations = dialog_service.get_active_conversations_info()
	if conversations.size() > 0:
		is_in_conversation = true
		# conversation participant，，
		# 

func _on_conversation_ended(conversation_id: String):
	print("[DialogManager] ：%s" % conversation_id)
	
	# Get
	_add_conversation_end_memory(conversation_id)
	
	# Updatecompatibility variable
	if dialog_service.get_active_conversation_count() == 0:
		is_in_conversation = false
		current_speaker = null
		current_listener = null

func _on_dialog_generated(conversation_id: String, speaker_name: String, dialog_text: String):
	print("[DialogManager] ：%s ：%s" % [speaker_name, dialog_text])

# Add
func get_active_conversation_count() -> int:
	return dialog_service.get_active_conversation_count() if dialog_service else 0

func get_active_conversations_info() -> Array:
	return dialog_service.get_active_conversations_info() if dialog_service else []

func is_character_in_conversation(character: CharacterBody2D) -> bool:
	return dialog_service.is_character_in_conversation(character) if dialog_service else false

func end_character_conversations(character: CharacterBody2D):
	if dialog_service:
		dialog_service.end_character_conversations(character)

# Add
func _add_conversation_memory_to_participants(speaker_name: String, listener_name: String, action: String):
	# Get
	var speaker_node = _find_character_by_name(speaker_name)
	var listener_node = _find_character_by_name(listener_name)
	
	# 
	if speaker_node:
		_add_memory_to_character(speaker_node, "%s%s。" % [listener_name, action])
	
	# 
	if listener_node:
		_add_memory_to_character(listener_node, "%s%s。" % [speaker_name, action])

# Add
func _add_conversation_end_memory(conversation_id: String):
	# （）
	var conversations_info = dialog_service.get_active_conversations_info()
	for conversation_info in conversations_info:
		if conversation_info["id"] == conversation_id:
			var speaker_name = conversation_info["speaker"]
			var listener_name = conversation_info["listener"]
			_add_conversation_memory_to_participants(speaker_name, listener_name, "")
			break

# Root
func _find_character_by_name(character_name: String) -> CharacterBody2D:
	var characters = get_tree().get_nodes_in_group("controllable_characters")
	for character in characters:
		if character.name == character_name:
			return character
	return null

# Add
func _add_memory_to_character(character_node: CharacterBody2D, content: String):
	if not character_node:
		return
	
	# Getcharacter_data
	var metadata = character_node.get_meta("character_data", {})
	if not metadata.has("memories"):
		metadata["memories"] = []
	
	# Add（，_add_memory_to_current_character）
	metadata["memories"].append({
		"content": content,
		"timestamp": Time.get_unix_time_from_system()
	})
	character_node.set_meta("character_data", metadata)
	
	# Get
	var current_time = Time.get_datetime_dict_from_system()
	var time_str = "%04d-%02d-%02d %02d:%02d" % [
		current_time.year, current_time.month, current_time.day,
		current_time.hour, current_time.minute
	]
	
	print("[DialogManager] %s：[%s] %s" % [character_node.name, time_str, content])

# Add（AIAgent_add_memory）
func _add_memory_to_current_character(target_character, content: String):
	var metadata = target_character.get_meta("character_data", {})
	if not metadata.has("memories"):
		metadata["memories"] = []
	metadata["memories"].append({
		"content": content,
		"timestamp": Time.get_unix_time_from_system()
	})
	target_character.set_meta("character_data", metadata)
	print("[DialogManager] %s：%s" % [target_character.name, content])
