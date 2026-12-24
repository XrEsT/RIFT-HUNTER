extends Node2D

## Procedural first-pass hunter artwork. Kept separate from movement/combat logic.
@export var cloak_color := Color(0.105, 0.095, 0.145, 1.0)
@export var armor_color := Color(0.29, 0.30, 0.37, 1.0)
@export var rune_color := Color(0.72, 0.28, 1.0, 1.0)

var _time := 0.0
var _moving := false

func _process(delta: float) -> void:
	_time += delta
	var actor := get_parent() as CharacterBody2D
	_moving = actor != null and actor.velocity.length_squared() > 900.0
	queue_redraw()

func _draw() -> void:
	var bob := sin(_time * (12.0 if _moving else 2.2)) * (2.0 if _moving else 0.8)
	var stride := sin(_time * 12.0) * (5.0 if _moving else 0.0)
	# Ground shadow and cloak silhouette.
	draw_set_transform(Vector2(0, bob), 0.0, Vector2.ONE)
	draw_set_transform(Vector2(0, 20 + bob), 0.0, Vector2(23, 10))
	draw_circle(Vector2.ZERO, 1.0, Color(0.015, 0.01, 0.025, 0.48))
	draw_set_transform(Vector2(0, bob), 0.0, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -12), Vector2(-12, -25), Vector2(0, -31),
		Vector2(13, -24), Vector2(18, -8), Vector2(21, 17),
		Vector2(9, 28), Vector2(-12, 25), Vector2(-22, 12)
	]), cloak_color)
	# Ragged lower cloak.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-19, 8), Vector2(-13, 18), Vector2(-17, 26),
		Vector2(-5, 23), Vector2(0, 30), Vector2(7, 23),
		Vector2(17, 25), Vector2(13, 14), Vector2(19, 8),
		Vector2(7, 15), Vector2(-5, 13)
	]), Color(0.075, 0.065, 0.105, 1))
	# Boots and split legs.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, 13 + stride), Vector2(-3, 14 + stride),
		Vector2(-5, 29 + stride), Vector2(-15, 30 + stride),
		Vector2(-18, 24 + stride)
	]), Color(0.20, 0.19, 0.24, 1))
	draw_colored_polygon(PackedVector2Array([
		Vector2(4, 14 - stride), Vector2(13, 12 - stride),
		Vector2(17, 25 - stride), Vector2(8, 30 - stride),
		Vector2(2, 24 - stride)
	]), Color(0.23, 0.22, 0.28, 1))
	# Chest armor and shoulder plate.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12, -17), Vector2(-4, -23), Vector2(9, -19),
		Vector2(14, -8), Vector2(10, 10), Vector2(-8, 12),
		Vector2(-15, -3)
	]), armor_color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(4, -22), Vector2(15, -27), Vector2(23, -18),
		Vector2(19, -7), Vector2(10, -9)
	]), Color(0.43, 0.43, 0.51, 1))
	draw_polyline(PackedVector2Array([
		Vector2(5, -20), Vector2(14, -23), Vector2(20, -17)
	]), Color(0.72, 0.72, 0.82, 0.9), 1.5, true)
	# Hood, face void and glowing eye slit.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-14, -24), Vector2(-10, -38), Vector2(0, -44),
		Vector2(11, -37), Vector2(15, -23), Vector2(7, -13),
		Vector2(-7, -13)
	]), Color(0.16, 0.14, 0.21, 1))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9, -25), Vector2(-6, -34), Vector2(1, -37),
		Vector2(8, -31), Vector2(9, -23), Vector2(0, -18)
	]), Color(0.018, 0.012, 0.03, 1))
	draw_line(Vector2(-5, -27), Vector2(5, -27), rune_color, 2.0, true)
	# Rift rune on the back/chest.
	draw_polyline(PackedVector2Array([
		Vector2(0, -12), Vector2(-4, -4), Vector2(0, 2),
		Vector2(0, 10), Vector2(5, 3), Vector2(2, -3)
	]), rune_color, 2.5, true)
	# Left bracer.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16, -10), Vector2(-22, -4), Vector2(-18, 7),
		Vector2(-12, 5), Vector2(-10, -5)
	]), Color(0.34, 0.34, 0.42, 1))
	# Violet dagger, held to the right.
	draw_line(Vector2(15, -3), Vector2(23, 9), Color(0.16, 0.13, 0.21, 1), 5.0, true)
	draw_line(Vector2(20, 5), Vector2(31, 19), rune_color, 3.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(29, 16), Vector2(36, 27), Vector2(31, 20)
	]), Color(0.86, 0.62, 1.0, 1))
	draw_circle(Vector2(31, 19), 3.0, Color(0.72, 0.28, 1.0, 0.24))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
