extends SceneTree

const PlayerHealth = preload("res://scripts/player/player_health.gd")

func _initialize() -> void:
	var health := PlayerHealth.new()
	root.add_child(health)
	health.max_health = 100.0
	health.invulnerability_duration = 0.75
	health.initialize_health()

	assert(is_equal_approx(health.current_health, 100.0), "player should start at maximum health")
	var damage_events: Array[float] = []
	health.damage_received.connect(func(amount: float): damage_events.append(amount))
	assert(health.take_damage(25.0), "first valid hit should be accepted")
	assert(damage_events == [25.0], "accepted damage should emit one feedback event")
	assert(is_equal_approx(health.current_health, 75.0), "accepted hit should reduce health")
	assert(not health.take_damage(25.0), "damage during invulnerability should be rejected")
	assert(is_equal_approx(health.current_health, 75.0), "rejected hit must not reduce health")

	health.advance_invulnerability(0.8)
	assert(health.take_damage(100.0), "hit after invulnerability should be accepted")
	assert(is_equal_approx(health.current_health, 0.0), "health should be clamped to zero")
	assert(health.is_dead(), "zero health should mark player dead")
	assert(not health.take_damage(1.0), "dead player must not receive more damage")
	assert(not health.take_damage(0.0), "zero damage should be ignored")
	assert(not health.take_damage(-5.0), "negative damage should be ignored")

	print("PASS: player health, damage, invulnerability and death")
	quit()
