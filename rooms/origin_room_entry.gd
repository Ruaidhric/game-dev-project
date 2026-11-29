extends Node2D

# Executes once the room loads into the game
func _ready() -> void:
	# Shuffle the room order if the player spawns in or enters origin
	NavigationManager.shuffle_rooms()
	
	# If the player just started, spawn in centre of the room
	# Otherwise the below executes, the player spawns at the bottom of the room
	if NavigationManager.spawn_position != "":
		$LittleDude.global_position = $entry_point.global_position
