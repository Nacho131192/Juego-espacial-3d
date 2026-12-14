extends "res://tests/test_case.gd"


func test_add_partial_when_full():
	var inv := Inventory.new(5)
	assert_eq(inv.add("hierro", 3), 3)
	assert_eq(inv.add("cristal", 4), 2)
	assert_eq(inv.count("cristal"), 2)
	assert_eq(inv.free_space(), 0)


func test_remove_all_or_nothing():
	var inv := Inventory.new()
	inv.add("hierro", 2)
	assert_false(inv.remove("hierro", 3))
	assert_eq(inv.count("hierro"), 2)
	assert_true(inv.remove("hierro", 2))
	assert_false(inv.items.has("hierro"))


func test_has_all():
	var inv := Inventory.new()
	inv.add("helecho_plasma", 2)
	inv.add("cristal", 1)
	assert_true(inv.has_all({"helecho_plasma": 2, "cristal": 1}))
	assert_false(inv.has_all({"cristal": 2}))


func test_roundtrip_and_tolerant_load():
	var inv := Inventory.new(20)
	inv.add("hierro", 7)
	var copy := Inventory.new()
	copy.load_dict(JSON.parse_string(JSON.stringify(inv.to_dict())))
	assert_eq(copy.capacity, 20)
	assert_eq(copy.count("hierro"), 7)
	copy.load_dict({})
	assert_eq(copy.total(), 0)


# ---------------------------------------------------------------- Día de cosecha (frescura)

func test_born_average_and_move():
	var inv := Inventory.new()
	var other := Inventory.new()
	inv.add("baya_escarcha", 2, 1.0)
	inv.add("baya_escarcha", 2, 3.0)
	assert_eq(inv.born_of("baya_escarcha"), 2.0)
	assert_eq(inv.move("baya_escarcha", 3, other), 3)
	assert_eq(other.born_of("baya_escarcha"), 2.0)
	assert_eq(inv.count("baya_escarcha"), 1)
	assert_eq(inv.born_of("baya_escarcha"), 2.0)
	assert_true(inv.remove("baya_escarcha", 1))
	assert_true(is_nan(inv.born_of("baya_escarcha")), "al vaciar el montón se olvida el día")


func test_move_respects_capacity_and_missing_items():
	var inv := Inventory.new()
	var small := Inventory.new(2)
	inv.add("baya_escarcha", 5, 4.0)
	assert_eq(inv.move("baya_escarcha", 5, small), 2)
	assert_eq(inv.count("baya_escarcha"), 3)
	assert_eq(inv.move("hierro", 1, small), 0)
	assert_eq(inv.move("baya_escarcha", 10, Inventory.new()), 3, "mueve lo que hay")


func test_items_without_day_stay_without_day():
	var inv := Inventory.new()
	inv.add("hierro", 3)
	assert_true(is_nan(inv.born_of("hierro")))
	inv.add("hierro", 1, 5.0)
	assert_true(is_nan(inv.born_of("hierro")), "un montón sin fecha sigue sin fecha")


func test_born_survives_save():
	var inv := Inventory.new(10)
	inv.add("baya_escarcha", 2, 3.0)
	inv.add("hierro", 1)
	var other := Inventory.new()
	other.load_dict(JSON.parse_string(JSON.stringify(inv.to_dict())))
	assert_eq(other.born_of("baya_escarcha"), 3.0)
	assert_true(is_nan(other.born_of("hierro")))
	var old := Inventory.new()
	old.load_dict({"capacity": 5, "items": {"baya_escarcha": 2}})
	assert_true(is_nan(old.born_of("baya_escarcha")), "partida vieja: sin fecha")
