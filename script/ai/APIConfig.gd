# APIConfig.gd - API Configuration Manager
# Unified management of all API-related configuration information to avoid hardcoding and code duplication

class_name APIConfig

# API type enumeration
enum APIType {
	OLLAMA,
	OPENAI,
	DEEPSEEK,
	DOUBAO,
	GEMINI,
	CLAUDE,
	SILICONFLOW,
	KIMI,
	OPENAI_COMPATIBLE  # New: OpenAI compatible API type
}

# API configuration data structure
class APIProvider:
	var name: String
	var display_name: String
	var url: String
	var models: Array[String]
	var requires_api_key: bool
	var headers_template: Dictionary
	var request_format: String  # "ollama", "openai", "gemini", "claude"
	var response_parser: String  # Response parser type
	
	func _init(n: String, dn: String, u: String, m: Array[String], req_key: bool, headers: Dictionary, req_fmt: String, resp_parser: String):
		name = n
		display_name = dn
		url = u
		models = m
		requires_api_key = req_key
		headers_template = headers
		request_format = req_fmt
		response_parser = resp_parser

# 
static var _providers: Dictionary = {}
static var _initialized: bool = false

# InitializeAPI
static func _initialize():
	if _initialized:
		return
	
	# Ollama
	_providers["Ollama"] = APIProvider.new(
		"Ollama",
		"Ollama (Local)",
		"http://localhost:11434/api/generate",
		["qwen2.5:1.5b", "llama3.2:1b", "llama3.2:3b", "gemma2:2b"],
		false,
		{"Content-Type": "application/json"},
		"ollama",
		"ollama"
	)
	
	# OpenAI configuration
	_providers["OpenAI"] = APIProvider.new(
		"OpenAI",
		"OpenAI",
		"https://api.openai.com/v1/chat/completions",
		["gpt-4o-mini", "gpt-4o", "gpt-3.5-turbo"],
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}"},
		"openai",
		"openai"
	)
	
	# DeepSeek configuration
	_providers["DeepSeek"] = APIProvider.new(
		"DeepSeek",
		"DeepSeek",
		"https://api.deepseek.com/v1/chat/completions",
		["deepseek-chat"],
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}"},
		"openai",
		"openai"
	)
	
	# Doubao configuration
	_providers["Doubao"] = APIProvider.new(
		"Doubao",
		"Doubao (ByteDance)",
		"https://ark.cn-beijing.volces.com/api/v3/chat/completions",
		["doubao-lite-4k", "doubao-lite-32k", "doubao-lite-128k", "doubao-pro-4k", "doubao-pro-32k", "doubao-pro-128k"],
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}"},
		"openai",
		"openai"
	)
	
	# Gemini configuration
	_providers["Gemini"] = APIProvider.new(
		"Gemini",
		"Gemini (Google)",
		"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent",
		["gemini-1.5-flash", "gemini-1.5-pro", "gemini-1.0-pro"],
		true,
		{"Content-Type": "application/json", "x-goog-api-key": "{api_key}"},
		"gemini",
		"gemini"
	)
	
	# Claude configuration
	_providers["Claude"] = APIProvider.new(
		"Claude",
		"Claude (Anthropic)",
		"https://api.anthropic.com/v1/messages",
		["claude-3-5-sonnet-20241022", "claude-3-5-haiku-20241022", "claude-3-opus-20240229"],
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}", "anthropic-version": "2023-06-01"},
		"claude",
		"claude"
	)
	
	# KIMI
	_providers["KIMI"] = APIProvider.new(
		"KIMI",
		"KIMI (Moonshot)",
		"https://api.moonshot.cn/v1/chat/completions",
		["moonshot-v1-8k", "moonshot-v1-32k", "moonshot-v1-128k"],
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}"},
		"openai",
		"openai"
	)


	# SiliconFlow configuration
	_providers["SiliconFlow"] = APIProvider.new(
		"SiliconFlow",
		"SiliconFlow",
		"https://api.siliconflow.cn/v1/chat/completions",
		["deepseek-ai/DeepSeek-V3.1-Terminus", "inclusionAI/Ring-1T", "zai-org/GLM-4.6"],
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}"},
		"openai",
		"openai"
	)
	
