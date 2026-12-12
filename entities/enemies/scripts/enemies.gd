class_name Enemy extends CharacterBody2D

signal died

var dead := false

func _ready() -> void:
	add_to_group("enemies")   # every enemy is in the group automatically

# Called by anything that damages an enemy. One hit = dead.
func hit() -> void:
	if dead:
		return   # stops two bullets in the same frame killing it twice
	dead = true
	die()

func die() -> void:
	died.emit()
	# Death effects go here (your mate's part). For now: vanish.
	queue_free()
