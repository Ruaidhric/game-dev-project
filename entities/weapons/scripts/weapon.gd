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

@export_group("Sounds")
@export var fire_sound: AudioStream
@export var pickup_sound: AudioStream
@export var throw_sound: AudioStream
@export var fire_pitch_variation: float = 0.08


var ammo: int
var held := false
var _cooldown := 0.0

var velocity := Vector2.ZERO

@onready var muzzle: Marker2D = $Muzzle

var _fire_player: AudioStreamPlayer2D
var _pickup_player: AudioStreamPlayer2D
var _throw_player: AudioStreamPlayer2D

func _ready() -> void:
	ammo = max_ammo
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_fire_player = _make_player(fire_sound, 4)
	_pickup_player = _make_player(pickup_sound, 1)
	_throw_player = _make_player(throw_sound, 1)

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
	_play(_fire_player, fire_pitch_variation)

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
	set_deferred("monitoring", false)
	reparent(hand, false)
	position = hold_offset
	rotation = 0.0
	_play(_pickup_player)

func throw(pos: Vector2, dir: Vector2) -> void:
	$Sprite2D.show()
	held = false
	reparent(get_tree().current_scene.get_node("CurrentRoom").get_child(0), false)
	global_position = pos
	rotation = 0.0
	velocity = dir * throw_speed
	set_deferred("monitoring", true)
	_play(_throw_player)

func _make_player(stream: AudioStream, polyphony: int) -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.stream = stream
	p.max_polyphony = polyphony
	add_child(p)
	return p

func _play(player: AudioStreamPlayer2D, pitch_variation := 0.0) -> void:
	if player.stream == null:
		return   # no sound assigned for this weapon: stay silent
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()
