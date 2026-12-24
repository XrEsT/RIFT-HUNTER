extends SceneTree

const EnemyScene = preload("res://scenes/enemies/basic_enemy.tscn")
const AutoAttack = preload("res://scripts/combat/auto_attack.gd")

func _initialize() -> void:
	assert(not AutoAttack.can_attack(true), "attacks must be disabled while moving")
	assert(AutoAttack.can_attack(false), "attacks must be enabled while stationary")

	var near_enemy := EnemyScene.instantiate() as Node2D
	var far_enemy := EnemyScene.instantiate() as Node2D
	near_enemy.position = Vector2(30, 0)
	far_enemy.position = Vector2(80, 0)
	root.add_child(near_enemy)
	root.add_child(far_enemy)

	var selected := AutoAttack.find_nearest_target([far_enemy, near_enemy], Vector2.ZERO, 100.0)
	assert(selected == near_enemy, "nearest living enemy should be selected")
	assert(AutoAttack.find_nearest_target([far_enemy], Vector2.ZERO, 50.0) == null, "out-of-range enemy should not be selected")

	var death_rewards := []
	near_enemy.connect("died", func(xp_reward: int): death_rewards.append(xp_reward))
	near_enemy.call("take_damage", 999.0)
	near_enemy.call("take_damage", 1.0)
	assert(not near_enemy.call("is_alive"), "enemy should be dead after lethal damage")
	assert(death_rewards == [5], "enemy should award its XP reward exactly once")
	print("PASS: enemy health, attack gating, target selection and XP reward")
	quit()
