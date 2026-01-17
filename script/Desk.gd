extends StaticBody2D

@export var base_z_index: int = 0  # Base z-index order
@export var y_threshold: float = 32.0  # Y-axis threshold for determining front/back relationships

func _ready():
	# Set initial z-index order
	z_index = base_z_index + 1
	
	# Add timer to periodically update z-index order
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = 0.1  # Update every 0.1 seconds
	timer.timeout.connect(_update_z_order)
	timer.start()

func _update_z_order():
	# Getall characters and chairs
	var characters = get_tree().get_nodes_in_group("controllable_characters")
	var chairs = get_tree().get_nodes_in_group("chairs")  # chairs
	
	# GetY
	var desk_y = global_position.y
	
	# Check
	for character in characters:
		if abs(character.global_position.y - desk_y) <= y_threshold:
			if character.global_position.y < desk_y:
				# 
				z_index = character.z_index + 1
			else:
				# 
				z_index = character.z_index - 1
	
	# Check
	for chair in chairs:
		if abs(chair.global_position.y - desk_y) <= y_threshold:
			if chair.global_position.y < desk_y:
				# 
				z_index = max(z_index, chair.z_index + 1)
			else:
				# 
				z_index = min(z_index, chair.z_index - 1)
