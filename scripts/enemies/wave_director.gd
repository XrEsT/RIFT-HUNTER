extends Node2D

signal wave_started(wave_number: int, enemy_count: int)
signal wave_cleared(wave_number: int)

@export var enemy_scene: PackedScene
@export var player_path: NodePath
@export var enemies_per_wave: int = 3
@export var spawn_radius: float = 210.0
@export var next_wave_delay: float = 2.0

var wave_number: int = 0
var enemies_remaining: int = 0
var _player: Node2D

static func get_enemy_count_for_wave(base_count: int, requested_wave: int) -> int:
	return maxi(1, maxi(1, base_count) + maxi(1, requested_wave) - 1)

func _ready() -> void:
	_player = get_node_or_null(player_path) as Node2D
	if enemy_scene == null:
		push_error("WaveDirector: enemy_scene is not assigned")
		return
	if _player == null:
		push_error("WaveDirector: player_path does not resolve to a Node2D")
		return
	_start_next_wave()

func _start_next_wave() -> void:
	if not is_inside_tree():
		return
	wave_number += 1
	enemies_remaining = get_enemy_count_for_wave(enemies_per_wave, wave_number)
	wave_started.emit(wave_number, enemies_remaining)

	for index in range(enemies_remaining):
		var enemy := enemy_scene.instantiate() as Node2D
		if enemy == null:
			push_error("WaveDirector: enemy scene root must inherit Node2D")
			enemies_remaining = index
			if enemies_remaining == 0:
				return
			break
		var angle := TAU * float(index) / float(enemies_remaining)
		enemy.position = _player.position + Vector2(cos(angle), sin(angle)) * spawn_radius
		add_child(enemy)
		if enemy.has_method("set_target"):
			enemy.call("set_target", _player)
		enemy.connect("died", _on_enemy_died)

func _on_enemy_died(xp_reward: int) -> void:
	if _player != null:
		var progression := _player.get_node_or_null("ExperienceSystem")
		if progression != null and progression.has_method("add_experience"):
			progression.call("add_experience", xp_reward)
	enemies_remaining = maxi(0, enemies_remaining - 1)
	if enemies_remaining == 0:
		wave_cleared.emit(wave_number)
		_start_next_wave_after_delay()

func _start_next_wave_after_delay() -> void:
	await get_tree().create_timer(maxf(0.0, next_wave_delay)).timeout
	if is_inside_tree():
		_start_next_wave()
