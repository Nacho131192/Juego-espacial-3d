extends "res://tests/test_case.gd"


func _factory() -> Factory:
	var db := ContentDB.new()
	db.load_all()
	var f := Factory.new()
	f.content = db
	return f


func test_full_cycle():
	var f := _factory()
	var inv := Inventory.new()
	inv.add("hierro", 4)
	assert_true(f.start("placas", inv))
	assert_eq(inv.count("hierro"), 1)
	assert_false(f.start("placas", inv))
	f.advance(59.0)
	assert_false(f.output_ready)
	f.advance(1.0)
	assert_true(f.output_ready)
	assert_true(f.collect(inv))
	assert_eq(inv.count("placa_metal"), 1)
	assert_false(f.is_busy())


func test_missing_inputs():
	var f := _factory()
	var inv := Inventory.new()
	inv.add("helecho_plasma", 2)
	assert_false(f.can_start("celulas", inv))


func test_collect_needs_space():
	var f := _factory()
	var inv := Inventory.new(3)
	inv.add("hierro", 3)
	f.start("placas", inv)
	f.advance(60.0)
	inv.add("cristal", 3)
	assert_false(f.collect(inv))
	assert_true(f.output_ready)


func test_batches_and_roundtrip():
	var f := _factory()
	var inv := Inventory.new()
	inv.add("hierro", 6)
	assert_true(f.start("placas", inv, 2))
	var g := _factory()
	g.load_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	g.advance(120.0)
	assert_true(g.collect(inv))
	assert_eq(inv.count("placa_metal"), 2)


func test_roundtrip():
	var f := _factory()
	var inv := Inventory.new()
	inv.add("hierro", 3)
	f.start("placas", inv)
	f.advance(20.0)
	var g := _factory()
	g.load_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	assert_eq(g.recipe_id, "placas")
	assert_eq(int(g.minutes_left), 40)
	assert_true(g.is_busy())
