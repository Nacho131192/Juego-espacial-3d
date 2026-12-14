extends "res://tests/test_case.gd"

const AsteroidScript := preload("res://scripts/asteroid.gd")


func test_roll_drops_counts():
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var d: Dictionary = AsteroidScript.roll_drops(4.2, "hierro", "cristal", false, rng)
	assert_eq(d["hierro"], 5)
	assert_eq(d.get("cristal", 0), 0)
	var c: Dictionary = AsteroidScript.roll_drops(4.2, "hierro", "cristal", true, rng)
	assert_eq(c["hierro"] + c["cristal"], 5)


func test_crystal_ratio():
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var crystal := 0
	var total := 0
	for i in 1000:
		var d: Dictionary = AsteroidScript.roll_drops(10.0, "hierro", "cristal", true, rng)
		crystal += d.get("cristal", 0)
		total += d.get("cristal", 0) + d.get("hierro", 0)
	var ratio := float(crystal) / total
	assert_true(ratio > 0.25 and ratio < 0.35, str(ratio))


func test_roll_drops_uses_belt_minerals():
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var d: Dictionary = AsteroidScript.roll_drops(10.0, "cobre", "titanio", true, rng)
	assert_eq(d.get("cobre", 0) + d.get("titanio", 0), 10)
	assert_false(d.has("hierro"))
	assert_true(d.get("titanio", 0) > 0)
	var only: Dictionary = AsteroidScript.roll_drops(10.0, "hielo", "cristal", false, rng)
	assert_eq(only, {"hielo": 10})
