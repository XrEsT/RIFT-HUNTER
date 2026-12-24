extends SceneTree

const UpgradeSystem = preload("res://scripts/progression/upgrade_system.gd")

func _initialize() -> void:
	var upgrades := UpgradeSystem.new()
	var choices: Array[Dictionary] = upgrades.get_random_choices(3, 12345)
	assert(choices.size() == 3, "level-up should offer exactly three upgrades")
	var unique_ids: Dictionary = {}
	for choice in choices:
		assert(not unique_ids.has(choice.id), "upgrade choices must not contain duplicates")
		unique_ids[choice.id] = true

	var player := CharacterBody2D.new()
	player.set_script(load("res://scripts/player/player_controller.gd"))
	var attack := Node.new()
	attack.set_script(load("res://scripts/combat/auto_attack.gd"))
	root.add_child(player)
	root.add_child(attack)
	var before_speed: float = player.move_speed
	var before_damage: float = attack.attack_damage
	assert(upgrades.apply_upgrade("move_speed", player, attack), "known upgrade should apply")
	assert(player.move_speed > before_speed, "move speed upgrade should increase player speed")
	assert(upgrades.apply_upgrade("damage", player, attack), "damage upgrade should apply")
	assert(attack.attack_damage > before_damage, "damage upgrade should increase attack damage")
	assert(not upgrades.apply_upgrade("unknown_upgrade", player, attack), "unknown upgrade should be rejected")
	print("PASS: upgrade choice and application contract")
	quit()
