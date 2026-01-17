extends Node

# 
static var instance = null

# API URLsAPIConfigunified management

# current settings（SettingsManager）
var current_settings = {}

# Get
static func get_instance() -> APIManager:
	if instance == null:
		instance = Engine.get_singleton("APIManager")
		if instance == null:
			print("[APIManager] APIManager")
			instance = APIManager.new()
	return instance

func _enter_tree():
	# Settings
	if instance == null:
		instance = self
	
	add_to_group("api_manager")

# _ready
func _ready():
	# Connectchange signal
	SettingsManager.settings_changed.connect(_on_settings_changed)
	# Getcurrent settings
	current_settings = SettingsManager.get_settings()
	print("[APIManager] ，current settings - API：", current_settings.api_type, "，：", current_settings.model)

# Settings
func _on_settings_changed(new_settings: Dictionary):
	current_settings = new_settings.duplicate()
	print("[APIManager]  - API：", current_settings.api_type, "，：", current_settings.model)

# Generate（AI）
func generate_dialog(prompt: String, character_name: String = "") -> HTTPRequest:
	# Ensure
	if not is_inside_tree():
		push_error("APIManager is not properly initialized!")
		return null
	
	# 
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	
	# CreateHTTPRequest，
	var http_request = HTTPRequest.new()
	# 
	http_request.name = "HTTPRequest_" + str(Time.get_unix_time_from_system()) + "_" + str(randi())
	add_child(http_request)
	
	# Settings
	http_request.request_completed.connect(func(result, response_code, headers, body):
		# ，
		get_tree().create_timer(1.0).timeout.connect(func():
			if http_request and is_instance_valid(http_request):
				remove_child(http_request)
				http_request.queue_free()
		)
	)
	# GetAI
	var ai_settings = current_settings
	if character_name != "":
		ai_settings = SettingsManager.get_character_ai_settings(character_name)
		print("[APIManager]  ", character_name, " AI - API：", ai_settings.api_type, "，：", ai_settings.model)
	else:
		print("[APIManager] AI - API：", ai_settings.api_type, "，：", ai_settings.model)
	
	# APIConfig
	var headers = APIConfig.build_headers(ai_settings.api_type, ai_settings.api_key)
	var data = JSON.stringify(APIConfig.build_request_data(ai_settings.api_type, ai_settings.model, prompt))
	var url = APIConfig.get_url(ai_settings.api_type, ai_settings.model)
	
	print("[APIManager]  ", ai_settings.api_type, " API，：", ai_settings.model)
	
	print("[APIManager] URL：", url)
	print("[APIManager] HTTPRequest：", http_request.name)
	http_request.request(url, headers, HTTPClient.METHOD_POST, data)
	return http_request

# GenerateAI
func generate_decision(prompt: String, character_name: String = "") -> HTTPRequest:
	return await generate_dialog(prompt, character_name)
