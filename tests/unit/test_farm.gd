extends "res://tests/test_case.gd"


func _farm() -> Farm:
	var db := ContentDB.new()
	db.load_all()
	var f := Farm.new()
	f.content = db
	return f


func test_grow_needs_water():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_brote", 1)
	assert_true(f.till(0))
	assert_true(f.plant(0, "semilla_brote", bag))
	assert_eq(bag.count("semilla_brote"), 0)
	f.advance_day()  # sin regar: no crece
	f.water(0)
	f.advance_day()
	assert_false(f.is_ready(0))
	f.water(0)
	f.advance_day()
	assert_true(f.is_ready(0))
	assert_eq(f.harvest(0, bag), "brote_estelar")
	assert_eq(f.plots[0].state, Farm.PlotState.TILLED)


func test_locked_plots():
	var f := _farm()
	assert_false(f.till(6))
	f.unlock_all()
	assert_true(f.till(17))


func test_harvest_blocked_when_inventory_full():
	var f := _farm()
	var bag := Inventory.new(1)
	bag.add("semilla_brote", 1)
	f.till(0)
	f.plant(0, "semilla_brote", bag)
	for d in 2:
		f.water(0)
		f.advance_day()
	bag.add("hierro", 1)
	assert_eq(f.harvest(0, bag), "")
	assert_true(f.is_ready(0))


func test_regrowing_crop():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_helecho", 1)
	f.till(0)
	f.plant(0, "semilla_helecho", bag)
	for d in 5:
		f.water(0)
		f.advance_day()
	assert_eq(f.harvest(0, bag), "helecho_plasma")
	assert_eq(f.plots[0].state, Farm.PlotState.PLANTED)
	for d in 2:
		f.water(0)
		f.advance_day()
	assert_true(f.is_ready(0))


func test_roundtrip():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_brote", 1)
	f.till(0)
	f.plant(0, "semilla_brote", bag)
	f.water(0)
	var g := _farm()
	g.load_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	assert_eq(g.plots[0].state, Farm.PlotState.PLANTED)
	assert_eq(g.plots[0].crop_id, "brote")
	assert_true(g.plots[0].watered)
	assert_eq(g.unlocked, 6)
