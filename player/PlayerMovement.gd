extends CharacterBody2D

@export var speed: float = 420.0
# Export makes this variable visible in Inspector panel
const bullet: PackedScene = preload("res://player/bullet.tscn") 

# Built-in engine callback function, automatically run very often
func _physics_process(_delta: float) -> void:
	# Gets direction from WASD/arrow keys
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Apply speed to direction
	velocity = direction * speed
	
	# Execute movement. Player will move when requested, barring collisions
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		var inst: Bullet = bullet.instantiate()
		var direction: Vector2 = global_position.direction_to(get_global_mouse_position())
		get_tree().current_scene.add_child(inst)
		inst.start(global_position, direction)
		get_viewport().set_input_as_handled()
