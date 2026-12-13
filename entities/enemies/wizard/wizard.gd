extends Enemy

@export var slash_scene: PackedScene
@export var attack_range: float = 70.0
@export var windup_time: float = 0.4
@export var recover_time: float = 0.6

enum State { CHASE, WINDUP, RECOVER }
var state := State.CHASE
var _timer := 0.0
var _attack_dir := Vector2.RIGHT

func _think(delta: float) -> void:
	if not aggro:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	match state:
		State.CHASE:
			velocity = dir_to_player() * move_speed
			if global_position.distance_to(player.global_position) <= attack_range:
				state = State.WINDUP
				_timer = windup_time
				_attack_dir = dir_to_player()
				modulate = Color(1.0, 0.5, 0.5)
		State.WINDUP:
			velocity = Vector2.ZERO
			_timer -= delta
			if _timer <= 0.0:
				spawn_projectile(slash_scene, _attack_dir)
				modulate = Color.WHITE
				state = State.RECOVER
				_timer = recover_time
		State.RECOVER:
			velocity = Vector2.ZERO
			_timer -= delta
			if _timer <= 0.0:
				state = State.CHASE
	move_and_slide()
	
func _update_visuals() -> void:
	super()
	if aggro:
		$Marker2D.rotation = dir_to_player().angle()
