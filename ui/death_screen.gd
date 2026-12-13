extends Control

func _ready() -> void:
	# Wait for 3 seconds then change back to the title screen
	await get_tree().create_timer(2).timeout
	get_tree().change_scene_to_file("res://ui/StartScreen.tscn")
