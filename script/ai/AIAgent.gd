extends Node

class_name AIAgent

# 
const PERCEPTION_RADIUS = 200

# 
enum State {
	IDLE,
	MOVING,
	TALKING
}

# 
var current_state = State.IDLE

# 
var is_player_controlled = false

# node reference
@onready var character = get_parent()
@onready var character_controller = character
@onready var dialog_manager = get_node("/root/DialogManager")
@onready var character_manager = get_node("/root/CharacterManager")

# ，AI
var decision_timer: Timer

# 
@onready var api_manager = get_node("/root/APIManager")

# Add
@onready var room_manager = get_node("/root/Office/RoomManager")

func _ready():
	# Create
	decision_timer = Timer.new()
	decision_timer.wait_time = 60  # 1
	decision_timer.one_shot = false
	add_child(decision_timer)
	decision_timer.timeout.connect(_on_decision_timer_timeout)
	decision_timer.start()
	
	# Create，10
	var initial_delay = Timer.new()
	initial_delay.wait_time = 10.0
	initial_delay.one_shot = true
	add_child(initial_delay)
	initial_delay.timeout.connect(func(): make_decision())
	initial_delay.start()

# 
func toggle_player_control(enabled: bool):
	is_player_controlled = enabled
	if enabled:
		# StopAI
		decision_timer.stop()
		current_state = State.IDLE
	else:
		# AI
		decision_timer.start()

# 
func _on_decision_timer_timeout():
	if not is_player_controlled:
		make_decision()

# Modify
func generate_scene_description() -> String:
	var description = ""
	# Get
	var current_room = room_manager.get_current_room(room_manager.rooms, character.global_position)
	if current_room:
		description += "" + current_room.name + "。"
		description += "\n" + current_room.description
	
	# Get
	var environment_info = get_environment_info()
	description += "\n" + environment_info
	
	# Get
	var room_objects = get_room_objects(current_room)
	var room_characters = get_room_characters(current_room)
	
	# Add
	if room_objects.size() > 0:
		description += "\n："
		for obj in room_objects:
			var item_info = get_object_info(obj)
			description += "\n- " + item_info
	
	# Add
	if room_characters.size() > 0:
		description += "\n："
		for char in room_characters:
			# Get
			var char_personality = CharacterPersonality.get_personality(char.name)
			var position = char_personality.get("position", "")
			
			description += "\n- " + char.name + "（" + position + "）"
			if char.has_method("get_current_state"):
				description += " - ：" + char.get_current_state()
	
	# Add
	description += "\n\n："
	for room_name in room_manager.rooms:
		var room = room_manager.rooms[room_name]
		var distance = character.global_position.distance_to(room.position)
		# Calculate
		var left = room.position.x - room.size.x / 2
		var right = room.position.x + room.size.x / 2
		var top = room.position.y - room.size.y / 2
		var bottom = room.position.y + room.size.y / 2
		
		description += "\n- " + room.name + "："
		description += "(" + str(int(room.position.x)) + ", " + str(int(room.position.y)) + ")"
		description += "，[:" + str(int(left)) + ", :" + str(int(right)) + ", :" + str(int(top)) + ", :" + str(int(bottom)) + "]"
		description += "，" + str(int(distance)) + ""
		description += "，:" + get_direction_description(character.global_position, room.position)
		
		# Add
		var room_chars = get_room_characters(room)
		if room_chars.size() > 0:
			description += "，："
			for i in range(room_chars.size()):
				var char = room_chars[i]
				var char_personality = CharacterPersonality.get_personality(char.name)
				var position = char_personality.get("position", "")
				if i > 0:
					description += "、"
				description += char.name + "(" + position + ")"
	
	return description

# Get
func get_room_objects(room: RoomData) -> Array:
	var room_objects = []
	var objects = get_tree().get_nodes_in_group("interactable")
	
	for obj in objects:
		if room and room_manager.is_position_in_room(obj.global_position, room):
			room_objects.append(obj)
	
	return room_objects

# Get
func get_room_characters(room: RoomData) -> Array:
	var room_characters = []
	var characters = get_tree().get_nodes_in_group("character")
	
	for char in characters:
		if char != character and room and room_manager.is_position_in_room(char.global_position, room):
			room_characters.append(char)
	
	return room_characters

# Get
func get_direction_description(from_pos: Vector2, to_pos: Vector2) -> String:
	var direction = to_pos - from_pos
	var angle = rad_to_deg(direction.angle())
	
	if angle >= -22.5 and angle < 22.5:
		return ""
	elif angle >= 22.5 and angle < 67.5:
		return ""
	elif angle >= 67.5 and angle < 112.5:
		return ""
	elif angle >= 112.5 and angle < 157.5:
		return ""
	elif angle >= 157.5 or angle < -157.5:
		return ""
	elif angle >= -157.5 and angle < -112.5:
		return ""
	elif angle >= -112.5 and angle < -67.5:
		return ""
	else:
		return ""

# Get
func get_environment_info() -> String:
	# Get
	var current_scene = get_tree().current_scene.name
	var environment_info = ""
	
	# Root
	match current_scene:
		"Office":
			environment_info = "，、。，。"
		"School":
			environment_info = "。"
		"Jail":
			environment_info = "。"
		_:
			# 
			environment_info = "。"
	
	# Add
	var time = Time.get_time_dict_from_system()
	var hour = time.hour
	var time_description = ""
	
	if hour >= 6 and hour < 9:
		time_description = "，。"
	elif hour >= 9 and hour < 12:
		time_description = "，。"
	elif hour >= 12 and hour < 14:
		time_description = "，。"
	elif hour >= 14 and hour < 18:
		time_description = "，。"
	elif hour >= 18 and hour < 21:
		time_description = "，。"
	else:
		time_description = "，。"
	
	environment_info += "\n" + time_description
	return environment_info

# Get
func get_object_info(obj: Node2D) -> String:
	var info = obj.name
	
	# Root
	if obj is StaticBody2D:
		# Check
		if "Chair" in obj.name or obj.is_in_group("chairs"):
			info += "（，）"
			# Check
			if obj.has_method("is_occupied") and obj.is_occupied():
				info += "，"
			else:
				info += "，"
		elif "Desk" in obj.name:
			info += "（，、）"
		elif "Computer" in obj.name:
			info += "（，、）"
		elif "Printer" in obj.name:
			info += "（，）"
		elif "CoffeeMachine" in obj.name:
			info += "（，）"
		elif "WaterDispenser" in obj.name:
			info += "（，）"
		elif "Sofa" in obj.name:
			info += "（，）"
		elif "Whiteboard" in obj.name:
			info += "（，）"
		elif "Bookshelf" in obj.name:
			info += "（，）"
		elif "FileCabinet" in obj.name:
			info += "（，）"
		elif "Plant" in obj.name:
			info += "（，）"
		else:
			# 
			info += "（）"
	
	# Add
	var distance = int(obj.global_position.distance_to(character.global_position))
	info += "，" + str(distance) + ""
	
	return info

