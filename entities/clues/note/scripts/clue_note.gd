extends Area2D

# Is the player close enough to the note to interact with it?
var player_in_range: bool = false
# Is the player currently reading the note?
var riddle_open: bool = false
# The room the player is currently in
var room: Node2D = null

func _ready() -> void:
	# Connect built-in signals to the later helper functions
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Find the player's current room
	room = get_parent().get_parent()

# Check if the player has moved onto the note
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true

# Check if the player has moved off the note
func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false

# Called once every frame (_delta is time passed between frames)
func _process(_delta: float) -> void:
	# If the riddle is open, press Space to close it
	if riddle_open:
		if Input.is_action_just_pressed("ui_accept"):
			room.get_node("RiddleUI").visible = false
			riddle_open = false
		return
		
	# Logic only used in rooms where the note is visible
	if not visible:
		return

	# If the player is standing on the note, press Space to open it
	if player_in_range and Input.is_action_just_pressed("ui_accept"):
		room.get_node("RiddleUI").visible = true
		room.get_node("RiddleUI/RiddlePanel/RiddleLabel").text = room.get_riddle()
		riddle_open = true
