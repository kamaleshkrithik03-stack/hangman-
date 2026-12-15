extends Node2D

@export var stickfigure_area: Area2D
@export var raticus_are: Area2D#are bein short for area
@export var Word_label: Label
@export var ground: StaticBody2D
@export var no_of_trials_left: Label
@export var result: Label
@export var guess: LineEdit
@export var reset: Button
@export var raticus_speed:= 250.0
@export var fall_speed:= 400.0
@export var word_of_level1:= "ZILCH" #literraly means nothing btw
@export var raticus_min_x: float = 80.0
@export var raticus_max_x: float = 1052.0
@export_file("*.tscn") var menu_scene: String = ""
@export var return_to_menu_button: Button
@export var menu_return_after_delay: float = 0.5
var _guessed_letters: Dictionary = {}
var _no_of_tries_left: int = 6
var _stickfigure_start_position: Vector2
var _raticus_start_position: Vector2
var _is_falling: bool = false
var _round_over: bool = false
var _raticus_direction: float = 1.0
var _level1_passed: bool = false
var _returning_to_menu: bool = false
func _ready() -> void:
	if stickfigure_area:
		_stickfigure_start_position = stickfigure_area.position
		stickfigure_area.area_entered.connect(_on_stickfigure_area_entered)
		stickfigure_area.body_entered.connect(_on_stickfigure_body_entered)
	if raticus_are:
		_raticus_start_position = raticus_are.position
	if guess:
		guess.text_submitted.connect(_on_guess_submitted)
	if reset:
		reset.pressed.connect(_on_reset_pressed)
	if return_to_menu_button:
		return_to_menu_button.pressed.connect(_on_return_to_menu_pressed)
	_start_round()
func _on_return_to_menu_pressed() -> void:
	if _returning_to_menu or menu_scene.is_empty():
		return
	_returning_to_menu = true
	_round_over = true
	get_tree().change_scene_to_file(menu_scene)
	print("EXPORT TEST: LEVEL 1 - ZILCH")
func _process(delta: float) -> void:
	if _round_over:
		return
	if raticus_are:
		raticus_are.position.x += _raticus_direction * raticus_speed * delta
		if raticus_are.position.x >= raticus_max_x:
			raticus_are.position.x = raticus_max_x
			_raticus_direction = -1.0
		elif raticus_are.position.x <= raticus_min_x:
			raticus_are.position.x = raticus_min_x
			_raticus_direction = 1.0
	if _is_falling and stickfigure_area:
		stickfigure_area.position.y += fall_speed * delta
func _start_round() -> void:
	_guessed_letters.clear()
	_no_of_tries_left = 6
	_is_falling = false
	_round_over = false
	_raticus_direction = 1.0
	_returning_to_menu = false
	
	if stickfigure_area:
		stickfigure_area.position = _stickfigure_start_position
	if raticus_are:
		raticus_are.position = _raticus_start_position
	if result:
		result.text = ""
	if guess:
		guess.editable = true
		guess.text = ""
		guess.grab_focus()
	_update_word_display()
	_update_tries_display()
func _update_tries_display() -> void:
	if no_of_trials_left:
		no_of_trials_left.text = "tries left: %d" %_no_of_tries_left
func _update_word_display() -> void:
	if not Word_label:
		return
	var target := word_of_level1.to_upper()
	var slots: PackedStringArray = []
	for i in range(target.length()):
		var ch := target.substr(i, 1)
		if _guessed_letters.has(ch):
			slots.append(ch)
		else:
			slots.append("__")
	Word_label.text = " ".join(slots)
func _on_guess_submitted(new_text: String) -> void:
	var letter := new_text.strip_edges().to_upper()
	if guess:
		guess.text = ""
		guess.grab_focus()
	if _round_over or _is_falling:
		return
	if letter.length() != 1:
		if result:
			result.text = "type a letter and press enter"
		return
	var code := letter.unicode_at(0)
	if code < 65  or code > 90:
		if result:
			result.text = "bruh no number"
		return
	if _guessed_letters.has(letter):
		if result:
			result.text = "u already guessed it brotha '%s'" % letter
		return
	_guessed_letters[letter] = true
	var target := word_of_level1.to_upper()
	if target.contains(letter):
		_update_word_display()
		if _is_word_complete(target):
			_finish_round(true, "ill get u nxt round poncho- or blargh will hehehe Word: %s" % target)
		elif result:
			result.text = "correct! '%s' is in the word." % letter
	else:
		var previous_triesd := _no_of_tries_left
		_no_of_tries_left = maxi(_no_of_tries_left - 1, 0)
		_update_tries_display() 
		if _no_of_tries_left == 0:
			_is_falling = true
			if guess:
				guess.editable = false
			if result:
				result.text = "0 tries left! I got ya now poncho(or the ground)!!"
		elif result:
			result.text = "nope wrong boy! %d -> %d tries lefr" % [previous_triesd, _no_of_tries_left]
func _finish_round(won: bool, message: String) -> void:
	if _round_over:
		return
	_round_over = true
	if won:
		_level1_passed = true
		State.level1_passed = true
	if guess: 
		guess.editable = false
	if result:
		result.text = message
	_returning_to_menu_after_delay()
func _returning_to_menu_after_delay() -> void:
	if _returning_to_menu or menu_scene.is_empty():
		return
	_returning_to_menu = true
	await get_tree().create_timer(menu_return_after_delay).timeout
	if is_inside_tree() and _round_over:
		get_tree().change_scene_to_file(menu_scene)
func _on_stickfigure_area_entered(area: Area2D) -> void:
	if _is_falling and not _round_over and area == raticus_are:
		_is_falling = false
		_finish_round(false, "ha ratticus got u fr this time rather than ground")
func _on_stickfigure_body_entered(body: Node) -> void:
	if _is_falling and not _round_over and body == ground:
		_is_falling = false
		_finish_round(false, "next time poncho-there will be a nxt time and i will get u before the gnd does")
func _on_reset_pressed() -> void:
	_start_round()
func _is_word_complete(target: String) -> bool:
	for i in range(target.length()):
		if not _guessed_letters.has(target.substr(i, 1)):
			return false
	return true