# API
var waiting_responses = {}

# Get
func get_character_status_info(char_node = null) -> String:
	# ，
	var target_character = char_node if char_node else character
	var status_info = ""
	
	# 
	var money = target_character.get_meta("money", 0)
	var mood = target_character.get_meta("mood", "")
	var health = target_character.get_meta("health", "")
	
	status_info += "\n\n："
	status_info += "\n- ：" + str(money) + ""
	status_info += "\n- ：" + mood
	status_info += "\n- ：" + health
	
	# MemoryManager
	status_info += MemoryManager.get_formatted_memories_for_prompt(target_character)
	
	# 
	var relations = target_character.get_meta("relations", {})
	if relations.size() > 0:
		status_info += "\n\n："
		for target_name in relations:
			var relation = relations[target_name]
			var emotion_type = relation["type"] if relation.has("type") else ""
			var strength = relation["strength"] if relation.has("strength") else 0
			var strength_desc = ""
			if strength < -5:
				strength_desc = ""
			elif strength < 0:
				strength_desc = ""
			elif strength == 0:
				strength_desc = ""
			elif strength <= 5:
				strength_desc = ""
			else:
				strength_desc = ""
			
			status_info += "\n- " + target_name + "：" + strength_desc + emotion_type + "（：" + str(strength) + "）"
	
	return status_info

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
func get_character_task_info(char_node = null) -> String:
	# ，
	var target_character = char_node if char_node else character
	var task_info = ""
	
	# Get
	var tasks = target_character.get_meta("tasks", [])
	
	if tasks.is_empty():
		task_info += "\n\n："
		return task_info
		
	# （）
	tasks.sort_custom(func(a, b): return a["priority"] > b["priority"])
	
	task_info += "\n\n（）："
	
	# 3
	var display_count = min(3, tasks.size())
	for i in range(display_count):
		var task = tasks[i]
		task_info += "\n%d. %s（：%d/10）" % [i + 1, task["description"], task["priority"]]
		
	# ，
	if tasks.size() > display_count:
		task_info += "\n... %d " % (tasks.size() - display_count)
		
	task_info += "\n\n：。"
	
	# Check
	_check_and_refresh_daily_tasks(target_character)
	
	return task_info

# Check
func _check_and_refresh_daily_tasks(character_node):
	if not character_node:
		return
		
	# Get
	var last_refresh = character_node.get_meta("last_task_refresh", 0)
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
	var tasks = character_node.get_meta("tasks", [])
	
	# 
	var incomplete_tasks = []
	for task in tasks:
		if not task.get("completed", false):
			incomplete_tasks.append(task)
			
	# （）
	incomplete_tasks.sort_custom(func(a, b): return a["priority"] > b["priority"])
	
	# 3，
	while incomplete_tasks.size() < 3:
		# Generate
		var new_task = _generate_random_task(character_node)
		if new_task:
			incomplete_tasks.append(new_task)
		else:
			break
			
	# Update
	character_node.set_meta("tasks", incomplete_tasks)
	
	# Update
	character_node.set_meta("last_task_refresh", Time.get_unix_time_from_system())
	
	# Add
	var memory_text = "，%d。" % incomplete_tasks.size()
	MemoryManager.add_memory(character_node, memory_text, MemoryManager.MemoryType.TASK, MemoryManager.MemoryImportance.NORMAL)
	
	print("[AIAgent] %s ， %d " % [character_node.name, incomplete_tasks.size()])

# Generate
func _generate_random_task(character_node):
	if not character_node:
		return null
		
	# Get
	var personality = CharacterPersonality.get_personality(character_node.name)
	
	# Root
	var tasks_pool = []
	
	# 
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	tasks_pool.append("")
	
	# Root
	if personality["position"].to_lower().contains("") or personality["position"].to_lower().contains(""):
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
	elif personality["position"].to_lower().contains(""):
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
	elif personality["position"].to_lower().contains("") or personality["position"].to_lower().contains(""):
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
	elif personality["position"].to_lower().contains("") or personality["position"].to_lower().contains("HR"):
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
		tasks_pool.append("")
	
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

