extends CanvasLayer

const UpgradeSystem = preload("res://scripts/progression/upgrade_system.gd")

@export var player_path: NodePath
@export var wave_director_path: NodePath
@export var attack_path: NodePath

@onready var _wave_label: Label = $WaveLabel
@onready var _level_label: Label = $LevelLabel
@onready var _experience_label: Label = $ExperienceLabel
@onready var _health_label: Label = $HealthLabel
@onready var _health_bar: ProgressBar = $HealthBar

var _progression: Node
var _wave_director: Node
var _player: Node
var _attack: Node
var _upgrade_system := UpgradeSystem.new()
var _pending_level_choices: int = 0
var _upgrade_overlay: Control
var _upgrade_buttons: Array[Button] = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = get_node_or_null(player_path)
	if _player != null:
		_progression = _player.get_node_or_null("ExperienceSystem")
		var health_system := _player.get_node_or_null("HealthSystem")
		if health_system != null:
			health_system.connect("health_changed", _on_health_changed)
			health_system.connect("died", _on_player_died)
			_on_health_changed(float(health_system.get("current_health")), float(health_system.get("max_health")) )
	if _progression != null:
		_progression.connect("level_up", _on_level_up)
		_progression.connect("experience_changed", _on_experience_changed)
		_update_progression_labels()
	_wave_director = get_node_or_null(wave_director_path)
	_attack = get_node_or_null(attack_path)
	if _wave_director != null:
		_wave_director.connect("wave_started", _on_wave_started)
		_update_wave_label(int(_wave_director.get("wave_number")))
	_create_upgrade_overlay()

func _on_level_up(new_level: int) -> void:
	_level_label.text = "LEVEL  %d" % new_level
	_pending_level_choices += 1
	if not _upgrade_overlay.visible:
		_show_upgrade_choices()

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

func _create_upgrade_overlay() -> void:
	_upgrade_overlay = Control.new()
	_upgrade_overlay.name = "UpgradeOverlay"
	_upgrade_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_upgrade_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_upgrade_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_upgrade_overlay.visible = false
	add_child(_upgrade_overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.01, 0.03, 0.88)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_upgrade_overlay.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_upgrade_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "ВЫБЕРИ УЛУЧШЕНИЕ"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 30)
	layout.add_child(heading)

	_upgrade_buttons.clear()
	for index in range(3):
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 112)
		button.add_theme_font_size_override("font_size", 22)
		button.pressed.connect(_on_upgrade_selected.bind(index))
		layout.add_child(button)
		_upgrade_buttons.append(button)

func _show_upgrade_choices() -> void:
	if _pending_level_choices <= 0:
		return
	get_tree().paused = true
	var choices := _upgrade_system.get_random_choices(3)
	for index in range(_upgrade_buttons.size()):
		var choice: Dictionary = choices[index]
		_upgrade_buttons[index].text = "%s\n%s" % [choice.name, choice.description]
		_upgrade_buttons[index].set_meta("upgrade_id", choice.id)
	_upgrade_overlay.visible = true

func _on_upgrade_selected(button_index: int) -> void:
	if button_index < 0 or button_index >= _upgrade_buttons.size():
		return
	var upgrade_id := str(_upgrade_buttons[button_index].get_meta("upgrade_id", ""))
	if not _upgrade_system.apply_upgrade(upgrade_id, _player, _attack):
		return
	_pending_level_choices = maxi(0, _pending_level_choices - 1)
	if _pending_level_choices > 0:
		_show_upgrade_choices()
	else:
		_upgrade_overlay.visible = false
		get_tree().paused = false

func _on_health_changed(current_health: float, maximum_health: float) -> void:
	_health_label.text = "HP  %d / %d" % [roundi(current_health), roundi(maximum_health)]
	_health_bar.max_value = maxf(1.0, maximum_health)
	_health_bar.value = current_health

func _on_player_died() -> void:
	get_tree().paused = true
	var overlay := Control.new()
	overlay.name = "GameOverOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.015, 0.01, 0.03, 0.9)
	overlay.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(480, 240)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 24)
	panel.add_child(layout)

	var heading := Label.new()
	heading.text = "ОХОТНИК ПАЛ"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 34)
	layout.add_child(heading)

	var restart := Button.new()
	restart.text = "ПОПРОБОВАТЬ СНОВА"
	restart.custom_minimum_size = Vector2(0, 76)
	restart.add_theme_font_size_override("font_size", 24)
	restart.pressed.connect(_restart_run)
	layout.add_child(restart)

func _restart_run() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
