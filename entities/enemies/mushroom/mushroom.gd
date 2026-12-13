extends Enemy

@export var projectile_scene: PackedScene
@export var projectile_speed: float = 300.0
@export var preferred_range: float = 250.0
@export var range_tolerance: float = 50.0
@export var fire_cooldown: float = 1.5
@export var first_shot_delay: float = 0.8

var _cooldown := 0.0
var _strafe_dir := 1.0

func _on_player_spotted() -> void:
	_cooldown = first_shot_delay

func _think(delta: float) -> void:
	if not aggro:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var dir := dir_to_player()
	var dist := global_position.distance_to(player.global_position)

	if dist > preferred_range + range_tolerance:
		velocity = dir * move_speed
	elif dist < preferred_range - range_tolerance:
		velocity = -dir * move_speed
	else:
		velocity = dir.orthogonal() * _strafe_dir * move_speed

	move_and_slide()
	if get_slide_collision_count() > 0:
		_strafe_dir *= -1.0

	_cooldown -= delta
	if _cooldown <= 0.0 and can_see_player():
		var p := spawn_projectile(projectile_scene, dir)
		p.speed = projectile_speed
		_cooldown = fire_cooldown
		_strafe_dir = [-1.0, 1.0].pick_random()
