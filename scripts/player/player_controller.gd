extends CharacterBody2D

@export var move_speed: float = 300.0
@export var joystick_path: NodePath

@onready var _joystick: Control = get_node_or_null(joystick_path) as Control
@onready var _body: CanvasItem = get_node_or_null("Body") as CanvasItem
var _damage_tween: Tween

func _ready() -> void:
	var health_system := get_node_or_null("HealthSystem")
	if health_system != null:
		health_system.connect("damage_received", _on_damage_received)

func _on_damage_received(_amount: float) -> void:
	if _body == null:
		return
	if _damage_tween != null and _damage_tween.is_running():
		_damage_tween.kill()
	_body.modulate = Color(1.0, 0.25, 0.3, 1.0)
	_damage_tween = create_tween()
	_damage_tween.tween_property(_body, "modulate", Color.WHITE, 0.22)

func get_move_vector() -> Vector2:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if _joystick != null and _joystick.has_method("get_output"):
		direction += _joystick.call("get_output") as Vector2
	return direction.limit_length(1.0)

func is_moving() -> bool:
	return get_move_vector().length_squared() > 0.0025

func _physics_process(_delta: float) -> void:
	velocity = get_move_vector() * move_speed
	move_and_slide()
