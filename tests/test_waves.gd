extends SceneTree

const WaveDirector = preload("res://scripts/enemies/wave_director.gd")

func _initialize() -> void:
	assert(WaveDirector.get_enemy_count_for_wave(3, 1) == 3, "first wave should use the base enemy count")
	assert(WaveDirector.get_enemy_count_for_wave(3, 2) == 4, "each wave should add one enemy")
	assert(WaveDirector.get_enemy_count_for_wave(3, 5) == 7, "wave scaling should be deterministic")
	assert(WaveDirector.get_enemy_count_for_wave(0, 1) == 1, "a wave should always contain at least one enemy")
	assert(WaveDirector.get_enemy_count_for_wave(3, 0) == 3, "invalid wave numbers should clamp to the first wave")
	print("PASS: wave scaling contract")
	quit()
