extends SceneTree

const ExperienceSystem = preload("res://scripts/progression/experience_system.gd")

func _initialize() -> void:
	var progression := ExperienceSystem.new()
	root.add_child(progression)
	assert(progression.level == 1, "new run should start at level one")
	assert(progression.experience == 0, "new run should start with zero experience")
	assert(progression.experience_to_next_level == 10, "first level threshold should be ten XP")

	var levels_gained := []
	progression.connect("level_up", func(new_level: int): levels_gained.append(new_level))
	progression.add_experience(7)
	assert(progression.level == 1, "partial experience should not level up")
	assert(progression.experience == 7, "partial experience should be retained")

	progression.add_experience(18)
	assert(progression.level == 3, "overflow experience should grant multiple levels")
	assert(progression.experience == 0, "exact threshold remainder should be zero")
	assert(levels_gained == [2, 3], "level-up signal should fire for each gained level")

	progression.add_experience(0)
	progression.add_experience(-5)
	assert(progression.level == 3, "non-positive experience should be ignored")
	print("PASS: experience progression contract")
	quit()
