extends "res://tests/test_case.gd"


func _farm() -> Farm:
	var db := ContentDB.new()
	db.load_all()
	var f := Farm.new()
	f.content = db
	return f


func test_grows_without_water_but_yields_less():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_brote", 2)
	f.till(0)
	f.plant(0, "semilla_brote", bag)
	f.till(1)
	f.plant(1, "semilla_brote", bag)
	for d in 2:
		f.water(0)
		f.advance_day()
	assert_true(f.is_ready(0))
	assert_true(f.is_ready(1), "crece aunque no se riegue")
	assert_eq(f.harvest_amount(0), 3)
	assert_eq(f.harvest_amount(1), 2)
	assert_eq(f.harvest(0, bag), "brote_estelar")
	assert_eq(bag.count("brote_estelar"), 3)
	assert_eq(f.plots[0].state, Farm.PlotState.TILLED)


func test_half_watered_yield():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_calabaza", 1)
	f.till(0)
	f.plant(0, "semilla_calabaza", bag)
	for d in 4:
		if d < 2:
			f.water(0)
		f.advance_day()
	assert_true(f.is_ready(0))
	assert_eq(f.harvest_amount(0), 2)


func test_days_after_ready_do_not_count():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_brote", 1)
	f.till(0)
	f.plant(0, "semilla_brote", bag)
	for d in 2:
		f.water(0)
		f.advance_day()
	for d in 3:
		f.advance_day()
	assert_eq(f.harvest_amount(0), 3)


func test_regrow_resets_watering():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_helecho", 1)
	f.till(0)
	f.plant(0, "semilla_helecho", bag)
	for d in 5:
		f.water(0)
		f.advance_day()
	assert_eq(f.harvest(0, bag), "helecho_plasma")
	for d in 2:
		f.advance_day()
	assert_true(f.is_ready(0))
	assert_eq(f.harvest_amount(0), 2)


func test_locked_plots():
	var f := _farm()
	assert_false(f.till(6))
	f.unlock_all()
	assert_true(f.till(17))


func test_harvest_blocked_when_inventory_full():
	var f := _farm()
	var bag := Inventory.new(3)
	bag.add("semilla_brote", 1)
	f.till(0)
	f.plant(0, "semilla_brote", bag)
	for d in 2:
		f.water(0)
		f.advance_day()
	bag.add("hierro", 1)
	assert_eq(f.harvest(0, bag), "", "no caben las 3 unidades")
	assert_eq(bag.count("brote_estelar"), 0)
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
	f.advance_day()
	g.load_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	assert_eq(g.plots[0].days_watered, 1)
	assert_eq(g.plots[0].days_dry, 0)
	assert_eq(g.unlocked, 6)
