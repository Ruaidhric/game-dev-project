class_name Projectile extends Area2D

@export var speed: float = 1000.0
@export var lifetime: float = 0
@export var pierce: bool = false
@export var breaks_on_walls: bool = true

var direction := Vector2.RIGHT

func start(pos: Vector2, dir: Vector2) -> void:
	global_position = pos
	direction = dir
	rotation = dir.angle()

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if lifetime > 0.0:
		get_tree().create_timer(lifetime).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hit"):
		body.hit()
		if not pierce:
			queue_free()
	elif breaks_on_walls:
		queue_free()
	else:
		queue_free()
