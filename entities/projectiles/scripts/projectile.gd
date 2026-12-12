class_name Projectile extends Area2D

@export var speed: float = 1000.0
@export var lifetime: float = 0
@export var pierce: bool = false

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
	if body.is_in_group("Player"):
		return
	if body is StaticBody2D or body is TileMapLayer:
		queue_free()
	if not pierce:
		queue_free()
