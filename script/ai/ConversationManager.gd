extends RefCounted
class_name ConversationManager

# conversation participant
var speaker: CharacterBody2D
var listener: CharacterBody2D
var conversation_id: String
var is_active: bool = false

# 
var dialog_bubble_scene = preload("res://scene/UI/DialogBubble.tscn")
var chat_history_scene = preload("res://scene/ChatHistory.tscn")

# AIrelated script reference
var MemoryManager = preload("res://script/ai/memory/MemoryManager.gd")
var BackgroundStoryManager = preload("res://script/ai/background_story/BackgroundStoryManager.gd")

# HTTPrequest object
var http_request: HTTPRequest

# Signal
signal conversation_ended(conversation_id: String)
signal dialog_generated(speaker_name: String, dialog_text: String)

func _init(p_speaker: CharacterBody2D, p_listener: CharacterBody2D):
	speaker = p_speaker
	listener = p_listener
	conversation_id = generate_conversation_id()
	is_active = true
	
	# EnsureChatHistory
	if not speaker.has_node("ChatHistory"):
		var chat_history = chat_history_scene.instantiate()
		speaker.add_child(chat_history)
	
	# EnsureChatHistory
	if not listener.has_node("ChatHistory"):
		var chat_history = chat_history_scene.instantiate()
		listener.add_child(chat_history)

func generate_conversation_id() -> String:
	return "%s_%s_%d" % [speaker.name, listener.name, Time.get_unix_time_from_system()]

# Start
func start_conversation():
	if not is_active:
		return
	
	print("[ConversationManager] ：%s <-> %s" % [speaker.name, listener.name])
	await generate_dialog()

# End
func end_conversation():
	if not is_active:
		return
	
	print("[ConversationManager] ：%s" % conversation_id)
	
	# Save
	if speaker and speaker.has_node("ChatHistory"):
		var history_node = speaker.get_node("ChatHistory")
		history_node.save_history()
	
	if listener and listener.has_node("ChatHistory"):
		var history_node = listener.get_node("ChatHistory")
		history_node.save_history()
	
	# Clean upHTTP
	if http_request and is_instance_valid(http_request):
		http_request.queue_free()
	
	is_active = false
	conversation_ended.emit(conversation_id)

# Generate
func generate_dialog():
	if not is_active:
		return
	
	print("\n[] ")
	print("[] ：", speaker.name)
	print("[] ：", listener.name)
	
	# Get
	var speaker_personality = CharacterPersonality.get_personality(speaker.name)
	var listener_personality = CharacterPersonality.get_personality(listener.name)
	
	# Get（）
	var speaker_status = get_character_status_info(speaker)
	
	# Get
	var company_basic_info = get_company_basic_info()
	var company_info = get_company_employees_info()
	
	# Get
	var speaker_tasks = get_character_tasks(speaker)
	
	# Get
	var chat_history = ""
	if speaker.has_node("ChatHistory"):
		var history_node = speaker.get_node("ChatHistory")
		chat_history = history_node.get_recent_conversation_with(listener.name, 5)
	
	# prompt（）
	var prompt = build_dialog_prompt(speaker_personality, listener_personality, 
									 speaker_status, "", company_basic_info, company_info, 
									 speaker_tasks, chat_history)
	
	print("[] prompt：\n", prompt)
	
	# APIManager
	var api_manager = null
	var main_loop = Engine.get_main_loop() as SceneTree
	if main_loop and main_loop.root:
		api_manager = main_loop.root.get_node("APIManager")
	
	if not api_manager:
		print("[ConversationManager] APIManager")
		return
	
	http_request = await api_manager.generate_dialog(prompt)
	
	# Connect
	if http_request and not http_request.request_completed.is_connected(_on_request_completed):
		http_request.request_completed.connect(_on_request_completed)

