extends Node

#  Room 
class_name Room

# store all room information
var rooms: Dictionary = {}

func _ready():
	call_deferred("_init_rooms")
# Initialize
func _init_rooms():
	rooms.clear()
	for area in get_tree().get_nodes_in_group("room_area"):
		var room_name = area.room_name
		var room_desc = area.room_desc
		var collision_shape = area.get_node("CollisionShape2D")
		var shape = collision_shape.shape
		# Calculate = Area2D + CollisionShape2D
		var position = area.global_position + collision_shape.position
		var size = Vector2.ZERO
		if shape is RectangleShape2D:
			size = shape.extents * 2
		else:
			size = Vector2(100, 100)
		var room_data = RoomData.new(room_name, position, size, room_desc)
		rooms[area.name] = room_data
		#print("：", room_name, " ：", position, " ：", size)
# Get
func get_current_room(current_rooms: Dictionary, character_position: Vector2) -> RoomData:
	print("： ", character_position.x, ",", character_position.y)
	for room in current_rooms.values():
		if is_position_in_room(character_position, room):
			return room
	return null

# 
func is_position_in_room(pos: Vector2, room: RoomData) -> bool:
	# Ensure
	if room == null or room.position == Vector2.ZERO:
		return false
	
	# Calculate
	var left = room.position.x - room.size.x / 2
	var right = room.position.x + room.size.x / 2
	var top = room.position.y - room.size.y / 2
	var bottom = room.position.y + room.size.y / 2
	
	# 
	return pos.x >= left and pos.x <= right and pos.y >= top and pos.y <= bottom

# Get
func get_room_important_locations(room_name: String) -> Dictionary:
	if rooms.has(room_name):
		return rooms[room_name].important_locations
	return {}
