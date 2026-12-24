extends CharacterBody2D

@export var move_speed: float = 300.0
@export var joystick_path: NodePath

@onready var _joystick: Control = get_node_or_null(joystick_path) as Control

func get_move_vector() -> Vector2:
	var direction := Vector2.ZERO
	if _joystick != null and _joystick.has_method("get_output"):
		direction = _joystick.get_output()
	else:
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return direction.limit_length(1.0)

func is_moving() -> bool:
	return get_move_vector().length_squared() > 0.0025

func _physics_process(_delta: float) -> void:
	velocity = get_move_vector() * move_speed
	move_and_slide()
