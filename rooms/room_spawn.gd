extends Node2D

# Executes once the room loads into the game
func _ready() -> void:
	if NavigationManager.spawn_position == "top":
		$LittleDude.global_position = $entry_top.global_position
	elif NavigationManager.spawn_position == "bottom":
		$LittleDude.global_position = $entry_bottom.global_position
	elif NavigationManager.spawn_position == "left":
		$LittleDude.global_position = $entry_left.global_position
	elif NavigationManager.spawn_position == "right":
		$LittleDude.global_position = $entry_right.global_position
