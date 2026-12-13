extends Control

@onready var user_input: LineEdit = $CenterContainer/VBoxContainer/UserInput
@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton

func _ready() -> void:
	# Listen for when the start button is pressed
	start_button.pressed.connect(_on_start_pressed)

# Start a game using the user input as the seed
func _on_start_pressed() -> void:
	NavigationManager.set_seed(user_input.text)
	get_tree().change_scene_to_file("res://rooms/Game.tscn")
