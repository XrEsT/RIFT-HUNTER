extends SceneTree

const VirtualJoystick = preload("res://scripts/ui/virtual_joystick.gd")

func _initialize() -> void:
	assert(VirtualJoystick.clamp_output(Vector2.ZERO) == Vector2.ZERO)
	assert(is_equal_approx(VirtualJoystick.clamp_output(Vector2(0.5, 0.0)).length(), 0.5))
	assert(is_equal_approx(VirtualJoystick.clamp_output(Vector2(2.0, 0.0)).length(), 1.0))
	assert(is_equal_approx(VirtualJoystick.clamp_output(Vector2(1.0, 1.0)).length(), 1.0))
	print("PASS: virtual joystick output contract")
	quit()
