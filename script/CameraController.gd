extends Camera2D

@export var follow_speed: float = 5.0  # camera follow speed
@export var zoom_level: float = 0.8    # default zoom level（global view，show more content）
@export var character_zoom: float = 1.5  # zoom level when following character
@export var drag_speed: float = 1.0  # 
@export var zoom_speed: float = 0.1  # 
@export var min_zoom: float = 0.5  # 
@export var max_zoom: float = 2.0  #  

var target: Node2D = null
var original_position: Vector2
var is_dragging: bool = false
var drag_start_position: Vector2
var camera_start_position: Vector2
var manual_position: Vector2  # 
var is_manual_mode: bool = false  # 
var manual_zoom: float = 0.8  # 

func _ready():
		# Settings（）
		position = Vector2(576, 320)  # 
		# Save
		original_position = position
		manual_position = position
		# Settingsglobal view
		zoom = Vector2(zoom_level, zoom_level)
		make_current()

func _process(delta):
	if is_manual_mode:
		# ：
		position = position.lerp(manual_position, follow_speed * delta)
		zoom = zoom.lerp(Vector2(manual_zoom, manual_zoom), follow_speed * delta)
	elif target:
		# 
		position = position.lerp(target.position, follow_speed * delta)
		# 
		zoom = zoom.lerp(Vector2(character_zoom, character_zoom), follow_speed * delta)
	else:
		# ，
		position = position.lerp(original_position, follow_speed * delta)
		zoom = zoom.lerp(Vector2(zoom_level, zoom_level), follow_speed * delta)

func _input(event):
	# Handle
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				# Start
				is_dragging = true
				drag_start_position = event.position
				camera_start_position = position
				# Save
				manual_zoom = zoom.x
			else:
				# End
				is_dragging = false
	
	if event is InputEventMouseMotion and is_dragging:
		# 
		var mouse_delta = event.position - drag_start_position
		# （）
		var world_delta = mouse_delta / zoom.x * drag_speed
		manual_position = camera_start_position - world_delta
		is_manual_mode = true
	
	# Handle
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			# 
			zoom_camera(zoom_speed)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			# 
			zoom_camera(-zoom_speed)
	
	# Handle
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		restore_view()

func zoom_camera(delta_zoom: float):
	"""，"""
	var current_zoom = zoom.x
	var new_zoom = clamp(current_zoom + delta_zoom, min_zoom, max_zoom)
	
	if is_manual_mode:
		# manual_zoom
		manual_zoom = new_zoom
	elif target:
		# character_zoom
		character_zoom = new_zoom
	else:
		# zoom_level
		zoom_level = new_zoom

func restore_view():
	"""，"""
	is_manual_mode = false
	if target:
		# 
		follow_character(target)
	else:
		# 
		position = original_position
		zoom = Vector2(zoom_level, zoom_level)

func follow_character(character: Node2D):
	if character:
		target = character
		is_manual_mode = false  # 
	else:
		target = null
