extends CharacterBody2D

@export var speed: float = 420.0
# Export makes this variable visible in Inspector panel

# Built-in engine callback function, automatically run very often
func _physics_process(_delta: float) -> void:
	# Gets direction from WASD/arrow keys
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Apply speed to direction
	velocity = direction * speed
	
	# Execute movement. Player will move when requested, barring collisions
	move_and_slide()
