extends Node2D

# Executes once the room loads into the game
func _ready() -> void:
	# Determine the player's spawn position
	if NavigationManager.spawn_position == "top":
		$LittleDude.global_position = $Spawnpoints/entry_top.global_position
	elif NavigationManager.spawn_position == "bottom":
		$LittleDude.global_position = $Spawnpoints/entry_bottom.global_position
	elif NavigationManager.spawn_position == "left":
		$LittleDude.global_position = $Spawnpoints/entry_left.global_position
	elif NavigationManager.spawn_position == "right":
		$LittleDude.global_position = $Spawnpoints/entry_right.global_position
	
	# Determine the correct door
	var correct_direction = NavigationManager.get_current_door()
	
	# Temporary, remove later - update label to show which direction is correct
	# $direction_label.text = correct_direction
	
	# Update the correct door to have correct door marked as true
	if correct_direction == "top":
		$Doors/TopDoor.correct_door = true
	elif correct_direction == "bottom":
		$Doors/BottomDoor.correct_door = true
	elif correct_direction == "left":
		$Doors/LeftDoor.correct_door = true
	elif correct_direction == "right":
		$Doors/RightDoor.correct_door = true
