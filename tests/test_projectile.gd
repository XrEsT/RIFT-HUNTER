extends SceneTree

const ProjectileScene = preload("res://scenes/combat/projectile.tscn")
const EnemyScene = preload("res://scenes/enemies/basic_enemy.tscn")

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var enemy := EnemyScene.instantiate()
	enemy.global_position = Vector2(100, 0)
	root.add_child(enemy)

	var projectile := ProjectileScene.instantiate()
	projectile.global_position = Vector2.ZERO
	projectile.set("target", enemy)
	projectile.set("damage", 10.0)
	projectile.set("speed", 1000.0)
	root.add_child(projectile)

	await create_timer(0.2).timeout
	assert(enemy.current_health < enemy.max_health, "visible projectile should travel to and damage its target")
	assert(not is_instance_valid(projectile) or projectile.is_queued_for_deletion(), "projectile should disappear after impact")
	print("PASS: projectile travels to target and applies damage")
	quit()
