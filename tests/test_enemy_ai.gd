extends SceneTree

const EnemyHealth = preload("res://scripts/enemies/enemy_health.gd")

func _initialize() -> void:
	var velocity: Vector2 = EnemyHealth.get_chase_velocity(
		Vector2.ZERO,
		Vector2(100.0, 0.0),
		80.0
	)
	assert(velocity.is_equal_approx(Vector2(80.0, 0.0)), "enemy should move toward the player at configured speed")

	var diagonal: Vector2 = EnemyHealth.get_chase_velocity(
		Vector2.ZERO,
		Vector2(100.0, 100.0),
		100.0
	)
	assert(is_equal_approx(diagonal.length(), 100.0), "diagonal chase speed must not exceed configured speed")

	var stopped: Vector2 = EnemyHealth.get_chase_velocity(
		Vector2(10.0, 10.0),
		Vector2(10.0, 10.0),
		100.0
	)
	assert(stopped == Vector2.ZERO, "enemy should stop when it reaches the target")
	assert(EnemyHealth.get_chase_velocity(Vector2.ZERO, Vector2.RIGHT, 0.0) == Vector2.ZERO, "zero speed should produce no movement")

	print("PASS: enemy chase movement contract")
	quit()
