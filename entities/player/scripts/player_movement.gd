extends CharacterBody2D

@export var speed: float = 420.0
@onready var anim: AnimatedSprite2D = $Marker2D/AnimatedSprite2D

var melee := false
var weapon: Weapon = null
var nearby_weapons: Array[Weapon] = []
@onready var hand: Marker2D = $Marker2D

func _physics_process(_delta: float) -> void:
	# Execute movement. Player will move when requested, barring collisions
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	move_and_slide()
	if weapon and not melee:
		var wants_fire := Input.is_action_pressed("attack") if weapon.automatic \
			else Input.is_action_just_pressed("attack")
		if wants_fire:
			weapon.fire(global_position.direction_to(get_global_mouse_position()))
	
	if melee:
		return
	play_move_anim()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("melee") and not melee:
		melee = true
		anim.play("melee")
	if event.is_action_pressed("pickup"):
		pick_up()
	if event.is_action_pressed("throw") and weapon:
		throw_weapon()
		
func _ready() -> void:
	anim.animation_finished.connect(_on_animation_finished)

func _on_animation_finished() -> void:
	if anim.animation == &"melee":
		melee = false
		
func pick_up() -> void:
	if nearby_weapons.is_empty():
		return
	# Of the weapons in reach, take the one closest to the mouse
	var mouse := get_global_mouse_position()
	var best: Weapon = nearby_weapons[0]
	for w in nearby_weapons:
		if mouse.distance_to(w.global_position) < mouse.distance_to(best.global_position):
			best = w
	if weapon:
		throw_weapon()   # swap: toss the current one
	nearby_weapons.erase(best)
	weapon = best
	weapon.equip(hand)

func throw_weapon() -> void:
	var dir := global_position.direction_to(get_global_mouse_position())
	var w := weapon
	weapon = null
	w.throw(get_tree().current_scene, global_position, dir)
	
func play_move_anim() -> void:
	var moving := velocity.length() > 0.0
	var anim_to_play := "walk" if moving else "idle"

	if weapon and weapon.anim_name != "":
		var walk_anim := "walk_" + weapon.anim_name
		var stand_anim := "stand_" + weapon.anim_name
		if moving and anim.sprite_frames.has_animation(walk_anim):
			anim_to_play = walk_anim
		elif anim.sprite_frames.has_animation(stand_anim):
			anim_to_play = stand_anim

	anim.play(anim_to_play)
