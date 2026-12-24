extends Area2D

signal died

@export var max_health: float = 30.0

var current_health: float
var _alive: bool = true

func _ready() -> void:
	current_health = max_health
	add_to_group("enemies")

func take_damage(amount: float) -> void:
	if not _alive or amount <= 0.0:
		return
	current_health = maxf(0.0, current_health - amount)
	if current_health <= 0.0:
		_alive = false
		died.emit()
		queue_free()

func is_alive() -> bool:
	return _alive
