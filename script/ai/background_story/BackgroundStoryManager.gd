extends RefCounted

class_name BackgroundStoryManager

# story background data structure
class StoryBackground:
	var map_name: String
	var company_name: String
	var background_description: String
	var preset_rules: Array[String]
	
	func _init(name: String, company: String, description: String, rules: Array[String]):
		map_name = name
		company_name = company
		background_description = description
		preset_rules = rules

# social rules data structure
class SocialRule:
	var rule_text: String
	var is_custom: bool
	
	func _init(text: String, custom: bool = false):
		rule_text = text
		is_custom = custom

# 
static var current_map_name: String = "Office"
static var custom_rules: Array[String] = []

# preset story background configuration
static var BACKGROUND_CONFIGS = {
	"Office": {
		"company_name": "CountSheepgame company",
		"company_description": "，《CountSheep》。：Can't Sleep? Count Sheep。：，。，。",
		"environment_description": "，、。，。，。",
		"time_period": "（2024）",
		"cultural_context": "，，。",
		"economic_situation": "，，。",
		"social_rules": [
			"",
			"",
			"",
			"",
			"",
			"",
			""
		]
	},
	"School": {
		"company_name": "",
		"company_description": "，。。",
		"environment_description": "，、、、。，。",
		"time_period": "（2024）",
		"cultural_context": "，、。",
		"economic_situation": "，，。",
		"social_rules": [
			"，",
			"",
			"",
			"",
			"",
			"",
			""
		]
	},
	"Jail": {
		"company_name": "",
		"company_description": "，。，。",
		"environment_description": "，、、、。。",
		"time_period": "（2024）",
		"cultural_context": "，、。",
		"economic_situation": "，。",
		"social_rules": [
			"",
			"",
			"",
			"",
			"",
			"",
			""
		]
	}
}

# 
static var current_background: StoryBackground

# file path
static var CUSTOM_RULES_FILE = "user://custom_social_rules.json"

# Initialize
static func initialize(map_name: String = "Office"):
	set_background(map_name)

# Settings
static func set_background(map_name: String):
	if not BACKGROUND_CONFIGS.has(map_name):
		print("[BackgroundStoryManager] ： '%s' ，Office" % map_name)
		map_name = "Office"
	
	var config = BACKGROUND_CONFIGS[map_name]
	var social_rules_array: Array[String] = []
	for rule in config["social_rules"]:
		social_rules_array.append(rule)
	
	current_background = StoryBackground.new(
		map_name,
		config["company_name"],
		config["company_description"] + "\n" + config["environment_description"] + "\n：" + config["time_period"] + "\n：" + config["cultural_context"] + "\n：" + config["economic_situation"],
		social_rules_array
	)
	
	current_map_name = map_name
	
	# Load
	load_custom_rules()
	
	print("[BackgroundStoryManager] ：%s" % map_name)

# Get（prompt）
static func get_background_info_for_prompt() -> String:
	if not current_background:
		initialize()
	
	var info = ""
	info += "\n\n===  ==="
	info += "\n：" + current_background.company_name
	info += "\n" + current_background.background_description
	
	info += "\n\n===  ==="
	info += "\n："
	
	# Add
	for i in range(current_background.preset_rules.size()):
		info += "\n%d. %s" % [i + 1, current_background.preset_rules[i]]
	
	# Add
	if custom_rules.size() > 0:
		info += "\n\n===  ==="
		info += "\n："
		for i in range(custom_rules.size()):
			info += "\n%d. %s" % [i + 1, custom_rules[i]]
	
	info += "\n\n：。"
	
	return info



# Add
static func add_custom_rule(rule: String):
	if rule.strip_edges().is_empty():
		return false
	
	custom_rules.append(rule.strip_edges())
	save_custom_rules()
	print("[BackgroundStoryManager] ：%s" % rule)
	return true

# Remove
static func remove_custom_rule(index: int):
	if index < 0 or index >= custom_rules.size():
		return false
	
	var removed_rule = custom_rules[index]
	custom_rules.remove_at(index)
	save_custom_rules()
	print("[BackgroundStoryManager] ：%s" % removed_rule)
	return true

# Get
static func get_custom_rules() -> Array[String]:
	return custom_rules

# Clear
static func clear_custom_rules():
	custom_rules.clear()
	save_custom_rules()
	print("[BackgroundStoryManager] ")

# Save
static func save_custom_rules():
	var save_data = {
		"map_name": current_map_name,
		"custom_rules": custom_rules
	}
	
	var file = FileAccess.open(CUSTOM_RULES_FILE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("[BackgroundStoryManager] ")
	else:
		print("[BackgroundStoryManager] ")

# 
static func load_custom_rules():
	if not FileAccess.file_exists(CUSTOM_RULES_FILE):
		return
	
	var file = FileAccess.open(CUSTOM_RULES_FILE, FileAccess.READ)
	if not file:
		return
	
	var json_string = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_string)
	
	if parse_result != OK:
		print("[BackgroundStoryManager] ")
		return
	
	var save_data = json.data
	if save_data.has("map_name") and save_data["map_name"] == current_map_name:
		if save_data.has("custom_rules"):
			custom_rules = save_data["custom_rules"]
			print("[BackgroundStoryManager]  %d " % custom_rules.size())

# Get
static func get_available_maps() -> Array[String]:
	var maps: Array[String] = []
	for key in BACKGROUND_CONFIGS.keys():
		maps.append(key)
	return maps

# Get
static func get_current_map_name() -> String:
	return current_map_name

# Get
static func get_current_company_name() -> String:
	if current_background:
		return current_background.company_name
	return ""

# Get
static func get_current_background_description() -> String:
	if current_background:
		return current_background.background_description
	return ""

# Get
static func get_preset_rules() -> Array[String]:
	if current_background:
		return current_background.preset_rules
	return []

# Get（+）
static func get_all_rules() -> Array[String]:
	var all_rules: Array[String] = []
	all_rules.append_array(get_preset_rules())
	all_rules.append_array(custom_rules)
	return all_rules

# Generateprompt
static func generate_background_prompt() -> String:
	var prompt = ""
	
	# Add
	var background_desc = get_current_background_description()
	if not background_desc.is_empty():
		prompt += "## \n"
		prompt += background_desc + "\n\n"
	
	# Add
	var all_rules = get_all_rules()
	if all_rules.size() > 0:
		prompt += "## \n"
		for i in range(all_rules.size()):
			prompt += "%d. %s\n" % [i + 1, all_rules[i]]
		prompt += "\n"
	
	return prompt

# Generate（UI）
static func get_background_summary() -> Dictionary:
	return {
		"map_name": current_map_name,
		"company_name": get_current_company_name(),
		"preset_rules_count": get_preset_rules().size(),
		"custom_rules_count": custom_rules.size(),
		"total_rules_count": get_all_rules().size()
	}

# Check
static func is_map_available(map_name: String) -> bool:
	return BACKGROUND_CONFIGS.has(map_name)