# New: OpenAI Compatible universal provider
	# URL uses placeholder, can be replaced at runtime or through configuration file
	_providers["OpenAICompatible"] = APIProvider.new(
		"OpenAICompatible",
		"OpenAI Compatible (Custom)",
		"https://custom-openai-compatible.com/v1/chat/completions",  # Placeholder URL, can be extended for dynamic settings in actual use
		[],  # Model list is empty, specified by user or loaded dynamically
		true,
		{"Content-Type": "application/json", "Authorization": "Bearer {api_key}"},
		"openai",
		"openai"
	)
	
	_initialized = true

# Get all API provider names (automatically includes new ones)
static func get_api_types() -> Array[String]:
	_initialize()
	var result: Array[String] = []
	for key in _providers.keys():
		result.append(key)
	return result

# Get API provider configuration
static func get_provider(api_type: String) -> APIProvider:
	_initialize()
	return _providers.get(api_type, _providers["Ollama"])

# Get model list for specified API
static func get_models_for_api(api_type: String) -> Array[String]:
	_initialize()
	var provider = get_provider(api_type)
	return provider.models

# Check if API requires API key
static func requires_api_key(api_type: String) -> bool:
	_initialize()
	var provider = get_provider(api_type)
	return provider.requires_api_key

# Build request data
static func build_request_data(api_type: String, model: String, prompt: String) -> Dictionary:
	_initialize()
	var provider = get_provider(api_type)
	
	match provider.request_format:
		"ollama":
			return {
				"model": model,
				"prompt": prompt,
				"stream": false
			}
		"openai":
			return {
				"model": model,
				"messages": [{
					"role": "user",
					"content": prompt
				}]
			}
		"gemini":
			return {
				"contents": [{
					"parts": [{
						"text": prompt
					}]
				}]
			}
		"claude":
			return {
				"model": model,
				"max_tokens": 1024,
				"messages": [{
					"role": "user",
					"content": prompt
				}]
			}
		_:
			return {}

# Build request headers
static func build_headers(api_type: String, api_key: String) -> Array[String]:
	_initialize()
	var provider = get_provider(api_type)
	var headers: Array[String] = []
	
	for key in provider.headers_template:
		var value = provider.headers_template[key]
		if value.find("{api_key}") != -1:
			value = value.replace("{api_key}", api_key)
		headers.append(key + ": " + value)
	
	return headers

# GetURL（，URL，）
static func get_url(api_type: String, model: String = "") -> String:
	_initialize()
	var provider = get_provider(api_type)
	var url = provider.url
	
	if url.find("{model}") != -1:
		url = url.replace("{model}", model)
	
	# ：api_typeOpenAICompatible，（URL）
	# if api_type == "OpenAICompatible":
	#     url = GlobalConfig.custom_openai_url  # ，
	 
	return url

# Parse API response
static func parse_response(api_type: String, response: Dictionary, character_name: String = "") -> String:
	_initialize()
	var provider = get_provider(api_type)
	
	match provider.response_parser:
		"ollama":
			if not "response" in response:
				print("[APIConfig] %s Ollama API：response" % character_name)
				return ""
			return response.response
		
		"openai":
			if not "choices" in response or not response.has("choices") or response.choices.size() == 0:
				print("[APIConfig] %s OpenAIAPI：choices" % character_name)
				return ""
			if not response.choices[0].has("message") or not response.choices[0].message.has("content"):
				print("[APIConfig] %s OpenAIAPI：messagecontent" % character_name)
				return ""
			return response.choices[0].message.content
		
		"gemini":
			if not "candidates" in response or response.candidates.size() == 0:
				print("[APIConfig] %s Gemini API：candidates" % character_name)
				return ""
			if not response.candidates[0].has("content") or not response.candidates[0].content.has("parts") or response.candidates[0].content.parts.size() == 0:
				print("[APIConfig] %s Gemini API：contentparts" % character_name)
				return ""
			return response.candidates[0].content.parts[0].text
		
		"claude":
			if not "content" in response or response.content.size() == 0:
				print("[APIConfig] %s Claude API：content" % character_name)
				return ""
			if not response.content[0].has("text"):
				print("[APIConfig] %s Claude API：text" % character_name)
				return ""
			return response.content[0].text
		
		_:
			print("[APIConfig] %s API，" % character_name)
			return ""
