extends RefCounted

const UPGRADE_DEFINITIONS: Array[Dictionary] = [
	{
		"id": "damage",
		"name": "Усиленный удар",
		"description": "+25% к урону автоматической атаки",
	},
	{
		"id": "attack_speed",
		"name": "Быстрый выстрел",
		"description": "+15% к скорости атаки",
	},
	{
		"id": "move_speed",
		"name": "Лёгкая поступь",
		"description": "+12% к скорости передвижения",
	},
]

var _rng := RandomNumberGenerator.new()

func get_random_choices(count: int = 3, seed_value: int = -1) -> Array[Dictionary]:
	var pool: Array[Dictionary] = UPGRADE_DEFINITIONS.duplicate(true)
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	var result: Array[Dictionary] = []
	var choice_count: int = mini(maxi(count, 0), pool.size())
	for _index in range(choice_count):
		var selected_index := _rng.randi_range(0, pool.size() - 1)
		result.append(pool[selected_index])
		pool.remove_at(selected_index)
	return result

func apply_upgrade(upgrade_id: String, player: Node, attack: Node) -> bool:
	match upgrade_id:
		"damage":
			if attack == null:
				return false
			attack.set("attack_damage", float(attack.get("attack_damage")) * 1.25)
		"attack_speed":
			if attack == null:
				return false
			attack.set("attack_interval", maxf(0.1, float(attack.get("attack_interval")) * 0.85))
		"move_speed":
			if player == null:
				return false
			player.set("move_speed", float(player.get("move_speed")) * 1.12)
		_:
			return false
	return true
