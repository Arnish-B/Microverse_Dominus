extends CharacterBody2D

@export var speed = 100.0
var target_position = Vector2.ZERO
var is_selected = false
var is_sitting = false
var facing_direction = "down"  # ：record character facing direction
var navigation_path: Array = []
var path_index = 0
var near_chair = null  # ：current nearby chair
var current_chair = null  # ：
var target_chair = null  # ：（）
var auto_sit_enabled = false  # ：

# AI
var ai_agent: AIAgent

# 
var stuck_timer = 0.0
var last_position = Vector2.ZERO
var stuck_threshold = 2.0  # （）
var avoidance_force = Vector2.ZERO
var avoidance_timer = 0.0
var recalculate_count = 0  # 
var max_recalculate_attempts = 3  # 
var last_avoidance_direction = Vector2.ZERO  # 
var direction_stability_timer = 0.0  # 

func _ready():
	add_to_group("controllable_characters")
	
	# CreateChatHistory
	if not has_node("ChatHistory"):
		var chat_history_scene = load("res://scene/ChatHistory.tscn")
		var chat_history = chat_history_scene.instantiate()
		add_child(chat_history)
	
	# CreateAI
	ai_agent = AIAgent.new()
	add_child(ai_agent)
	
	# CreateAI
	create_ai_model_label()
	
	# Settings
	$AnimatedSprite2D.play("idle_" + facing_direction)

func set_selected(selected: bool):
	is_selected = selected
	# AI
	ai_agent.toggle_player_control(selected)
	# ,

func move_to(target: Vector2):
	if is_sitting:
		return
		
	# 
	if not auto_sit_enabled:
		target_chair = null
	
	# 
	var navigation_map = get_world_2d().navigation_map
	
	# Settings
	var path_params = NavigationPathQueryParameters2D.new()
	path_params.map = navigation_map
	path_params.start_position = global_position
	path_params.target_position = target
	path_params.path_postprocessing = NavigationPathQueryParameters2D.PATH_POSTPROCESSING_CORRIDORFUNNEL # 
	# ：PATH_SIMPLIFICATION_EDGECENTERED Godot
	
	# Get
	var path_result = NavigationPathQueryResult2D.new()
	NavigationServer2D.query_path(path_params, path_result)
	navigation_path = path_result.path
	
	# ，
	if navigation_path.is_empty():
		navigation_path = [global_position, target]
	
	# 
	print(": ", navigation_path.size())
	print(": ", global_position)
	print(": ", target)
	
	path_index = 0
	target_position = target
	# Reset
	stuck_timer = 0.0
	last_position = global_position
	avoidance_force = Vector2.ZERO
	avoidance_timer = 0.0
	recalculate_count = 0  # Reset

#  - 
func _calculate_avoidance_direction(desired_direction: Vector2) -> Vector2:
	var space_state = get_world_2d().direct_space_state
	var final_direction = desired_direction
	
	# 
	var detection_distance = 35.0
	var front_query = PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + desired_direction * detection_distance
	)
	front_query.exclude = [self]
	front_query.collision_mask = 1
	
	var front_result = space_state.intersect_ray(front_query)
	
	# 
	if front_result:
		var obstacle_distance = global_position.distance_to(front_result.position)
		
		# 
		if obstacle_distance < 30.0:
			# Calculate - 
			var obstacle_normal = front_result.normal
			var avoidance_direction = Vector2.ZERO
			
			# 
			if direction_stability_timer > 0 and last_avoidance_direction != Vector2.ZERO:
				avoidance_direction = last_avoidance_direction
				direction_stability_timer -= get_physics_process_delta_time()
			else:
				# Calculate
				var left_direction = desired_direction.rotated(deg_to_rad(-90))
				var right_direction = desired_direction.rotated(deg_to_rad(90))
				
				# 
				var left_clear = _is_direction_clear(left_direction, 25.0)
				var right_clear = _is_direction_clear(right_direction, 25.0)
				
				if left_clear and not right_clear:
					avoidance_direction = left_direction
				elif right_clear and not left_clear:
					avoidance_direction = right_direction
				elif left_clear and right_clear:
					# ，
					var target_dir = (target_position - global_position).normalized()
					if left_direction.dot(target_dir) > right_direction.dot(target_dir):
						avoidance_direction = left_direction
					else:
						avoidance_direction = right_direction
				else:
					# ，
					avoidance_direction = obstacle_normal
				
				# 
				last_avoidance_direction = avoidance_direction
				direction_stability_timer = 0.8  # 0.8
			
			# ，
			var blend_factor = min(1.0, (30.0 - obstacle_distance) / 15.0)  # Distance
			final_direction = desired_direction.lerp(avoidance_direction, blend_factor * 0.6)
			final_direction = final_direction.normalized()
			
			# Settings
			avoidance_force = avoidance_direction.normalized()
			avoidance_timer = 0.5  # 
	else:
		# 
		direction_stability_timer = 0.0
		last_avoidance_direction = Vector2.ZERO
	
	# ，
	if avoidance_timer > 0:
		final_direction = final_direction.lerp(avoidance_force, 0.3)
		final_direction = final_direction.normalized()
		avoidance_timer -= get_physics_process_delta_time()
	
	return final_direction

