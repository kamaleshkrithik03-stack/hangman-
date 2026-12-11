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
@export var word_of_level1:= "ZILCH"

var _guessed_letters: Dictionary = {}
var _no_of_tries_left: int = 6
var _stickfigure_start_position: Vector2
var _raticus_start_position: Vector2
var _is_falling: bool = false
var _round_over: bool = false

func _ready() -> void:
	if stickfigure_area:
		_stickfigure_start_position = stickfigure_area.position
		stickfigure_area.area_entered.connect(_on_stickfigure_area_entered)
		stickfigure_area.body_entered.connect(_on_stickfigure_body_entered)
	if raticus_are:
		_raticus_start_position = raticus_are.position
	if guess:
		guess.text_submitted.connect()
func _on_stickfigure_area_entered(area: Area2D) -> void:
	pass
func _on_stickfigure_body_entered(body: Node) -> void:
	pass
