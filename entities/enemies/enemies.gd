class_name Enemy extends CharacterBody2D

signal died

@export var move_speed: float = 150.0
@export var detect_range: float = 450.0
@export var drop_scene: PackedScene
@export var death_sound: AudioStream

const ENEMY_PROJECTILE_LAYER := 1 << 5
const ENEMY_PROJECTILE_MASK := 1 | 2

var dead := false
var aggro := false
var player: Node2D = null

@onready var anim: AnimatedSprite2D = $Marker2D/AnimatedSprite2D

func _ready() -> void:
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	if dead:
		return
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return
	if not aggro and can_see_player():
		aggro = true
		_on_player_spotted()
	_think(delta)
	_update_visuals()

func _think(_delta: float) -> void:
	pass

func _on_player_spotted() -> void:
	pass

func can_see_player() -> bool:
	if global_position.distance_to(player.global_position) > detect_range:
		return false
	var query := PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()

func dir_to_player() -> Vector2:
	return global_position.direction_to(player.global_position)

func spawn_projectile(scene: PackedScene, dir: Vector2, spawn_offset := 24.0) -> Projectile:
	var p: Projectile = scene.instantiate()
	p.collision_layer = ENEMY_PROJECTILE_LAYER
	p.collision_mask = ENEMY_PROJECTILE_MASK
	get_tree().current_scene.get_node("CurrentRoom").get_child(0).add_child(p)
	p.start(global_position + dir * spawn_offset, dir)
	return p

func _update_visuals() -> void:
	var a := "walk" if velocity.length() > 0.0 else "idle"
	if anim.sprite_frames.has_animation(a):
		anim.play(a)

# ---- Damage ----
func hit() -> void:
	if dead:
		return
	dead = true
	die()

func die() -> void:
	died.emit()
	Sfx.play(death_sound, 0.0, 0.08)
	_drop_weapon()
	queue_free()
	
func _drop_weapon() -> void:
	if drop_scene == null:
		return
	var w := drop_scene.instantiate()
	var room := NavigationManager.get_current_room()
	w.position = room.to_local(global_position)
	w.rotation = randf() * TAU
	room.add_child.call_deferred(w)
