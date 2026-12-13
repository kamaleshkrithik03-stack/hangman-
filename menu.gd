extends Node2D

@export_file("*.tscn") var level1_scene: String = ""
@export_file("*.tscn") var level2_scene: String = ""
@export_file("*.tscn") var level3_scene: String = ""

@onready var level1_button: BaseButton = $levels/level1
@onready var level2_button: BaseButton = $levels/level2
@onready var level3_button: BaseButton = $levels/level3
@onready var description_label: Label = $description
var _description: String = ""

func _ready() -> void:
	if description_label:
		_description = description_label.text
	
	if level1_button:
		level1_button.pressed.connect(_level1_pressed)
	if level2_button:
		level2_button.pressed.connect(_level2_pressed)
	if level3_button:
		level3_button.pressed.connect(_level3_pressed)
	_refresh_level_locks()
func _refresh_level_locks() -> void:
	var unlocked_level2: bool = State.level1_passed
	var unlocked_level3: bool = State.level2_passed
	if level3_button:
		level2_button.disabled = not unlocked_level2
		level2_button.modulate = Color.WHITE if unlocked_level2 else Color.LIGHT_GRAY
	if level3_button:
		level3_button.disabled = not unlocked_level3
		level3_button.modulate = Color.WHITE if unlocked_level3 else Color.LIGHT_GRAY
func _level1_pressed() -> void:
	if not level1_scene.is_empty():
		get_tree().change_scene_to_file(level1_scene)
func _level2_pressed() -> void:
	if not State.level2_passed:
		if description_label:
			description_label.text = "escape me first poncho then go to blargh"
		return
	if not level2_scene.is_empty():
		get_tree().change_scene_to_file(level2_scene)
func _level3_pressed() -> void:
	if not State.level2_passed:
		if description_label:
			description_label.text = "arghhh beat me first"
		return
	if not level3_scene.is_empty():
		get_tree().change_scene_to_file(level3_scene)
	
