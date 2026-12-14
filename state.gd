extends Node2D

var level1_passed: bool = false
var level2_passed: bool = false
var level3_passed: bool = false
var bonus_level_passed: bool = false

func reset_progress():
	level1_passed = false
	level2_passed = false
	level3_passed = false
	bonus_level_passed = false