# Generate
func make_decision():
	# API，
	if character.name in waiting_responses and waiting_responses[character.name]:
		print("[AIAgent] %s API，" % character.name)
		return
	# ，
	if dialog_manager.is_character_in_conversation(character):
		print("[AIAgent] %s ，" % character.name)
		await make_conversation_decision()
		return
	
	# Check
	await _check_and_initialize_tasks()
	
	# Generate
	var scene_description = generate_scene_description()
	print("[AIAgent] %s ：\n%s" % [character.name, scene_description])
	
	# Get
	var personality = CharacterPersonality.get_personality(character.name)
	
	# Get
	var status_info = get_character_status_info(character)
	
	# Get
	var task_info = get_character_task_info(character)
	
	# prompt
	var prompt = "，%s。：%s。：%s。：%s。：%s。：%s。" % [
		character.name,
		personality["position"],
		personality["personality"],
		personality["speaking_style"],
		personality["work_duties"],
		personality["work_habits"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += status_info  # Add
	prompt += task_info   # Add
	prompt += "\n" + scene_description
	prompt += "\n、、（、、）、、、，。"
	prompt += "\n：："
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n\n，？："
	prompt += "\n1. （）"
	prompt += "\n2. （）"
	prompt += "\n12，。"
	
	# APIManagerAI
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# 
	# Disconnect，
	if http_request.request_completed.is_connected(_on_decision_request_completed):
		http_request.request_completed.disconnect(_on_decision_request_completed)
	
	# 
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_decision_request_completed(result, response_code, headers, body, character)
	)
	waiting_responses[character.name] = true

# HandleAPI
func _on_decision_request_completed(result, _response_code, headers, body, char_node = null):
	# ，
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP，：%s，" % [target_character.name, result])
		_execute_default_decision(target_character)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON，" % target_character.name)
		_execute_default_decision(target_character)
		return
	
	# APIConfig
	var decision = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if decision == "":
		print("[AIAgent] %s API，" % target_character.name)
		_execute_default_decision(target_character)
		return
	
	decision = decision.strip_edges()
	
	# Root
	print("[AIAgent] %s ：%s" % [target_character.name, decision])
	match decision:
		"1":  # 
			print("[AIAgent] %s " % target_character.name)
			await _adjust_tasks(target_character)
		"2":  # Continue
			print("[AIAgent] %s " % target_character.name)
			await _continue_current_task(target_character)
		_:
			print("[AIAgent] ：", decision)

# 
func make_conversation_decision():
	# API，
	if character.name in waiting_responses and waiting_responses[character.name]:
		print("[AIAgent] %s API，" % character.name)
		return
	
	# Get
	var conversation_partner = _get_conversation_partner(character)
	if not conversation_partner:
		print("[AIAgent] %s " % character.name)
		return
	
	# Get
	var chat_history = ""
	if character.has_node("ChatHistory"):
		var history_node = character.get_node("ChatHistory")
		chat_history = history_node.get_recent_conversation_with(conversation_partner.name, 10)
	
	# Get
	var personality = CharacterPersonality.get_personality(character.name)
	
	# Get
	var status_info = get_character_status_info(character)
	
	# Get
	var task_info = get_character_task_info(character)
	
	# prompt
	var prompt = "，%s。：%s。：%s。：%s。" % [
		character.name,
		personality["position"],
		personality["personality"],
		personality["speaking_style"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += status_info
	prompt += task_info
	
	# Add
	prompt += "\n\n%s。" % conversation_partner.name
	
	# Add
	if chat_history != "":
		prompt += "\n\n：\n" + chat_history
	else:
		prompt += "\n\n。"
	
	# Add
	prompt += "\n\n、、，："
	prompt += "\n- ，，"
	prompt += "\n- ，，"
	prompt += "\n\n："
	prompt += "\n1. （）"
	prompt += "\n2. （）"
	prompt += "\n12，。"
	
	# APIManagerAI
	var character_name = character.name if character else "Unknown"
	print(prompt)
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Connect
	if http_request.request_completed.is_connected(_on_conversation_decision_completed):
		http_request.request_completed.disconnect(_on_conversation_decision_completed)
	
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_conversation_decision_completed(result, response_code, headers, body, character, conversation_partner)
	)
	waiting_responses[character.name] = true

# HandleAPI
func _on_conversation_decision_completed(result, _response_code, headers, body, char_node, partner_node):
	# Reset
	waiting_responses[char_node.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP，：%s" % [char_node.name, result])
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % char_node.name)
		return
	
	# APIConfig
	var decision = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if decision == "":
		print("[AIAgent] %s API" % char_node.name)
		return
	
	decision = decision.strip_edges()
	
	# Root
	print("[AIAgent] %s ：%s" % [char_node.name, decision])
	match decision:
		"1":  # Continue
			print("[AIAgent] %s " % char_node.name)
			# ，
		"2":  # End
			print("[AIAgent] %s " % char_node.name)
			await _generate_farewell_message(char_node, partner_node)
		_:
			print("[AIAgent] ：", decision)

# Generate
func _generate_farewell_message(char_node, partner_node):
	# Get
	var personality = CharacterPersonality.get_personality(char_node.name)
	
	# Get
	var chat_history = ""
	if char_node.has_node("ChatHistory"):
		var history_node = char_node.get_node("ChatHistory")
		chat_history = history_node.get_recent_conversation_with(partner_node.name, 5)
	
	# prompt
	var prompt = "，%s。：%s。：%s。：%s。" % [
		char_node.name,
		personality["position"],
		personality["personality"],
		personality["speaking_style"]
	]
	
	prompt += "\n\n%s，。" % partner_node.name
	
	if chat_history != "":
		prompt += "\n\n：\n" + chat_history
	
	prompt += "\n\n。："
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- （1-2）"
	prompt += "\n- ，"
	prompt += "\n\n，。"
	
	# APIManager
	var character_name = char_node.name if char_node else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Connect
	if http_request.request_completed.is_connected(_on_farewell_message_completed):
		http_request.request_completed.disconnect(_on_farewell_message_completed)
	
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_farewell_message_completed(result, response_code, headers, body, char_node, partner_node)
	)
	waiting_responses[char_node.name] = true

# HandleAPI
func _on_farewell_message_completed(result, _response_code, headers, body, char_node, partner_node):
	# Reset
	waiting_responses[char_node.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP，：%s" % [char_node.name, result])
		# 
		_send_farewell_and_end_conversation(char_node, partner_node, "，，。")
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % char_node.name)
		_send_farewell_and_end_conversation(char_node, partner_node, "，，。")
		return
	
	# APIConfig
	var farewell_message = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if farewell_message == "":
		print("[AIAgent] %s API" % char_node.name)
		farewell_message = "，，。"
	
	farewell_message = farewell_message.strip_edges()
	print("[AIAgent] %s ：%s" % [char_node.name, farewell_message])
	
	# 
	_send_farewell_and_end_conversation(char_node, partner_node, farewell_message)

# 
func _send_farewell_and_end_conversation(char_node, partner_node, farewell_message):
	# DialogManager
	var dialog_manager = get_node("/root/DialogManager")
	if dialog_manager:
		# Create
		var dialog_bubble_scene = preload("res://scene/UI/DialogBubble.tscn")
		var dialog_bubble = dialog_bubble_scene.instantiate()
		get_tree().root.add_child(dialog_bubble)
		dialog_bubble.target_node = char_node
		dialog_bubble.show_dialog(farewell_message)
		
		# Save
		var formatted_message = char_node.name + ": " + farewell_message
		if char_node.has_node("ChatHistory"):
			var char_history = char_node.get_node("ChatHistory")
			char_history.add_message(partner_node.name, formatted_message)
		if partner_node.has_node("ChatHistory"):
			var partner_history = partner_node.get_node("ChatHistory")
			partner_history.add_message(char_node.name, formatted_message)
		
		# 
		await get_tree().create_timer(1.0).timeout
		
		# End
		dialog_manager.end_character_conversations(char_node)
	else:
		print("[AIAgent] DialogManager，")
		# DialogManager，
		var fallback_dialog_manager = get_node("/root/DialogManager")
		if fallback_dialog_manager:
			fallback_dialog_manager.end_character_conversations(char_node)

# Generate
func generate_thinking_content(char_node = null):
	# ，
	var target_character = char_node if char_node else character
	
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		print("[AIAgent] %s API，" % target_character.name)
		return
	
	# Generate
	var scene_description = generate_scene_description()
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	
	# Get
	var status_info = get_character_status_info(target_character)
	
	# Get
	var tasks_info = ""
	var metadata = target_character.get_meta("character_data", {})
	var tasks = metadata.get("tasks", [])
	if tasks.size() > 0:
		# Get
		var active_tasks = []
		for task in tasks:
			if not task.get("completed", false):
				active_tasks.append(task)
		
		if active_tasks.size() > 0:
			# 
			active_tasks.sort_custom(func(a, b): return a.priority > b.priority)
			tasks_info += "\n\n："
			for i in range(min(active_tasks.size(), 3)):
				var task = active_tasks[i]
				tasks_info += "\n%d. %s（：%d）" % [i+1, task.description, task.priority]
	
	# prompt
	var prompt = "%s，：%s。：%s。：%s。" % [
		target_character.name,
		personality["position"],
		personality["personality"],
		personality["speaking_style"]
	]
	
	# 
	var money = target_character.get_meta("money", 0)
	var mood = target_character.get_meta("mood", "")
	var health = target_character.get_meta("health", "")
	prompt += "\n：%s，%s，%d。" % [mood, health, money]
	
	# Add
	if tasks_info != "":
		prompt += tasks_info
	
	# Add（1）
	var recent_memories = MemoryManager.get_recent_memories(target_character, 24)
	if recent_memories.size() > 0:
		var recent_memory = MemoryManager._format_memory_for_display(recent_memories[recent_memories.size() - 1])
		prompt += "\n：" + recent_memory
	
	prompt += "\n\n。："
	prompt += "\n1. "
	prompt += "\n2. "
	prompt += "\n3. 50-100"
	prompt += "\n4. ，、"
	prompt += "\n5. "
	
	print(prompt)
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect，
	if http_request.request_completed.is_connected(_on_thinking_request_completed):
		http_request.request_completed.disconnect(_on_thinking_request_completed)
	
	# 
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_thinking_request_completed(result, response_code, headers, body, target_character)
	)
	waiting_responses[target_character.name] = true

