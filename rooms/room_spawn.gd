extends Node2D

const RIDDLES: Dictionary = {
	"top": "The truth lies where needles point",
	"bottom": "The truth lies in the fall",
	"left": "The truth lies where daylight fades",
	"right": "The truth lies in the dawn"
}

# Executes once the room loads into the game
func _ready() -> void:
	var player = get_tree().current_scene.get_node("LittleDude")
	
	# Determine the player's spawn position
	if NavigationManager.spawn_position == "top":
		player.global_position = $Spawnpoints/entry_top.global_position
	elif NavigationManager.spawn_position == "bottom":
		player.global_position = $Spawnpoints/entry_bottom.global_position
	elif NavigationManager.spawn_position == "left":
		player.global_position = $Spawnpoints/entry_left.global_position
	elif NavigationManager.spawn_position == "right":
		player.global_position = $Spawnpoints/entry_right.global_position
	
	# Determine the correct door
	var correct_direction = NavigationManager.get_current_door()
	
	# Update the correct door to have correct door marked as true
	if correct_direction == "top":
		$Doors/TopDoor.correct_door = true
	elif correct_direction == "bottom":
		$Doors/BottomDoor.correct_door = true
	elif correct_direction == "left":
		$Doors/LeftDoor.correct_door = true
	elif correct_direction == "right":
		$Doors/RightDoor.correct_door = true
	
	# Initialise all clues as invisible
	$Clues/ClueArrow.visible = false
	$Clues/ClueNote.visible = false
	$Clues/Bloodstains/ClueTopStain.visible = false
	$Clues/Bloodstains/ClueBottomStain.visible = false
	$Clues/Bloodstains/ClueLeftStain.visible = false
	$Clues/Bloodstains/ClueRightStain.visible = false
	
	# Find the clue for the current room
	var room_index = NavigationManager.get_current_room_index()
	
	if room_index == 0:
		$Clues/ClueArrow.visible = true
		
		# Rotate arrow to point in the correct direction (right by default)
		if correct_direction == "bottom":
			$Clues/ClueArrow.rotation_degrees = 90
		elif correct_direction == "left":
			$Clues/ClueArrow.rotation_degrees = 180
		elif correct_direction == "top":
			$Clues/ClueArrow.rotation_degrees = 270
	elif room_index == 1:
		# Display the bloodstain next to the correct door
		if correct_direction == "top":
			$Clues/Bloodstains/ClueTopStain.visible = true
		elif correct_direction == "bottom":
			$Clues/Bloodstains/ClueBottomStain.visible = true
		elif correct_direction == "left":
			$Clues/Bloodstains/ClueLeftStain.visible = true
		elif correct_direction == "right":
			$Clues/Bloodstains/ClueRightStain.visible = true
	elif room_index == 2:
		$Clues/ClueNote.visible = true

func get_riddle() -> String:
	var direction = NavigationManager.get_current_door()
	return RIDDLES.get(direction)
