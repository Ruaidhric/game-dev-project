extends Node

const ROOM_POOL: Array[String] = [
	"res://rooms/Room1.tscn",
	"res://rooms/Room2.tscn",
	"res://rooms/Room3.tscn",
]

const DOORS: Array[String] = [
	"top",
	"bottom",
	"left",
	"right"
]

var room_sequence: Array[String]
var current_room_index: int

var door_sequence: Array[String]

var rng := RandomNumberGenerator.new()

# Tracks the side of the screen to spawn on, if "" then spawn at centre
var spawn_position: String = ""

# On game boot randomise seed used to generate room sequence
func _ready() -> void:
	rng.seed = hash("placeholder seed")

# Function for room progression upon entering the correct door
func get_next_room() -> String:
	current_room_index += 1
	
	# Move to boss room if all other rooms have been cleared
	if current_room_index >= ROOM_POOL.size():
		return "res://rooms/BossRoom.tscn"
	# Progress to the next room otherwise
	else:
		return room_sequence[current_room_index]

# Function for finding the correct door for the current room
func get_current_door() -> String:
	return door_sequence[current_room_index]

func get_current_room_index() -> int:
	return current_room_index

# Reorder the rooms and reset index back to origin
func shuffle_rooms() -> void:
	current_room_index = -1
	room_sequence.clear()
	var room_pool = ROOM_POOL.duplicate()
	
	# Add all rooms in the pool to the sequence list
	while room_pool.size() > 0:
		# Choose a random room to place next
		var random_index = rng.randi_range(0, room_pool.size() - 1)
		
		# Pop room from pool and append it to the sequence list
		var room = room_pool.pop_at(random_index)
		room_sequence.append(room)
	
	# Reset and reorder navigation direction order
	door_sequence.clear()
	
	for i in range(ROOM_POOL.size()):
		# Select a random direction from the DOORS constant
		var door_direction_index = rng.randi_range(0, DOORS.size()-1)
		door_sequence.append(DOORS[door_direction_index])
