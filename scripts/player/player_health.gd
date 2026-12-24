extends Node

signal health_changed(current_health: float, maximum_health: float)
signal damage_received(amount: float)
signal died

@export var max_health: float = 100.0
@export var invulnerability_duration: float = 0.75

var current_health: float = 100.0
var _invulnerability_remaining: float = 0.0
var _dead: bool = false

func _ready() -> void:
	initialize_health()

func initialize_health() -> void:
	current_health = maxf(1.0, max_health)
	_invulnerability_remaining = 0.0
	_dead = false
	health_changed.emit(current_health, max_health)

func _process(delta: float) -> void:
	advance_invulnerability(delta)

func advance_invulnerability(delta: float) -> void:
	_invulnerability_remaining = maxf(0.0, _invulnerability_remaining - maxf(0.0, delta))

func take_damage(amount: float) -> bool:
	if _dead or amount <= 0.0 or _invulnerability_remaining > 0.0:
		return false
	current_health = maxf(0.0, current_health - amount)
	damage_received.emit(amount)
	_invulnerability_remaining = maxf(0.0, invulnerability_duration)
	health_changed.emit(current_health, max_health)
	if current_health <= 0.0:
		_dead = true
		died.emit()
	return true

func is_dead() -> bool:
	return _dead

func get_health_ratio() -> float:
	if max_health <= 0.0:
		return 0.0
	return clampf(current_health / max_health, 0.0, 1.0)
