extends Node

class_name ChatHistory

# dictionary storing chat history，grouped by character
var history = {}

# list of characters in current conversation
var participants = []

# base path for chat history files
const HISTORY_DIR = "user://chat_history/"

func _ready():
	# Ensurehistory directory exists
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("chat_history"):
		dir.make_dir("chat_history")
	
	# Load
	load_history()

# Add
func add_message(speaker_name: String, message: String):
	# Ensure
	if not speaker_name in participants:
		participants.append(speaker_name)
	
	# Get
	var other_participant = ""
	for participant in participants:
		if participant != speaker_name:
			other_participant = participant
			break
	
	# ，speaker_namekey
	if other_participant.is_empty():
		other_participant = speaker_name
	
	# Initialize
	if not other_participant in history:
		history[other_participant] = []
	
	# ，
	# DialogManager.gd
	var message_data = {
		"message": message,
		"timestamp": Time.get_unix_time_from_system(),
		"participants": participants.duplicate()
	}
	
	# 
	var messages = history[other_participant]
	var insert_index = messages.size()
	for i in range(messages.size()):
		if message_data["timestamp"] < messages[i]["timestamp"]:
			insert_index = i
			break
	
	messages.insert(insert_index, message_data)
	# Save
	save_history()

# Get
func get_history() -> Dictionary:
	return history

# Get
func get_history_by_participant(participant_name: String) -> Array:
	if participant_name in history:
		return history[participant_name]
	return []

# Get
func get_recent_conversation_with(participant_name: String, max_messages: int = 5) -> String:
	var conversation_text = ""
	var messages = get_history_by_participant(participant_name)
	
	if messages.size() == 0:
		return ""
	
	# Get（）
	messages.sort_custom(func(a, b): return a["timestamp"] < b["timestamp"])
	var recent_messages = messages.slice(max(0, messages.size() - max_messages))
	
	# Format - ，
	for message in recent_messages:
		conversation_text += message["message"] + "\n"
	
	return conversation_text.rstrip("\n")

# Get
func get_formatted_history() -> String:
	var formatted_text = ""
	var all_messages = []
	
	# Collect
	for participant in history:
		for message in history[participant]:
			all_messages.append({
				"message": message["message"],
				"timestamp": message["timestamp"]
			})
	
	# 
	all_messages.sort_custom(func(a, b): return a["timestamp"] < b["timestamp"])
	
	# Format - ，
	for message in all_messages:
		formatted_text += message["message"] + "\n"
	
	return formatted_text

# Clear
func clear_history():
	history.clear()
	participants.clear()
	# 
	var file_path = get_history_file_path()
	if FileAccess.file_exists(file_path):
		var dir = DirAccess.open("user://chat_history")
		dir.remove(file_path)

# Save
func save_history() -> void:
	var file_path = get_history_file_path()
	var file = FileAccess.open(file_path, FileAccess.WRITE)
	if file:
		var json_string = JSON.stringify(history)
		file.store_string(json_string)

# 
func load_history() -> void:
	var file_path = get_history_file_path()
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		if file:
			var json_string = file.get_as_text()
			var json = JSON.parse_string(json_string)
			if json:
				history = json

# Getfile path
func get_history_file_path() -> String:
	# 
	var node_name = get_parent().name if get_parent() else "default"
	return HISTORY_DIR + node_name + "_history.json"
