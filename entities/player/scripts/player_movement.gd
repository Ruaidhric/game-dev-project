extends CharacterBody2D

@export var speed: float = 420.0
const bullet: PackedScene = preload("res://entities/player/Bullet.tscn") 
@onready var anim: AnimatedSprite2D = $Marker2D/AnimatedSprite2D
var melee := false

func _physics_process(_delta: float) -> void:
	# Execute movement. Player will move when requested, barring collisions
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	move_and_slide()
	
	if melee:
		return
	if velocity.length() > 0.0:
		anim.play("walk")
	else:
		anim.play("idle")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and not melee:
		var inst: Bullet = bullet.instantiate()
		var direction: Vector2 = global_position.direction_to(get_global_mouse_position())
		get_tree().current_scene.add_child(inst)
		inst.start(global_position, direction)
		get_viewport().set_input_as_handled()
	if event.is_action_pressed("melee") and not melee:
		melee = true
		anim.play("melee")
		
func _ready() -> void:
	anim.animation_finished.connect(_on_animation_finished)

func _on_animation_finished() -> void:
	if anim.animation == &"melee":
		melee = false
