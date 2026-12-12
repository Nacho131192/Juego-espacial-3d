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
