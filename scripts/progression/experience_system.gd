extends Node

signal level_up(new_level: int)
signal experience_changed(current: int, required: int)

@export var starting_experience_required: int = 10
@export var experience_step_per_level: int = 5

var level: int = 1
var experience: int = 0

var experience_to_next_level: int:
	get:
		return starting_experience_required + (level - 1) * experience_step_per_level

func add_experience(amount: int) -> void:
	if amount <= 0:
		return
	experience += amount
	while experience >= experience_to_next_level:
		experience -= experience_to_next_level
		level += 1
		level_up.emit(level)
	experience_changed.emit(experience, experience_to_next_level)
