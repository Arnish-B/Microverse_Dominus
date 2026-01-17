extends Node
class_name DialogService

# Active
var active_conversations: Dictionary = {}

# conversation range settings
var max_dialog_distance: float = 100.0

# Signal
signal conversation_started(conversation_id: String, speaker_name: String, listener_name: String)
signal conversation_ended(conversation_id: String)
signal dialog_generated(conversation_id: String, speaker_name: String, dialog_text: String)

func _ready():
	print("[DialogService] dialog service initialized")

# try to start conversation
func try_start_conversation(speaker: CharacterBody2D, listener: CharacterBody2D) -> bool:
	if not speaker or not listener:
		print("[DialogService] invalid conversation participants")
		return false
	
	# Check
	if not _is_in_range(speaker, listener):
		print("[DialogService] ，")
		return false
	
	# Check
	if is_character_in_conversation(speaker) or is_character_in_conversation(listener):
		print("[DialogService] ")
		return false
	
	# Create
	var conversation = ConversationManager.new(speaker, listener)
	active_conversations[conversation.conversation_id] = conversation
	
	# Connect
	conversation.conversation_ended.connect(_on_conversation_ended)
	conversation.dialog_generated.connect(_on_dialog_generated)
	
	# Start
	conversation.start_conversation()
	
	# Emit
	conversation_started.emit(conversation.conversation_id, speaker.name, listener.name)
	
	print("[DialogService] ：%s <-> %s (ID: %s)" % [speaker.name, listener.name, conversation.conversation_id])
	return true

# End
func end_conversation(conversation_id: String) -> bool:
	if not active_conversations.has(conversation_id):
		print("[DialogService] ：%s" % conversation_id)
		return false
	
	var conversation = active_conversations[conversation_id]
	conversation.end_conversation()
	return true

# End
func end_character_conversations(character: CharacterBody2D):
	var conversations_to_end = []
	
	for conversation_id in active_conversations:
		var conversation = active_conversations[conversation_id]
		if conversation.speaker == character or conversation.listener == character:
			conversations_to_end.append(conversation_id)
	
	for conversation_id in conversations_to_end:
		end_conversation(conversation_id)

# Check
func is_character_in_conversation(character: CharacterBody2D) -> bool:
	for conversation_id in active_conversations:
		var conversation = active_conversations[conversation_id]
		if conversation.speaker == character or conversation.listener == character:
			return true
	return false

# GetID
func get_character_conversations(character: CharacterBody2D) -> Array:
	var conversation_ids = []
	
	for conversation_id in active_conversations:
		var conversation = active_conversations[conversation_id]
		if conversation.speaker == character or conversation.listener == character:
			conversation_ids.append(conversation_id)
	
	return conversation_ids

# Get
func get_active_conversation_count() -> int:
	return active_conversations.size()

# Get
func get_active_conversations_info() -> Array:
	var info = []
	
	for conversation_id in active_conversations:
		var conversation = active_conversations[conversation_id]
		info.append({
			"id": conversation_id,
			"speaker": conversation.speaker.name,
			"listener": conversation.listener.name,
			"is_active": conversation.is_active
		})
	
	return info

# Check
func _is_in_range(node1: Node2D, node2: Node2D) -> bool:
	return node1.global_position.distance_to(node2.global_position) <= max_dialog_distance

# 
func _on_conversation_ended(conversation_id: String):
	print("[DialogService] ：%s" % conversation_id)
	
	if active_conversations.has(conversation_id):
		active_conversations.erase(conversation_id)
	
	conversation_ended.emit(conversation_id)

# 
func _on_dialog_generated(speaker_name: String, dialog_text: String):
	# ID
	var conversation_id = ""
	for id in active_conversations:
		var conversation = active_conversations[id]
		if conversation.speaker.name == speaker_name:
			conversation_id = id
			break
	
	dialog_generated.emit(conversation_id, speaker_name, dialog_text)

# Clean up
func cleanup_all_conversations():
	print("[DialogService] ")
	
	for conversation_id in active_conversations:
		var conversation = active_conversations[conversation_id]
		conversation.end_conversation()
	
	active_conversations.clear()

# Debug
func print_debug_info():
	print("[DialogService] ：%d" % active_conversations.size())
	for conversation_id in active_conversations:
		var conversation = active_conversations[conversation_id]
		print("  - %s: %s <-> %s (: %s)" % [conversation_id, conversation.speaker.name, conversation.listener.name, conversation.is_active])
