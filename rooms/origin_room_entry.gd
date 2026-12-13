extends Node2D

# Executes once the room loads into the game
func _ready() -> void:
	var player = get_tree().current_scene.get_node("LittleDude")
	
	# Shuffle the room order if the player spawns in or enters origin
	NavigationManager.shuffle_rooms()
	
	# If the player just started, spawn in centre of the room
	# Otherwise the below executes, the player spawns by a door
	if NavigationManager.spawn_position != "":
		if NavigationManager.spawn_position == "top":
			player.global_position = $Spawnpoints/entry_top.global_position
		elif NavigationManager.spawn_position == "bottom":
			player.global_position = $Spawnpoints/entry_bottom.global_position
		elif NavigationManager.spawn_position == "left":
			player.global_position = $Spawnpoints/entry_left.global_position
		elif NavigationManager.spawn_position == "right":
			player.global_position = $Spawnpoints/entry_right.global_position
