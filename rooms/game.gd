extends Node2D

# Load origin at the start of the game
func _ready() -> void:
	NavigationManager.load_room("res://rooms/Origin.tscn")
