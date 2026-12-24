extends Control

@export_range(24.0, 240.0, 1.0) var radius: float = 72.0

var _active_touch: int = -1
var _mouse_active: bool = false
var _output: Vector2 = Vector2.ZERO

func get_output() -> Vector2:
	return _output

static func clamp_output(value: Vector2) -> Vector2:
	return value.limit_length(1.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _active_touch == -1 and Rect2(Vector2.ZERO, size).has_point(event.position):
			_active_touch = event.index
			_update_from_position(event.position)
		elif not event.pressed and event.index == _active_touch:
			_active_touch = -1
			_set_output(Vector2.ZERO)
	elif event is InputEventScreenDrag and event.index == _active_touch:
		_update_from_position(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed and Rect2(Vector2.ZERO, size).has_point(event.position):
			_mouse_active = true
			_update_from_position(event.position)
		elif not event.pressed and _mouse_active:
			_mouse_active = false
			_set_output(Vector2.ZERO)
	elif event is InputEventMouseMotion and _mouse_active:
		_update_from_position(event.position)

func _update_from_position(pointer_position: Vector2) -> void:
	var center := size * 0.5
	var delta := pointer_position - center
	_set_output(clamp_output(delta / maxf(radius, 1.0)))

func _set_output(value: Vector2) -> void:
	_output = clamp_output(value)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, radius, Color(0.10, 0.08, 0.15, 0.55))
	draw_arc(center, radius, 0.0, TAU, 48, Color(0.48, 0.39, 0.68, 0.9), 3.0)
	draw_circle(center + _output * radius, radius * 0.38, Color(0.48, 0.37, 0.72, 0.85))
