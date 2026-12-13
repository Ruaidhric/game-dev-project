extends Area2D

# Create a variable of the target room to be navigated to
@export_file("*.tscn") var target_room: String
# Variable of the direction the player will enter the next room from
@export_enum("top", "bottom", "left", "right") var enter_direction: String
# Variable for if the player entered the correct door
@export var correct_door: bool = false

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# When the player walks into the door, trigger _change_scene
	body_entered.connect(_change_scene)

# Move the player character to the new room which the door leads to
func _change_scene(body: Node2D) -> void:
	# Temporary timeout on room transition to prevent multiple transitions
	if not NavigationManager.can_transition:
		return
	
	# If whatever touched the door is a player
	if body is CharacterBody2D:
		# Default the destination to the door's target room (likely origin)
		var destination = target_room
		
		# If the player went through the correct door, overwrite destination
		if correct_door:
			destination = NavigationManager.get_next_room()
		
		# Ensure the player is moving to a real destination
		if destination != "":
			# Spawn in the new room at the corresponding new door
			NavigationManager.spawn_position = enter_direction
			# When the game is ready, move to the new room
			NavigationManager.load_room.call_deferred(destination)
