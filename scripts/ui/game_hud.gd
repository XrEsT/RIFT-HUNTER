extends CanvasLayer

@export var player_path: NodePath
@export var wave_director_path: NodePath

@onready var _wave_label: Label = $WaveLabel
@onready var _level_label: Label = $LevelLabel
@onready var _experience_label: Label = $ExperienceLabel

var _progression: Node
var _wave_director: Node

func _ready() -> void:
	var player := get_node_or_null(player_path)
	if player != null:
		_progression = player.get_node_or_null("ExperienceSystem")
	if _progression != null:
		_progression.connect("level_up", _on_level_up)
		_progression.connect("experience_changed", _on_experience_changed)
		_update_progression_labels()
	_wave_director = get_node_or_null(wave_director_path)
	if _wave_director != null:
		_wave_director.connect("wave_started", _on_wave_started)
		_update_wave_label(int(_wave_director.get("wave_number")) )

func _on_level_up(new_level: int) -> void:
	_level_label.text = "LEVEL  %d" % new_level

func _on_experience_changed(current: int, required: int) -> void:
	_experience_label.text = "XP  %d / %d" % [current, required]

func _on_wave_started(wave_number: int, _enemy_count: int) -> void:
	_update_wave_label(wave_number)

func _update_wave_label(wave_number: int) -> void:
	_wave_label.text = "WAVE  %d" % wave_number

func _update_progression_labels() -> void:
	_level_label.text = "LEVEL  %d" % _progression.get("level")
	_experience_label.text = "XP  %d / %d" % [
		_progression.get("experience"),
		_progression.get("experience_to_next_level")
	]