# 
func _is_direction_clear(direction: Vector2, distance: float) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(
		global_position,
		global_position + direction * distance
	)
	query.exclude = [self]
	query.collision_mask = 1
	
	var result = space_state.intersect_ray(query)
	return result.is_empty()

#  - 
func _check_if_stuck(delta: float):
	var movement_threshold = 5.0  # 
	
	if global_position.distance_to(last_position) < movement_threshold:
		stuck_timer += delta
	else:
		stuck_timer = 0.0
		last_position = global_position
		recalculate_count = 0  # Reset
	
	# ，
	if stuck_timer > stuck_threshold and navigation_path.size() > 0 and recalculate_count < max_recalculate_attempts:
		print("[CharacterController] %s ，%d" % [name, recalculate_count + 1])
		_recalculate_path()
		stuck_timer = 0.0
	elif recalculate_count >= max_recalculate_attempts:
		# ，
		print("[CharacterController] %s ，" % name)
		navigation_path = [global_position, target_position]
		path_index = 0
		stuck_timer = 0.0
		recalculate_count = 0

# 
func _recalculate_path():
	if target_position != Vector2.ZERO:
		recalculate_count += 1
		
		# ，
		var offset_range = 30.0 + (recalculate_count * 20.0)
		var offset_target = target_position + Vector2(randf_range(-offset_range, offset_range), randf_range(-offset_range, offset_range))
		
		# ，move_to
		var navigation_map = get_world_2d().navigation_map
		var path_params = NavigationPathQueryParameters2D.new()
		path_params.map = navigation_map
		path_params.start_position = global_position
		path_params.target_position = offset_target
		path_params.path_postprocessing = NavigationPathQueryParameters2D.PATH_POSTPROCESSING_CORRIDORFUNNEL
		
		var path_result = NavigationPathQueryResult2D.new()
		NavigationServer2D.query_path(path_params, path_result)
		navigation_path = path_result.path
		
		if navigation_path.is_empty():
			navigation_path = [global_position, offset_target]
		
		path_index = 0
		print("[CharacterController] %s ，: %d" % [name, navigation_path.size()])

func _physics_process(delta):
	# AI
	if not is_selected and ai_agent.is_player_controlled:
		return
		
	# Handle - 
	var input_direction = Vector2.ZERO
	if is_selected:
		input_direction.x = Input.get_axis("move_left", "move_right")
		input_direction.y = Input.get_axis("move_up", "move_down")
		input_direction = input_direction.normalized()
	
	if input_direction != Vector2.ZERO:
		# Key，
		navigation_path.clear()
		target_position = Vector2.ZERO
		velocity = input_direction * speed
		
		if abs(input_direction.x) > abs(input_direction.y):
			facing_direction = "right" if input_direction.x > 0 else "left"
	elif navigation_path.size() > 0:
		# 
		if path_index < navigation_path.size():
			var next_point = navigation_path[path_index]
			var direction = (next_point - global_position).normalized()
			
			# 
			var final_direction = _calculate_avoidance_direction(direction)
			
			# Root，
			var distance_to_target = global_position.distance_to(next_point)
			var adjusted_speed = speed
			
			# ，
			if path_index == navigation_path.size() - 1 and distance_to_target < 50:
				adjusted_speed = lerp(speed * 0.4, speed, distance_to_target / 50)
			
			# Ensuredirection
			if final_direction != Vector2.ZERO:
				velocity = final_direction * adjusted_speed
			else:
				velocity = Vector2.ZERO
			
			# Update
			if abs(final_direction.x) > abs(final_direction.y):
				facing_direction = "right" if final_direction.x > 0 else "left"
			
			#  - 
			var base_threshold = 12.0
			var speed_factor = velocity.length() / speed
			var arrival_threshold = base_threshold * max(0.5, speed_factor)  # Velocity
			
			if global_position.distance_to(next_point) < arrival_threshold:
				path_index += 1
				
				# ，
				if path_index < navigation_path.size():
					var next_next_point = navigation_path[path_index]
					var next_direction = (next_next_point - global_position).normalized()
					# 
					final_direction = final_direction.lerp(next_direction, 0.2)
			
			# 
			_check_if_stuck(delta)
		else:
			# 
			navigation_path.clear()
			velocity = Vector2.ZERO
			
			# Check
			_check_auto_sit()
	else:
		velocity = Vector2.ZERO
	
	# Update
	update_animation()
	
	if not is_sitting:
		move_and_slide()

func _unhandled_input(event):
	if not is_selected:
		return
		
	if event.is_action_pressed("sit"):
		if near_chair and not is_sitting:
			# ，
			sit_on_chair(near_chair)
		elif current_chair and is_sitting:
			# ，
			stand_up_from_chair()
		else:
			# /
			toggle_sit()

