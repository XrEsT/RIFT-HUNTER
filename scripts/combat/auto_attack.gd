extends Node

const ProjectileScene = preload("res://scenes/combat/projectile.tscn")

@export var player_path: NodePath
@export var attack_range: float = 260.0
@export var attack_damage: float = 10.0
@export var attack_interval: float = 0.65
@export var projectile_speed: float = 520.0

var _cooldown: float = 0.0
var _player: Node2D

func _ready() -> void:
	_player = get_node_or_null(player_path) as Node2D

func _process(delta: float) -> void:
	if _player == null or not _player.has_method("is_moving"):
		return
	if not can_attack(_player.call("is_moving")):
		return
	_cooldown = maxf(0.0, _cooldown - delta)
	if _cooldown <= 0.0 and try_attack():
		_cooldown = maxf(attack_interval, 0.05)

static func can_attack(is_player_moving: bool) -> bool:
	return not is_player_moving

static func find_nearest_target(candidates: Array, origin: Vector2, max_range: float) -> Node2D:
	if max_range <= 0.0:
		return null
	var nearest: Node2D = null
	var nearest_distance_squared := max_range * max_range
	for candidate in candidates:
		if not (candidate is Node2D):
			continue
		if not candidate.has_method("is_alive") or not candidate.call("is_alive"):
			continue
		var distance_squared: float = origin.distance_squared_to(candidate.global_position)
		if distance_squared <= nearest_distance_squared:
			if nearest == null or distance_squared < nearest_distance_squared:
				nearest = candidate
				nearest_distance_squared = distance_squared
	return nearest

func try_attack() -> bool:
	if _player == null or not _player.has_method("is_moving") or not can_attack(_player.call("is_moving")):
		return false
	var candidates: Array = get_tree().get_nodes_in_group("enemies")
	var target := find_nearest_target(candidates, _player.global_position, attack_range)
	if target == null:
		return false

	if _player.has_method("play_attack_towards"):
		_player.call("play_attack_towards", target.global_position)

	var projectile := ProjectileScene.instantiate()
	projectile.global_position = _player.global_position
	projectile.set("target", target)
	projectile.set("damage", attack_damage)
	projectile.set("speed", projectile_speed)
	get_tree().current_scene.add_child(projectile)
	return true
