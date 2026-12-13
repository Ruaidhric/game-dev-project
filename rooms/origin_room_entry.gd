extends Node2D

# Executes once the room loads into the game
func _ready() -> void:
	var player = get_tree().current_scene.get_node("LittleDude")
	
	# Shuffle the room order if the player spawns in or enters origin
	NavigationManager.shuffle_rooms()
	
	# If the player just started, spawn in centre of the room
	# Otherwise the below executes, the player spawns by a door
	if NavigationManager.spawn_position != "":
		player.global_position = $entry_point.global_position
