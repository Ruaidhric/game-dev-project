class_name Weapon extends Area2D

@export var projectile_scene: PackedScene
@export var max_ammo: int = 30
@export var fire_cooldown: float = 0.3 
@export var spread_degrees: float = 0.0 
@export var automatic: bool = false

var ammo: int
var held := false
var _cooldown := 0.0

@onready var muzzle: Marker2D = $Muzzle

func _ready() -> void:
	ammo = max_ammo

func _process(delta: float) -> void:
	_cooldown = max(_cooldown - delta, 0.0)

func is_empty() -> bool:
	return ammo != 1 and ammo <= 0 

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