# 
func build_dialog_prompt(speaker_personality: Dictionary, listener_personality: Dictionary,
						 speaker_status: String, listener_status: String, 
						 company_basic_info: String, company_info: String, speaker_tasks: String, 
						 chat_history: String) -> String:
	
	# Get
	var background_prompt = BackgroundStoryManager.generate_background_prompt()
	
	var prompt = "，%s。：%s。：%s。：%s。" % [
		speaker.name,
		speaker_personality["position"],
		speaker_personality["personality"],
		speaker_personality["speaking_style"]
	]
	
	# Add
	if not background_prompt.is_empty():
		prompt += "\n\n" + background_prompt
	
	# Add
	prompt += company_basic_info
	prompt += company_info
	
	# Add（）
	prompt += speaker_status
	
	# Add
	prompt += speaker_tasks
	
	# Add（）
	prompt += "\n\n%s。%s：%s。%s：%s。" % [
		listener.name,
		listener.name,
		listener_personality["position"],
		listener.name,
		listener_personality["personality"]
	]
	
	# ：（），
	
	# Add
	if chat_history != "":
		prompt += "\n\n：\n" + chat_history
	
	# Add
	prompt += "\n\n、、、，。"
	prompt += "\n："
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- ，"
	prompt += "\n- ,。"
	prompt += "\n- ，"
	prompt += "\n- 1-3，30"
	prompt += "\n- ，、"
	prompt += "\n- ，'：'"
	
	return prompt

# HTTP
func _on_request_completed(result, response_code, headers, body):
	if not is_active:
		return
	
	print("\n[] API")
	print("[] ：", response_code)
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[] HTTP，：", result)
		return
	

	
	var response = JSON.parse_string(body.get_string_from_utf8())
	var dialog_text = ""
	
	# Get
	var settings_manager = null
	var main_loop = Engine.get_main_loop() as SceneTree
	if main_loop and main_loop.root:
		settings_manager = main_loop.root.get_node("SettingsManager")
	
	if not settings_manager:
		print("[ConversationManager] SettingsManager")
		return
	var current_settings = settings_manager.get_settings()
	
	# APIConfig
	dialog_text = APIConfig.parse_response(current_settings.api_type, response)
	if dialog_text == "":
		print("[] ")
		return
	
	# Create
	var dialog_bubble = dialog_bubble_scene.instantiate()
	Engine.get_main_loop().root.add_child(dialog_bubble)
	# Settings，
	dialog_bubble.target_node = speaker
	dialog_bubble.show_dialog(dialog_text)
	print("[] ：", dialog_text)
	
	# SaveChatHistory
	# Format：": "
	var formatted_message = speaker.name + ": " + dialog_text
	
	if speaker.has_node("ChatHistory"):
		var speaker_history = speaker.get_node("ChatHistory")
		speaker_history.add_message(listener.name, formatted_message)
		print("")
	
	if listener.has_node("ChatHistory"):
		var listener_history = listener.get_node("ChatHistory")
		listener_history.add_message(speaker.name, formatted_message)
		print("")
	
	# Emit
	dialog_generated.emit(speaker.name, dialog_text)
	
	# 
	if listener and is_active:
		# 
		var temp = speaker
		speaker = listener
		listener = temp
		# Generate
		await generate_dialog()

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
	var relations = character.get_meta("relations", {})
	
	var status_info = "\n\n【】"
	status_info += "\n💰 ：%d" % money
	status_info += "\n😊 ：%s" % mood
	status_info += "\n❤️ ：%s" % health
	
	# MemoryManager
	status_info += "\n\n【】"
	var memory_manager = MemoryManager.new()
	var memory_text = memory_manager.get_formatted_memories_for_prompt(character)
	# Remove，
	if memory_text.begins_with("\n\n："):
		memory_text = memory_text.substr(8)  # Remove"\n\n："
	status_info += memory_text
	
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

# Get
func get_character_tasks(character: CharacterBody2D) -> String:
	var speaker_tasks = ""
	var speaker_metadata = character.get_meta("character_data", {})
	var tasks = speaker_metadata.get("tasks", [])
	if tasks.size() > 0:
		# Get
		var active_tasks = []
		for task in tasks:
			if not task.get("completed", false):
				active_tasks.append(task)
		
		if active_tasks.size() > 0:
			# ，
			active_tasks.sort_custom(func(a, b): return a.priority > b.priority)
			var current_task = active_tasks[0]
			speaker_tasks = "\n\n：%s（：%d）" % [current_task.description, current_task.priority]
			if active_tasks.size() > 1:
				speaker_tasks += "\n%d。" % (active_tasks.size() - 1)
	
	return speaker_tasks
