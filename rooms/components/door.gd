extends Area2D

# Create a variable of the target room to be navigated to
@export_file("*.tscn") var target_room: String
# Variable of the direction the player will enter the next room from
@export_enum("top", "bottom", "left", "right") var enter_direction: String

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# When the player walks into the door, trigger _change_scene
	body_entered.connect(_change_scene)

# Move the player character to the new room which the door leads to
func _change_scene(body: Node2D) -> void:
	# If whatever touched the door is a player, and there is a target room
	if body is CharacterBody2D and target_room != "":
		# Update the global script for room direction entry
		NavigationManager.spawn_position = enter_direction
		# Swap rooms when the game is ready
		get_tree().change_scene_to_file.call_deferred(target_room)
