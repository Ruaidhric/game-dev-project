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
var can_transition: bool = true

var door_sequence: Array[String]

var rng := RandomNumberGenerator.new()

# Tracks the side of the screen to spawn on, if "" then spawn at centre
var spawn_position: String = ""

var current_seed: String = ""

func set_seed(user_input: String) -> void:
	# Clean the user input to find the seed to use
	var cleaned_seed = user_input.strip_edges()
	
	# Choose a random seed if none is specified
	if cleaned_seed == "":
		rng.randomize()
		# Use a random integer as the seed
		current_seed = str(rng.randi())
	else:
		current_seed = cleaned_seed
	
	rng.seed = hash(current_seed)

# Function for room progression upon entering the correct door
func get_next_room() -> String:
	current_room_index += 1
	
	# Move to boss room if all other rooms have been cleared
	if current_room_index >= ROOM_POOL.size():
		# No boss in the demo so goes to win screen instead of boss room
		return "res://ui/WinScreen.tscn"
	# Progress to the next room otherwise
	else:
		return room_sequence[current_room_index]

# Function for finding the correct door for the current room
func get_current_door() -> String:
	return door_sequence[current_room_index]

func get_current_room() -> Node:
	return get_tree().current_scene.get_node("CurrentRoom").get_child(0)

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

func load_room(new_room_path: String) -> void:
	# If the player has won the game, go to win screen instead of loading a room
	if new_room_path == "res://ui/WinScreen.tscn":
		spawn_position = ""
		can_transition = true
		get_tree().change_scene_to_file.call_deferred(new_room_path)
		return
	
	# Reset the player's health between rooms
	get_tree().get_first_node_in_group("player").shield = true
	
	can_transition = false
	
	var game = get_tree().current_scene
	var current_room = game.get_node("CurrentRoom")
	
	# Remove all previous rooms still in Game
	for child in current_room.get_children():
		# Immediately detach the room from Game
		current_room.remove_child(child)
		# Delete the room from memory at the end of the frame
		child.queue_free()
	
	# Load the new room into the game
	var new_room = load(new_room_path).instantiate()
	current_room.add_child(new_room)
	
	# Reenable door transitions after a one second timeout has completed
	await get_tree().create_timer(0.1).timeout
	can_transition = true
