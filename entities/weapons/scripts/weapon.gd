class_name Weapon extends Area2D

@export var projectile_scene: PackedScene
@export var max_ammo: int = 30
@export var fire_cooldown: float = 0.3 
@export var spread_degrees: float = 0.0 
@export var automatic: bool = false

@export var hold_offset := Vector2(20, 10)
@export var throw_speed: float = 900.0
@export var friction: float = 1500.0
@export var spin_speed: float = 20.0
@export var min_hit_speed: float = 150.0 

@export var anim_name: String = "" 

var ammo: int
var held := false
var _cooldown := 0.0

var velocity := Vector2.ZERO

@onready var muzzle: Marker2D = $Muzzle

func _ready() -> void:
	ammo = max_ammo
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	_cooldown = max(_cooldown - delta, 0.0)

func is_empty() -> bool:
	return max_ammo != -1 and ammo <= 0 

func fire(direction: Vector2) -> void:
	if not held or is_empty() or _cooldown > 0.0:
		return
	if max_ammo != -1:
		ammo -= 1
	_cooldown = fire_cooldown
	var p: Projectile = projectile_scene.instantiate()
	var spread := deg_to_rad(randf_range(-spread_degrees, spread_degrees))
	get_tree().current_scene.add_child(p)
	p.start(muzzle.global_position, direction.rotated(spread))

func _physics_process(delta: float) -> void:
	if velocity == Vector2.ZERO:
		return
	var motion := velocity * delta

	# Ray along this frame's movement, checking walls only (layer 1)
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + motion, 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if hit:
		global_position = hit.position + hit.normal * 12.0   # rest just in front of the wall
		velocity = Vector2.ZERO
		return

	global_position += motion
	rotation += spin_speed * delta * (velocity.length() / throw_speed)
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if not held:
			body.nearby_weapons.append(self)
	elif body.is_in_group("enemies"):
		if velocity.length() > min_hit_speed:
			body.hit()
		velocity = Vector2.ZERO

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.nearby_weapons.erase(self)

func equip(hand: Node2D) -> void:
	$Sprite2D.hide()
	held = true
	velocity = Vector2.ZERO
	set_deferred("monitoring", false)  # stop detecting while in hand
	reparent(hand, false)
	position = hold_offset
	rotation = 0.0

func throw(pos: Vector2, dir: Vector2) -> void:
	$Sprite2D.show()
	held = false
	reparent(get_tree().current_scene.get_node("CurrentRoom").get_child(0), false)
	global_position = pos
	rotation = 0.0
	velocity = dir * throw_speed
	set_deferred("monitoring", true)
