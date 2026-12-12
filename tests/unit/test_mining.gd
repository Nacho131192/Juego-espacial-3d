extends "res://tests/test_case.gd"

const AsteroidScript := preload("res://scripts/asteroid.gd")


func test_roll_drops_counts():
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var d: Dictionary = AsteroidScript.roll_drops(4.2, false, rng)
	assert_eq(d["hierro"], 5)
	assert_eq(d["cristal"], 0)
	var c: Dictionary = AsteroidScript.roll_drops(4.2, true, rng)
	assert_eq(c["hierro"] + c["cristal"], 5)


func test_crystal_ratio():
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var crystal := 0
	var total := 0
	for i in 1000:
		var d: Dictionary = AsteroidScript.roll_drops(10.0, true, rng)
		crystal += d["cristal"]
		total += d["cristal"] + d["hierro"]
	var ratio := float(crystal) / total
	assert_true(ratio > 0.25 and ratio < 0.35, str(ratio))
