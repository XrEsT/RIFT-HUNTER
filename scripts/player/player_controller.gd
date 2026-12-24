extends CharacterBody2D

@export var move_speed: float = 300.0
@export var joystick_path: NodePath

@onready var _joystick: Control = get_node_or_null(joystick_path) as Control
@onready var _body: Sprite2D = get_node_or_null("Body") as Sprite2D
@onready var _attack_arc: Line2D = get_node_or_null("Body/AttackArc") as Line2D

var _damage_tween: Tween
var _attack_tween: Tween
var _animation_time: float = 0.0
var _facing_direction: Vector2 = Vector2.DOWN
var _attacking: bool = false

func _ready() -> void:
	var health_system := get_node_or_null("HealthSystem")
	if health_system != null:
		health_system.connect("damage_received", _on_damage_received)
	if _attack_arc != null:
		_attack_arc.visible = false
		_attack_arc.modulate.a = 0.0

func _process(delta: float) -> void:
	_animation_time += delta
	if _body == null:
		return

	if velocity.length_squared() > 25.0 and not _attacking:
		_facing_direction = velocity.normalized()

	# The source artwork faces toward the bottom of the screen.
	# Rotate in screen-space so joystick directions match the camera.
	var facing_angle := _facing_direction.angle() - PI * 0.5
	if not _attacking:
		_body.rotation = facing_angle

	var moving := velocity.length_squared() > 25.0
	if moving and not _attacking:
		var step := sin(_animation_time * 13.0)
		_body.position = Vector2(0.0, -4.0 + absf(step) * 2.2)
		_body.scale = Vector2(0.52, 0.52) * (1.0 + absf(step) * 0.018)
	elif not _attacking:
		_body.position = Vector2(0.0, -4.0 + sin(_animation_time * 2.0) * 0.7)
		_body.scale = Vector2(0.52, 0.52)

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

func play_attack_towards(target_position: Vector2) -> void:
	if _body == null:
		return
	var direction := target_position - global_position
	if direction.length_squared() > 0.001:
		_facing_direction = direction.normalized()
	var target_rotation := _facing_direction.angle() - PI * 0.5
	if _attack_tween != null and _attack_tween.is_running():
		_attack_tween.kill()
	_attacking = true
	_body.rotation = target_rotation
	_body.position = Vector2(0.0, -4.0)
	_body.scale = Vector2(0.52, 0.52)
	if _attack_arc != null:
		_attack_arc.visible = true
		_attack_arc.modulate = Color(0.82, 0.35, 1.0, 0.95)
		_attack_arc.rotation = 0.0
	_attack_tween = create_tween()
	_attack_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_attack_tween.tween_property(_body, "rotation", target_rotation - 0.72, 0.09)
	_attack_tween.tween_property(_body, "rotation", target_rotation + 0.58, 0.11)
	_attack_tween.tween_property(_body, "rotation", target_rotation, 0.10)
	if _attack_arc != null:
		_attack_tween.parallel().tween_property(_attack_arc, "modulate:a", 0.0, 0.28)
	_attack_tween.finished.connect(_finish_attack_animation)

func _finish_attack_animation() -> void:
	_attacking = false
	if _attack_arc != null:
		_attack_arc.visible = false
		_attack_arc.modulate.a = 0.0
	if _body != null:
		_body.scale = Vector2(0.52, 0.52)

func _physics_process(_delta: float) -> void:
	velocity = get_move_vector() * move_speed
	move_and_slide()