# Check
func _check_and_initialize_tasks():
	# Check
	var metadata = character.get_meta("character_data", {})
	if not metadata.has("tasks") or metadata["tasks"].size() == 0:
		print("[AIAgent] %s ，" % character.name)
		await _generate_initial_tasks()
	else:
		print("[AIAgent] %s  %d " % [character.name, metadata["tasks"].size()])

# Generate
func _generate_initial_tasks():
	# API，
	if character.name in waiting_responses and waiting_responses[character.name]:
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(character.name)
	
	# Get
	var status_info = get_character_status_info(character)
	
	# prompt
	var prompt = "，%s。：%s。：%s。：%s。：%s。：%s。" % [
		character.name,
		personality["position"],
		personality["personality"],
		personality["speaking_style"],
		personality["work_duties"],
		personality["work_habits"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += status_info
	prompt += "\n\n、，3。："
	prompt += "\n- "
	prompt += "\n- "
	prompt += "\n- 、"
	prompt += "\n- "
	prompt += "\n- （20-50）"
	prompt += "\n\n，，：|（1-10）"
	prompt += "\n："
	prompt += "\n|8"
	prompt += "\n|6"
	prompt += "\n|4"
	prompt += "\n\n3："
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_generate_tasks_completed):
		http_request.request_completed.disconnect(_on_generate_tasks_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_generate_tasks_completed(result, response_code, headers, body, character)
	)
	waiting_responses[character.name] = true

# HandleAPI
func _on_generate_tasks_completed(result, _response_code, headers, body, char_node = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP，：%s" % [target_character.name, result])
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# ParseAI
	var task_content = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if task_content == "":
		print("[AIAgent] %s API，" % target_character.name)
		_generate_default_tasks(target_character)
		return
	
	print("[AIAgent] %s ：\n%s" % [target_character.name, task_content])
	
	# Parse
	var tasks = []
	var lines = task_content.split("\n")
	for line in lines:
		line = line.strip_edges()
		if line.length() > 0 and "|" in line:
			var parts = line.split("|")
			if parts.size() >= 2:
				var description = parts[0].strip_edges()
				var priority_str = parts[1].strip_edges()
				var priority = int(priority_str) if priority_str.is_valid_int() else 5
				
				# Ensure1-10
				priority = max(1, min(10, priority))
				
				tasks.append({
					"description": description,
					"priority": priority,
					"created_at": Time.get_unix_time_from_system(),
					"completed": false
				})
	
	# 3，
	while tasks.size() < 3:
		tasks.append(_generate_random_task(target_character))
	
	# 
	tasks.sort_custom(func(a, b): return a.priority > b.priority)
	
	# Save
	var metadata = target_character.get_meta("character_data", {})
	metadata["tasks"] = tasks
	target_character.set_meta("character_data", metadata)
	
	# Add
	var memory_text = "，%d，。" % tasks.size()
	MemoryManager.add_memory(target_character, memory_text, MemoryManager.MemoryType.TASK, MemoryManager.MemoryImportance.NORMAL)
	
	print("[AIAgent] %s  %d " % [target_character.name, tasks.size()])

# 
func _adjust_tasks(char_node = null):
	var target_character = char_node if char_node else character
	
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var metadata = target_character.get_meta("character_data", {})
	var tasks = metadata.get("tasks", [])
	
	if tasks.size() == 0:
		print("[AIAgent] %s " % target_character.name)
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	var status_info = get_character_status_info(target_character)
	var scene_description = generate_scene_description()
	
	# prompt
	var prompt = "，%s。：%s。：%s。" % [
		target_character.name,
		personality["position"],
		personality["personality"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += status_info
	prompt += "\n" + scene_description
	prompt += "\n\n："
	for i in range(min(tasks.size(), 5)):
		var task = tasks[i]
		prompt += "\n%d. %s（：%d）" % [i+1, task.description, task.priority]
	
	prompt += "\n\n、，？"
	prompt += "\n："
	prompt += "\n1. "
	prompt += "\n2. "
	prompt += "\n3. "
	prompt += "\n1、23，。"
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_adjust_tasks_completed):
		http_request.request_completed.disconnect(_on_adjust_tasks_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_adjust_tasks_completed(result, response_code, headers, body, target_character)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_adjust_tasks_completed(result, _response_code, headers, body, char_node = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var decision = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if decision == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	decision = decision.strip_edges()
	print("[AIAgent] %s ：%s" % [target_character.name, decision])
	
	match decision:
		"1":  # 
			print("[AIAgent] %s " % target_character.name)
			# Add
			_add_memory(target_character, "，。")
		"2":  # 
			print("[AIAgent] %s " % target_character.name)
			await _rearrange_task_priorities(target_character)
		"3":  # Add
			print("[AIAgent] %s " % target_character.name)
			await _add_urgent_task(target_character)
		_:
			print("[AIAgent] %s ：%s" % [target_character.name, decision])

# Continue
func _continue_current_task(char_node = null):
	var target_character = char_node if char_node else character
	
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var metadata = target_character.get_meta("character_data", {})
	var tasks = metadata.get("tasks", [])
	
	# Filter
	var active_tasks = []
	for task in tasks:
		if not task.get("completed", false):
			active_tasks.append(task)
	
	if active_tasks.size() == 0:
		print("[AIAgent] %s " % target_character.name)
		# Generate
		await _generate_initial_tasks()
		return
	
	# 
	active_tasks.sort_custom(func(a, b): return a.priority > b.priority)
	var current_task = active_tasks[0]
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	var status_info = get_character_status_info(target_character)
	var scene_description = generate_scene_description()
	
	# prompt
	var prompt = "，%s。：%s。：%s。" % [
		target_character.name,
		personality["position"],
		personality["personality"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += status_info
	prompt += "\n" + scene_description
	prompt += "\n\n：%s（：%d）" % [current_task.description, current_task.priority]
	prompt += "\n\n，？："
	prompt += "\n1. （）"
	prompt += "\n2. （）"
	prompt += "\n3. （）"
	prompt += "\n4. （）"
	prompt += "\n1、2、34，。"
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_continue_task_completed):
		http_request.request_completed.disconnect(_on_continue_task_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_continue_task_completed(result, response_code, headers, body, target_character, current_task)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_continue_task_completed(result, _response_code, headers, body, char_node = null, current_task = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var decision = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if decision == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	decision = decision.strip_edges()
	print("[AIAgent] %s ：%s" % [target_character.name, decision])
	
	match decision:
		"1":  # 
			print("[AIAgent] %s ：%s" % [target_character.name, current_task.description])
			await _execute_task_movement(target_character, current_task)
		"2":  # 
			print("[AIAgent] %s ：%s" % [target_character.name, current_task.description])
			await _execute_task_conversation(target_character, current_task)
		"3":  # 
			print("[AIAgent] %s ：%s" % [target_character.name, current_task.description])
			await _execute_task_thinking(target_character, current_task)
		"4":  # 
			print("[AIAgent] %s ：%s" % [target_character.name, current_task.description])
			_complete_task(target_character, current_task)
		_:
			print("[AIAgent] %s ：%s" % [target_character.name, decision])

# Add
func _add_memory(target_character, content: String):
	# MemoryManager
	MemoryManager.add_memory(target_character, content, MemoryManager.MemoryType.PERSONAL, MemoryManager.MemoryImportance.NORMAL)

# 
func _execute_task_movement(target_character, current_task):
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	var scene_description = generate_scene_description()
	
	# prompt
	var prompt = "，%s。：%s。" % [
		target_character.name,
		personality["position"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += "\n" + scene_description
	prompt += "\n\n：%s" % current_task.description
	prompt += "\n\n，？，。"
	prompt += "\n，。，''。"
	print(prompt)
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_task_movement_completed):
		http_request.request_completed.disconnect(_on_task_movement_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_task_movement_completed(result, response_code, headers, body, target_character, current_task)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_task_movement_completed(result, _response_code, headers, body, char_node = null, current_task = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var target_name = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if target_name == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	target_name = target_name.strip_edges()
	print("[AIAgent] %s ：%s" % [target_character.name, target_name])
	
	if target_name == "":
		print("[AIAgent] %s " % target_character.name)
		_add_memory(target_character, "'%s'，。" % current_task.description)
		return
	
	# 
	var target_info = _find_target_by_name(target_name)
	if not target_info.is_empty():
		var target_display_name = ""
		match target_info.type:
			"object":
				target_display_name = target_info.target.name + "（）"
			"character":
				target_display_name = target_info.target.name + "（）"
			"room":
				target_display_name = target_info.target.name + "（）"
		print("[AIAgent] %s  %s " % [target_character.name, target_display_name])
		move_to_target(target_info, target_character)
		_add_memory(target_character, "'%s'，%s。" % [current_task.description, target_display_name])
	else:
		print("[AIAgent] %s '%s'" % [target_character.name, target_name])
		# ，
		await _handle_target_not_found(target_character, target_name, current_task)

# Root
func _find_target_by_name(target_name: String):
	# Get
	var current_room = room_manager.get_current_room(room_manager.rooms, character.global_position)
	if not current_room:
		return {}
	
	# Find
	var room_characters = get_room_characters(current_room)
	for char in room_characters:
		if char.name.to_lower().contains(target_name.to_lower()) or target_name.to_lower().contains(char.name.to_lower()):
			return {"type": "character", "target": char}
	
	# Find
	var room_objects = get_room_objects(current_room)
	for obj in room_objects:
		if obj.name.to_lower().contains(target_name.to_lower()) or target_name.to_lower().contains(obj.name.to_lower()):
			return {"type": "object", "target": obj}
	
	# Find
	for room_name in room_manager.rooms:
		var room = room_manager.rooms[room_name]
		if room.name.to_lower().contains(target_name.to_lower()) or target_name.to_lower().contains(room.name.to_lower()):
			return {"type": "room", "target": room}
	
	return {}

# 
func _execute_task_conversation(target_character, current_task):
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get（）
	var all_characters = get_tree().get_nodes_in_group("characters")
	var available_chars = []
	for char in all_characters:
		if char != target_character:
			available_chars.append(char)
	
	if available_chars.size() == 0:
		print("[AIAgent] %s " % target_character.name)
		_add_memory(target_character, "'%s'，。" % current_task.description)
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	
	# prompt，
	var prompt = "，%s。：%s。" % [
		target_character.name,
		personality["position"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += "\n\n：%s" % current_task.description
	prompt += "\n\n："
	for char in available_chars:
		var char_personality = CharacterPersonality.get_personality(char.name)
		var char_room = room_manager.get_current_room(room_manager.rooms, char.global_position)
		var room_name = char_room.name if char_room else ""
		var distance = target_character.global_position.distance_to(char.global_position)
		prompt += "\n- %s（%s，：%s，：%.0f）" % [char.name, char_personality["position"], room_name, distance]
	
	prompt += "\n\n，？，。"
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_task_conversation_completed):
		http_request.request_completed.disconnect(_on_task_conversation_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_task_conversation_completed(result, response_code, headers, body, target_character, current_task, available_chars)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_task_conversation_completed(result, _response_code, headers, body, char_node = null, current_task = null, available_chars = []):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var chosen_name = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if chosen_name == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	# （）
	var lines = chosen_name.strip_edges().split("\n")
	if lines.size() > 0:
		chosen_name = lines[-1].strip_edges()
	
	print("[AIAgent] %s  %s " % [target_character.name, chosen_name])
	
	# 
	var chosen_character = null
	for char in available_chars:
		if char.name.to_lower().contains(chosen_name.to_lower()) or chosen_name.to_lower().contains(char.name.to_lower()):
			chosen_character = char
			break
	
	if chosen_character:
		# Check
		var current_room = room_manager.get_current_room(room_manager.rooms, target_character.global_position)
		var target_room = room_manager.get_current_room(room_manager.rooms, chosen_character.global_position)
		
		if current_room == target_room:
			# ，
			print("[AIAgent] %s  %s ，" % [target_character.name, chosen_character.name])
			initiate_conversation(chosen_character, target_character)
			_add_memory(target_character, "'%s'，%s。" % [current_task.description, chosen_character.name])
		else:
			# ，
			var target_room_name = target_room.name if target_room else ""
			print("[AIAgent] %s  %s  %s " % [target_character.name, target_room_name, chosen_character.name])
			
			# 
			if target_character.has_method("move_to"):
				# Get
				var target_pos = chosen_character.global_position
				print("[AIAgent] %s  (%s, %s)  %s" % [target_character.name, target_pos.x, target_pos.y, chosen_character.name])
				target_character.move_to(target_pos)
				
				# Add
				_add_memory(target_character, "'%s'，%s，%s(%.0f, %.0f)。" % [current_task.description, chosen_character.name, target_room_name, target_pos.x, target_pos.y])
				
				# 
				_start_movement_tracking(target_character, chosen_character, current_task)
			else:
				print("[AIAgent] %s ，" % target_character.name)
				_add_memory(target_character, "%s'%s'，。" % [chosen_character.name, current_task.description])
	else:
		print("[AIAgent] %s '%s'" % [target_character.name, chosen_name])
		# 
		if available_chars.size() > 0:
			var default_char = available_chars[0]
			print("[AIAgent] %s  %s " % [target_character.name, default_char.name])
			
			# 
			var current_room = room_manager.get_current_room(room_manager.rooms, target_character.global_position)
			var target_room = room_manager.get_current_room(room_manager.rooms, default_char.global_position)
			
			if current_room == target_room:
				# ，
				initiate_conversation(default_char, target_character)
				_add_memory(target_character, "'%s'，%s。" % [current_task.description, default_char.name])
			else:
				# ，
				if target_character.has_method("move_to"):
					var target_pos = default_char.global_position
					var target_room_name = target_room.name if target_room else ""
					print("[AIAgent] %s  (%s, %s)  %s" % [target_character.name, target_pos.x, target_pos.y, default_char.name])
					target_character.move_to(target_pos)
					_add_memory(target_character, "'%s'，%s，%s(%.0f, %.0f)。" % [current_task.description, default_char.name, target_room_name, target_pos.x, target_pos.y])
					_start_movement_tracking(target_character, default_char, current_task)
				else:
					_add_memory(target_character, "'%s'，。" % current_task.description)

# 
func _execute_task_thinking(target_character, current_task):
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	var status_info = get_character_status_info(target_character)
	var scene_description = generate_scene_description()
	
	# prompt
	var prompt = "，%s。：%s。：%s。：%s。" % [
		target_character.name,
		personality["position"],
		personality["personality"],
		personality["speaking_style"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += status_info
	prompt += "\n" + scene_description
	prompt += "\n\n：%s（：%d）" % [current_task.description, current_task.priority]
	prompt += "\n\n。："
	prompt += "\n- ？"
	prompt += "\n- ？"
	prompt += "\n- ？"
	prompt += "\n- ？"
	prompt += "\n\n，（150-250）。"
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_task_thinking_completed):
		http_request.request_completed.disconnect(_on_task_thinking_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_task_thinking_completed(result, response_code, headers, body, target_character, current_task)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_task_thinking_completed(result, _response_code, headers, body, char_node = null, current_task = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var thinking_content = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if thinking_content == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	thinking_content = thinking_content.strip_edges()
	print("[AIAgent] %s '%s'：\n%s" % [target_character.name, current_task.description, thinking_content])
	
	# Add
	_add_memory(target_character, "'%s'：%s" % [current_task.description, thinking_content])

# 
func _complete_task(target_character, current_task):
	# Get
	var metadata = target_character.get_meta("character_data", {})
	var tasks = metadata.get("tasks", [])
	
	# 
	for i in range(tasks.size()):
		var task = tasks[i]
		if task.description == current_task.description and task.created_at == current_task.created_at:
			task["completed"] = true
			task["completed_at"] = Time.get_unix_time_from_system()
			break
	
	# Save
	metadata["tasks"] = tasks
	target_character.set_meta("character_data", metadata)
	
	# Add
	_add_memory(target_character, "：%s。！" % current_task.description)
	
	print("[AIAgent] %s ：%s" % [target_character.name, current_task.description])

# （）
func _rearrange_task_priorities(target_character):
	print("[AIAgent] %s （）" % target_character.name)
	_add_memory(target_character, "。")

# Add（）
func _add_urgent_task(target_character):
	print("[AIAgent] %s （）" % target_character.name)
	_add_memory(target_character, "。")

# HandleAPI
func _on_thinking_request_completed(result, _response_code, headers, body, char_node = null):
	# ，
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP，：%s" % [target_character.name, result])
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# APIConfig
	var thinking_content = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if thinking_content == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	thinking_content = thinking_content.strip_edges()
	
	# 
	print("[AIAgent] %s ：\n%s" % [target_character.name, thinking_content])
	
	# ，UI、

# （、）
func _choose_random_target() -> Dictionary:
	var all_targets = []
	var current_room = room_manager.get_current_room(room_manager.rooms, character.global_position)
	
	# Add
	var room_objects = get_room_objects(current_room)
	for obj in room_objects:
		all_targets.append({"type": "object", "target": obj, "position": obj.global_position})
	
	# Add
	var room_characters = get_room_characters(current_room)
	for char in room_characters:
		all_targets.append({"type": "character", "target": char, "position": char.global_position})
	
	# Add
	for room_name in room_manager.rooms:
		var room = room_manager.rooms[room_name]
		# 
		if current_room == null or room.name != current_room.name:
			all_targets.append({"type": "room", "target": room, "position": room.position})
	
	if all_targets.size() > 0:
		all_targets.shuffle()
		return all_targets[0]
	
	return {}

# （、）
func move_to_target(target_info: Dictionary, char_node = null):
	# ，
	var target_character = char_node if char_node else character
	var target_controller = target_character
	
	if target_info.is_empty():
		print("[AIAgent] %s " % target_character.name)
		return
	
	if current_state != State.MOVING:
		current_state = State.MOVING
		var target_name = ""
		var target_position = Vector2.ZERO
		
		match target_info.type:
			"object":
				target_name = target_info.target.name + "（）"
				# ，
				target_position = target_info.target.global_position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
			"character":
				target_name = target_info.target.name + "（）"
				# ，
				target_position = target_info.target.global_position + Vector2(randf_range(-50, 50), randf_range(-50, 50))
			"room":
				target_name = target_info.target.name + "（）"
				# 
				target_position = target_info.target.position
		
		print("[AIAgent] %s  %s" % [target_character.name, target_name])
		target_controller.move_to(target_position)

# 
func initiate_conversation(other_character: Node2D, char_node = null):
	# ，
	var target_character = char_node if char_node else character
	
	if current_state != State.TALKING:
		current_state = State.TALKING
		print("[AIAgent] %s  %s " % [target_character.name, other_character.name])
		character_manager.current_character = target_character
		dialog_manager._try_start_conversation()

# （API）
func _execute_default_decision(target_character):
	print("[AIAgent] %s " % target_character.name)
	
	# Get
	var tasks = target_character.get_meta("tasks", [])
	if tasks.is_empty():
		# ，
		_generate_default_tasks(target_character)
		return
	
	# （12）
	var random_decision = randi() % 2 + 1
	var decision = str(random_decision)
	
	print("[AIAgent] %s ：%s" % [target_character.name, decision])
	match decision:
		"1":  # 
			print("[AIAgent] %s （）" % target_character.name)
			_adjust_tasks_default(target_character)
		"2":  # Continue
			print("[AIAgent] %s （）" % target_character.name)
			_continue_current_task_default(target_character)

# Generate（API）
func _generate_default_tasks(target_character):
	print("[AIAgent] %s " % target_character.name)
	
	# Create10
	var default_tasks = []
	for i in range(10):
		var task = _generate_random_task(target_character)
		if task:
			default_tasks.append(task)
	
	# 
	default_tasks.sort_custom(func(a, b): return a.priority > b.priority)
	
	# Save
	target_character.set_meta("tasks", default_tasks)
	
	# Add
	var memories = target_character.get_meta("memories", [])
	memories.append("，%d，。" % default_tasks.size())
	target_character.set_meta("memories", memories)
	
	print("[AIAgent] %s  %d " % [target_character.name, default_tasks.size()])

# 
func _adjust_tasks_default(target_character):
	print("[AIAgent] %s " % target_character.name)
	
	# 
	var adjustment_type = randi() % 3 + 1
	match adjustment_type:
		1:  # 
			print("[AIAgent] %s （）" % target_character.name)
			_add_memory(target_character, "，。")
		2:  # 
			print("[AIAgent] %s （）" % target_character.name)
			_rearrange_task_priorities_default(target_character)
		3:  # Add
			print("[AIAgent] %s （）" % target_character.name)
			_add_urgent_task_default(target_character)

# 
func _continue_current_task_default(target_character):
	print("[AIAgent] %s " % target_character.name)
	
	var tasks = target_character.get_meta("tasks", [])
	if tasks.is_empty():
		print("[AIAgent] %s ，" % target_character.name)
		_generate_default_tasks(target_character)
		return
	
	# Get
	var current_task = tasks[0]
	print("[AIAgent] %s ：%s（）" % [target_character.name, current_task.description])
	
	# Add
	_add_memory(target_character, "：%s" % current_task.description)
	
	# 
	var execution_type = randi() % 2 + 1
	match execution_type:
		1:  # 
			_execute_task_movement_default(target_character, current_task)
		2:  # 
			_execute_task_conversation_default(target_character, current_task)

# 
func _rearrange_task_priorities_default(target_character):
	var tasks = target_character.get_meta("tasks", [])
	if tasks.size() < 2:
		return
	
	# 
	for i in range(min(3, tasks.size())):
		tasks[i].priority = randi() % 10 + 1
	
	# 
	tasks.sort_custom(func(a, b): return a.priority > b.priority)
	target_character.set_meta("tasks", tasks)
	
	_add_memory(target_character, "，。")
	print("[AIAgent] %s （）" % target_character.name)

# 
func _add_urgent_task_default(target_character):
	var urgent_tasks = [
		"",
		"",
		"",
		"",
		""
	]
	
	var urgent_task = {
		"description": urgent_tasks[randi() % urgent_tasks.size()],
		"priority": randi() % 3 + 8,  #  8-10
		"created_at": Time.get_unix_time_from_system(),
		"completed": false
	}
	
	var tasks = target_character.get_meta("tasks", [])
	tasks.append(urgent_task)
	tasks.sort_custom(func(a, b): return a.priority > b.priority)
	target_character.set_meta("tasks", tasks)
	
	_add_memory(target_character, "：%s" % urgent_task.description)
	print("[AIAgent] %s ：%s（）" % [target_character.name, urgent_task.description])

# 
func _execute_task_movement_default(target_character, current_task):
	# 
	var room_names = room_manager.rooms.keys()
	if room_names.size() > 0:
		var random_room_name = room_names[randi() % room_names.size()]
		var room = room_manager.rooms[random_room_name]
		# CharacterController
		if target_character and target_character.has_method("move_to"):
			print("[AIAgent] %s  %s （）" % [target_character.name, random_room_name])
			target_character.move_to(room.position)
			_add_memory(target_character, "%s：%s" % [random_room_name, current_task.description])

# 
func _execute_task_conversation_default(target_character, current_task):
	# 
	var characters = get_tree().get_nodes_in_group("character")
	var available_chars = []
	for char in characters:
		if char != target_character:
			available_chars.append(char)
	
	if available_chars.size() > 0:
		var random_char = available_chars[randi() % available_chars.size()]
		print("[AIAgent] %s  %s （）" % [target_character.name, random_char.name])
		initiate_conversation(random_char, target_character)

# Handle
func _handle_target_not_found(target_character, target_name: String, current_task):
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	
	# Get
	var room_names = []
	for room_name in room_manager.rooms:
		room_names.append(room_name)
	
	# prompt
	var prompt = "，%s。：%s。" % [
		target_character.name,
		personality["position"]
	]
	
	prompt += "\n\n：%s" % current_task.description
	prompt += "\n'%s'，。" % target_name
	prompt += "\n\n：%s" % ", ".join(room_names)
	prompt += "\n\n："
	prompt += "\n1. '%s'" % target_name
	prompt += "\n2. ，"
	prompt += "\n\n12，。"
	
	print(prompt)
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_target_not_found_decision_completed):
		http_request.request_completed.disconnect(_on_target_not_found_decision_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_target_not_found_decision_completed(result, response_code, headers, body, target_character, target_name, current_task)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_target_not_found_decision_completed(result, _response_code, headers, body, char_node = null, target_name: String = "", current_task = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var decision = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if decision == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	decision = decision.strip_edges()
	print("[AIAgent] %s ：%s" % [target_character.name, decision])
	
	match decision:
		"1":  # 
			print("[AIAgent] %s '%s'" % [target_character.name, target_name])
			await _choose_room_to_search(target_character, target_name, current_task)
		"2":  # 
			print("[AIAgent] %s " % target_character.name)
			_add_memory(target_character, "'%s''%s'，，。" % [target_name, current_task.description])
			await _reschedule_task(target_character, current_task, target_name)
		_:
			print("[AIAgent] %s ：%s" % [target_character.name, decision])
			_add_memory(target_character, "'%s'，。" % target_name)

# 
func _choose_room_to_search(target_character, target_name: String, current_task):
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	
	# Get
	var current_room = room_manager.get_current_room(room_manager.rooms, target_character.global_position)
	var current_room_name = current_room.name if current_room else ""
	
	# Get（）
	var room_names = []
	for room_name in room_manager.rooms:
		if room_name != current_room_name:
			room_names.append(room_name)
	
	if room_names.size() == 0:
		print("[AIAgent] %s " % target_character.name)
		_add_memory(target_character, "'%s'，。" % target_name)
		return
	
	# prompt
	var prompt = "，%s。：%s。" % [
		target_character.name,
		personality["position"]
	]
	
	prompt += "\n\n：%s" % current_task.description
	prompt += "\n'%s'，'%s'。" % [target_name, current_room_name]
	prompt += "\n\n："
	for i in range(room_names.size()):
		prompt += "\n%d. %s" % [i + 1, room_names[i]]
	
	prompt += "\n\n，（1-%d），。" % room_names.size()
	
	print(prompt)
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_room_choice_completed):
		http_request.request_completed.disconnect(_on_room_choice_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_room_choice_completed(result, response_code, headers, body, target_character, target_name, current_task, room_names)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_room_choice_completed(result, _response_code, headers, body, char_node = null, target_name: String = "", current_task = null, room_names: Array = []):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var choice = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if choice == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	choice = choice.strip_edges()
	print("[AIAgent] %s ：%s" % [target_character.name, choice])
	
	# Validate
	var choice_index = choice.to_int() - 1
	if choice_index >= 0 and choice_index < room_names.size():
		var selected_room_name = room_names[choice_index]
		var selected_room = room_manager.rooms[selected_room_name]
		
		print("[AIAgent] %s  %s '%s'" % [target_character.name, selected_room_name, target_name])
		
		# 
		if target_character and target_character.has_method("move_to"):
			target_character.move_to(selected_room.position)
			_add_memory(target_character, "'%s''%s'，%s。" % [target_name, current_task.description, selected_room_name])
	else:
		print("[AIAgent] %s ：%s" % [target_character.name, choice])
		_add_memory(target_character, "'%s'，。" % target_name)

# 
func _reschedule_task(target_character, current_task, failed_target_name: String):
	# API，
	if target_character.name in waiting_responses and waiting_responses[target_character.name]:
		return
	
	# Get
	var personality = CharacterPersonality.get_personality(target_character.name)
	
	# Get
	var scene_description = generate_scene_description()
	
	# prompt
	var prompt = "，%s。：%s。" % [
		target_character.name,
		personality["position"]
	]
	
	# Add
	prompt += get_company_basic_info()
	prompt += get_company_employees_info()
	prompt += "\n" + scene_description
	
	prompt += "\n\n：%s" % current_task.description
	prompt += "\n'%s'。" % failed_target_name
	prompt += "\n\n，："
	prompt += "\n1. "
	prompt += "\n2. "
	prompt += "\n3. "
	prompt += "\n\n，。"
	
	print(prompt)
	
	# APIManager
	var character_name = character.name if character else "Unknown"
	var http_request = await api_manager.generate_dialog(prompt, character_name)
	
	# Disconnect
	if http_request.request_completed.is_connected(_on_reschedule_task_completed):
		http_request.request_completed.disconnect(_on_reschedule_task_completed)
	
	# Connect
	http_request.request_completed.connect(func(result, response_code, headers, body): 
		_on_reschedule_task_completed(result, response_code, headers, body, target_character, current_task)
	)
	waiting_responses[target_character.name] = true

# HandleAPI
func _on_reschedule_task_completed(result, _response_code, headers, body, char_node = null, old_task = null):
	var target_character = char_node if char_node else character
	
	# Reset
	waiting_responses[target_character.name] = false
	
	if result != HTTPRequest.RESULT_SUCCESS:
		print("[AIAgent] %s HTTP" % target_character.name)
		return
	
	var response = JSON.parse_string(body.get_string_from_utf8())
	if not response:
		print("[AIAgent] %s JSON" % target_character.name)
		return
	
	# Parse
	var new_task_description = APIConfig.parse_response(api_manager.current_settings.api_type, response)
	if new_task_description == "":
		print("[AIAgent] %s API" % target_character.name)
		return
	
	new_task_description = new_task_description.strip_edges()
	print("[AIAgent] %s ：%s" % [target_character.name, new_task_description])
	
	# Update
	var metadata = target_character.get_meta("character_data", {})
	if not metadata.has("current_task"):
		metadata["current_task"] = {}
	
	metadata["current_task"]["description"] = new_task_description
	metadata["current_task"]["start_time"] = Time.get_unix_time_from_system()
	target_character.set_meta("character_data", metadata)
	
	_add_memory(target_character, "，：%s" % new_task_description)
	print("[AIAgent] %s ：%s" % [target_character.name, new_task_description])

# Get
func _get_conversation_partner(character: CharacterBody2D) -> CharacterBody2D:
	if not dialog_manager or not dialog_manager.dialog_service:
		return null
	
	# GetID
	var conversation_ids = dialog_manager.dialog_service.get_character_conversations(character)
	if conversation_ids.is_empty():
		return null
	
	# Get
	var conversation_id = conversation_ids[0]
	var active_conversations = dialog_manager.dialog_service.active_conversations
	if not active_conversations.has(conversation_id):
		return null
	
	var conversation = active_conversations[conversation_id]
	if conversation.speaker == character:
		return conversation.listener
	else:
		return conversation.speaker

# Start，
func _start_movement_tracking(moving_character: CharacterBody2D, target_character: CharacterBody2D, current_task):
	var tracking_data = {
		"moving_character": moving_character,
		"target_character": target_character,
		"current_task": current_task,
		"start_time": Time.get_unix_time_from_system(),
		"last_position": moving_character.global_position,
		"stuck_time": 0.0,
		"check_count": 0
	}
	
	# Create
	var tracking_timer = Timer.new()
	tracking_timer.wait_time = 0.5  # 0.5
	tracking_timer.timeout.connect(func(): _check_movement_progress(tracking_data, tracking_timer))
	moving_character.add_child(tracking_timer)
	tracking_timer.start()
	
	print("[AIAgent]  %s  %s " % [moving_character.name, target_character.name])

# Check
func _check_movement_progress(tracking_data: Dictionary, tracking_timer: Timer):
	var moving_char = tracking_data["moving_character"]
	var target_char = tracking_data["target_character"]
	var current_task = tracking_data["current_task"]
	var start_time = tracking_data["start_time"]
	var last_pos = tracking_data["last_position"]
	
	tracking_data["check_count"] += 1
	var current_time = Time.get_unix_time_from_system()
	var elapsed_time = current_time - start_time
	var current_pos = moving_char.global_position
	var distance_to_target = current_pos.distance_to(target_char.global_position)
	
	# Check（）
	if distance_to_target <= 150:
		print("[AIAgent] %s  %s ，" % [moving_char.name, target_char.name])
		initiate_conversation(target_char, moving_char)
		_add_memory(moving_char, "'%s'，%s。" % [current_task.description, target_char.name])
		_cleanup_tracking_timer(tracking_timer)
		return
	
	# Check（）
	var movement_distance = current_pos.distance_to(last_pos)
	if movement_distance < 10:  # 10
		tracking_data["stuck_time"] += tracking_timer.wait_time
	else:
		tracking_data["stuck_time"] = 0.0
		tracking_data["last_position"] = current_pos
	
	# ，
	if elapsed_time > 15.0 or tracking_data["stuck_time"] > 5.0:
		var reason = "" if elapsed_time > 15.0 else ""
		print("[AIAgent] %s  %s ：%s (: %.0f)" % [moving_char.name, target_char.name, reason, distance_to_target])
		_add_memory(moving_char, "%s'%s'，（%s）。" % [target_char.name, current_task.description, reason])
		_cleanup_tracking_timer(tracking_timer)
		return
	
	# 10
	if tracking_data["check_count"] % 10 == 0:
		print("[AIAgent] %s ： %s  %.0f " % [moving_char.name, target_char.name, distance_to_target])

# Clean up
func _cleanup_tracking_timer(tracking_timer: Timer):
	if tracking_timer and is_instance_valid(tracking_timer):
		tracking_timer.stop()
		tracking_timer.queue_free()
