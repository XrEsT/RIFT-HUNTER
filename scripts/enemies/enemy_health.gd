extends Area2D

signal died(xp_reward: int)

@export var max_health: float = 30.0
@export var xp_reward: int = 5
@export var move_speed: float = 72.0
@export var stop_distance: float = 30.0
@export var contact_damage: float = 8.0
@export var contact_attack_interval: float = 0.9

var current_health: float
var _alive: bool = true
var _target: Node2D
var _contact_cooldown_remaining: float = 0.0

static func get_chase_velocity(from_position: Vector2, target_position: Vector2, speed: float) -> Vector2:
	if speed <= 0.0:
		return Vector2.ZERO
	var offset := target_position - from_position
	if offset.length_squared() <= 0.0001:
		return Vector2.ZERO
	return offset.normalized() * speed

func _ready() -> void:
	current_health = max_health
	add_to_group("enemies")

func set_target(target: Node2D) -> void:
	_target = target

func _physics_process(delta: float) -> void:
	if not _alive or not is_instance_valid(_target):
		return
	_contact_cooldown_remaining = maxf(0.0, _contact_cooldown_remaining - delta)
	var offset := _target.global_position - global_position
	if offset.length() <= stop_distance:
		if _contact_cooldown_remaining <= 0.0:
			var health := _target.get_node_or_null("HealthSystem")
			if health != null and health.has_method("take_damage"):
				if health.call("take_damage", contact_damage):
					_contact_cooldown_remaining = maxf(0.1, contact_attack_interval)
		return
	global_position += get_chase_velocity(global_position, _target.global_position, move_speed) * delta

func take_damage(amount: float) -> void:
	if not _alive or amount <= 0.0:
		return
	current_health = maxf(0.0, current_health - amount)
	if current_health <= 0.0:
		_alive = false
		died.emit(xp_reward)
		queue_free()

func is_alive() -> bool:
	return _alive
