extends Node2D

@export var speed: float = 520.0
@export var damage: float = 10.0

var target: Node2D

func _ready() -> void:
	z_index = 10

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	if target.has_method("is_alive") and not target.call("is_alive"):
		queue_free()
		return

	var destination := target.global_position
	var distance := global_position.distance_to(destination)
	var travel_distance := speed * delta
	if distance <= maxf(travel_distance, 12.0):
		global_position = destination
		if target.has_method("take_damage"):
			target.call("take_damage", damage)
		queue_free()
		return

	global_position = global_position.move_toward(destination, travel_distance)

func _draw() -> void:
	draw_line(Vector2(-17.0, 0.0), Vector2(0.0, 0.0), Color(0.22, 0.72, 1.0, 0.9), 5.0, true)
	draw_circle(Vector2.ZERO, 7.0, Color(0.42, 0.86, 1.0, 1.0))
	draw_circle(Vector2.ZERO, 3.0, Color(0.92, 0.98, 1.0, 1.0))
