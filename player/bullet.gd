class_name Bullet extends CharacterBody2D

const speed: int = 1000

func _physics_process(_delta: float) -> void:
	move_and_slide()

func start(start_pos: Vector2, direction: Vector2) -> void:
	global_position = start_pos
	rotation = direction.angle()
	velocity = direction * speed
