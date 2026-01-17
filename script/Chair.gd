extends StaticBody2D

@export var sit_position: Vector2 = Vector2.ZERO  # Character sitting position offset
@export var sit_direction: String = "right"  # Character facing direction when sitting
@export var base_z_index: int = 0  # Base z-order
var occupied = false
var current_character = null

func _ready():
	# Add chair to chairs group
	add_to_group("chairs")
	# Addinteraction area
	var interaction_area = Area2D.new()
	var collision_shape = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 32  # interaction range
	collision_shape.shape = shape
	interaction_area.add_child(collision_shape)
	add_child(interaction_area)
	
	# Connect signals
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)
	
	# Set chair's z-index order
	z_index = base_z_index

func _draw():
	# Draw sitting position indicator (visible only in editor)
	if Engine.is_editor_hint():
		draw_circle(sit_position, 5, Color.RED)
		# Draw a line from chair center to sitting position
		draw_line(Vector2.ZERO, sit_position, Color.YELLOW, 2)

func _on_body_entered(body: Node2D):
	if body.is_in_group("controllable_characters"):
		body.near_chair = self

func _on_body_exited(body: Node2D):
	if body.is_in_group("controllable_characters") and body.near_chair == self:
		body.near_chair = null

# Check if click position is on the chair
func is_clicked_on(click_position: Vector2) -> bool:
	var distance = global_position.distance_to(click_position)
	return distance <= 32.0  # Chair's click detection range

# Get chair's sitting position (global coordinates)
func get_sit_position() -> Vector2:
	return global_position + sit_position

func sit_character(character: CharacterBody2D):
	if occupied:
		return false
		
	occupied = true
	current_character = character
	
	# Move character to the chair's sitting position
	character.global_position = global_position + sit_position
	
	# Adjust z-index based on sitting posture
	if sit_direction == "up":
		# Character behind chair
		character.z_index = base_z_index  # Character stays at base layer
		z_index = base_z_index + 1  # Chair moves above character
	else:
		# Character in front of chair
		character.z_index = base_z_index + 1  # Character in front of chair
		z_index = base_z_index  # Chair stays in place
	
	return true

func stand_up():
	if current_character:
		# Calculate position after standing up (16px behind chair)
		var stand_up_offset = Vector2.ZERO
		if sit_direction == "up":
			# Chair facing up, character stands below (behind)
			stand_up_offset = Vector2(0, 16)
		elif sit_direction == "down":
			# Chair facing down, character stands above (behind)
			stand_up_offset = Vector2(0, -20)
		elif sit_direction == "left":
			# Chair facing left, character stands to the right (behind)
			stand_up_offset = Vector2(16, 0)
		elif sit_direction == "right":
			# Chair facing right, character stands to the left (behind)
			stand_up_offset = Vector2(-20, 0)
		
		# Move character to position behind chair
		current_character.global_position = global_position + stand_up_offset
		
		# Reset z-index order
		current_character.z_index = base_z_index  # Character back to base layer
		z_index = base_z_index  # Chair back to default layer
		occupied = false
		current_character = null
		return true
	return false