func sit_on_chair(chair):
	if chair.sit_character(self):
		is_sitting = true
		current_chair = chair
		target_position = Vector2.ZERO
		velocity = Vector2.ZERO
		facing_direction = chair.sit_direction
		
		# 
		var anim_name = "sit_" + facing_direction
		if facing_direction == "up":
			anim_name = "sit_up"
		elif facing_direction == "down":
			anim_name = "sit_down"
			
		$AnimatedSprite2D.play(anim_name)
		return true
	return false

func stand_up_from_chair():
	if current_chair and current_chair.stand_up():
		is_sitting = false
		current_chair = null
		
		# ResetZ
		z_index = 0
		
		# Root
		var anim_name = "stand_" + facing_direction
		if facing_direction == "up":
			anim_name = "stand_up"
		elif facing_direction == "down":
			anim_name = "stand_down"
			
		$AnimatedSprite2D.play(anim_name)
		
		# 
		await $AnimatedSprite2D.animation_finished
		
		# 
		$AnimatedSprite2D.play("idle_" + facing_direction)
		
		# Reset
		navigation_path.clear()
		path_index = 0
		target_position = global_position
		velocity = Vector2.ZERO

func toggle_sit():
	# 
	if near_chair:
		return
		
	is_sitting = !is_sitting
	var animated_sprite = $AnimatedSprite2D
	
	if is_sitting:
		target_position = Vector2.ZERO
		velocity = Vector2.ZERO
		animated_sprite.play("sit_" + facing_direction)
	else:
		animated_sprite.play("idle_" + facing_direction)

func update_animation():
	var animated_sprite = $AnimatedSprite2D
	if is_sitting:
		return
		
	if velocity == Vector2.ZERO:
		# Rootidle
		var idle_anim = "idle_" + facing_direction
		animated_sprite.play(idle_anim)
	else:
		if abs(velocity.x) > abs(velocity.y):
			if velocity.x > 0:
				animated_sprite.play("run_right")
				facing_direction = "right"
			else:
				animated_sprite.play("run_left")
				facing_direction = "left"
		else:
			if velocity.y > 0:
				animated_sprite.play("run_down")
				facing_direction = "down"
			else:
				animated_sprite.play("run_up")
				facing_direction = "up"

# 
func move_to_chair(chair):
	if is_sitting or not chair or chair.occupied:
		return false
	
	# Settings
	target_chair = chair
	auto_sit_enabled = true
	
	# Calculate（）
	var approach_position = _calculate_chair_approach_position(chair)
	
	# 
	move_to(approach_position)
	
	print("[CharacterController] %s : %s" % [name, chair.name])
	return true

# Calculate
func _calculate_chair_approach_position(chair) -> Vector2:
	var chair_pos = chair.global_position
	var current_pos = global_position
	
	# Calculate
	var direction_to_chair = (chair_pos - current_pos).normalized()
	
	# （25），
	var distance_to_chair = current_pos.distance_to(chair_pos)
	if distance_to_chair <= 25.0:
		return chair_pos

	# ，25
	# ，25
	var approach_offset = -direction_to_chair * 25.0
	
	return chair_pos + approach_offset

# Check
func _check_auto_sit():
	if not auto_sit_enabled or not target_chair:
		return
	
	# Check
	if target_chair.occupied:
		print("[CharacterController] %s ，" % name)
		target_chair = null
		auto_sit_enabled = false
		return
	
	# Checkinteraction range - 
	var distance_to_chair = global_position.distance_to(target_chair.global_position)
	print("[CharacterController] %s : %.1f " % [name, distance_to_chair])
	
	# interaction range（），interaction area
	if distance_to_chair <= 20.0 or near_chair == target_chair:
		# 
		print("[CharacterController] %s ..." % name)
		if sit_on_chair(target_chair):
			print("[CharacterController] %s " % name)
		else:
			print("[CharacterController] %s " % name)
		
		# Reset
		target_chair = null
		auto_sit_enabled = false
	else:
		# Distance，，
		# ，
		print("[CharacterController] %s  (%.1f)，" % [name, distance_to_chair])
		if sit_on_chair(target_chair):
			print("[CharacterController] %s " % name)
		else:
			print("[CharacterController] %s ，" % name)
		
		# Reset
		target_chair = null
		auto_sit_enabled = false

# CreateAI
func create_ai_model_label():
	# CheckAI
	if has_node("AIModelLabel"):
		return
	
	# LoadAI
	var ai_label_scene = load("res://scene/ui/AIModelLabel.tscn")
	if ai_label_scene:
		var ai_label = ai_label_scene.instantiate()
		ai_label.name = "AIModelLabel"
		
		# Settings（）
		ai_label.position = Vector2(0, 40)  # 40
		
		# Add
		add_child(ai_label)
		
		# ConnectSettingsManager
		var settings_manager = get_node_or_null("/root/SettingsManager")
		if settings_manager and settings_manager.has_signal("settings_changed"):
			settings_manager.settings_changed.connect(_on_ai_settings_changed)
		
		print("[CharacterController] AI：", name)
	else:
		print("[CharacterController] AI")

# Settings
func _on_ai_settings_changed(new_settings):
	var ai_label = get_node_or_null("AIModelLabel")
	if ai_label and ai_label.has_method("refresh_display"):
		ai_label.refresh_display()
		print("[CharacterController] AI：", name)
