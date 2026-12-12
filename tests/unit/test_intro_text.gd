extends "res://tests/test_case.gd"

const BaseScript := preload("res://scripts/base/base.gd")


func test_letter_points_to_seeds_in_storage():
	var t: String = BaseScript.INTRO_TEXT
	assert_true("semillas" in t and "almacén" in t)
