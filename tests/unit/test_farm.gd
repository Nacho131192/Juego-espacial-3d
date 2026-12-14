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


# ---------------------------------------------------------------- Abono, calidad, restos y semillas

func _grown(f: Farm, seed_id: String, days: int, water_days: int, fertilize: bool, bag: Inventory) -> void:
	bag.add(seed_id, 1)
	f.till(0)
	f.plant(0, seed_id, bag)
	if fertilize:
		bag.add("abono", 1)
		assert_true(f.fertilize(0, bag))
	for d in days:
		if d < water_days:
			f.water(0)
		f.advance_day()


func test_fertilized_and_watered_is_excellent():
	var f := _farm()
	var bag := Inventory.new()
	_grown(f, "semilla_brote", 2, 2, true, bag)
	assert_eq(bag.count("abono"), 0)
	assert_eq(f.harvest_quality(0), 2)
	assert_eq(f.harvest(0, bag, 3), "brote_estelar#2")
	assert_eq(bag.count("brote_estelar#2"), 3)
	assert_eq(bag.count("restos_cosecha"), 1)


func test_fertilized_without_water_is_good_and_smaller():
	var f := _farm()
	var bag := Inventory.new()
	_grown(f, "semilla_brote", 2, 0, true, bag)
	assert_eq(f.harvest_quality(0), 1)
	assert_eq(f.harvest(0, bag, 3), "brote_estelar#1")
	assert_eq(bag.count("brote_estelar#1"), 2)


func test_unfertilized_is_normal():
	var f := _farm()
	var bag := Inventory.new()
	_grown(f, "semilla_brote", 2, 2, false, bag)
	assert_eq(f.harvest_quality(0), 0)
	assert_eq(f.harvest(0, bag, 3), "brote_estelar")


func test_fertilize_rules():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("abono", 3)
	assert_false(f.fertilize(0, bag), "parcela vacía")
	f.till(0)
	assert_false(f.fertilize(0, bag), "sin plantar")
	bag.add("semilla_helecho", 1)
	f.plant(0, "semilla_helecho", bag)
	assert_true(f.fertilize(0, bag))
	assert_false(f.fertilize(0, bag), "ya tiene abono")
	assert_eq(bag.count("abono"), 2)
	var empty := Inventory.new()
	f.till(1)
	bag.add("semilla_brote", 1)
	f.plant(1, "semilla_brote", bag)
	assert_false(f.fertilize(1, empty), "sin abono")
	# Al rebrotar, el abono se gasta.
	for d in 5:
		f.advance_day()
	f.harvest(0, bag, 6)
	assert_false(f.plots[0].fertilized)
	assert_eq(f.plots[0].state, Farm.PlotState.PLANTED)


func test_harvest_extras_only_if_they_fit():
	var f := _farm()
	var bag := Inventory.new(3)
	_grown(f, "semilla_brote", 2, 2, false, bag)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	assert_eq(f.harvest(0, bag, 3, rng), "brote_estelar")
	assert_eq(bag.count("brote_estelar"), 3)
	assert_eq(bag.count("restos_cosecha"), 0, "no cabían: no pasa nada")
	assert_eq(bag.total(), 3)


func test_seed_recovery_rates():
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for fert in [false, true]:
		var seeds := 0
		for i in 1000:
			var f := _farm()
			var bag := Inventory.new()
			_grown(f, "semilla_brote", 2, 2, fert, bag)
			f.harvest(0, bag, 3, rng)
			seeds += bag.count("semilla_brote")
		if fert:
			assert_true(seeds >= 350 and seeds <= 450, "con abono %d" % seeds)
		else:
			assert_true(seeds >= 70 and seeds <= 130, "sin abono %d" % seeds)


func test_fertilized_survives_save():
	var f := _farm()
	var bag := Inventory.new()
	_grown(f, "semilla_calabaza", 1, 1, true, bag)
	var g := _farm()
	g.load_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	assert_true(g.plots[0].fertilized)
	var old := _farm()
	old.load_dict({"plots": [{"state": 2, "crop_id": "brote", "days_grown": 1}]})
	assert_false(old.plots[0].fertilized)


func test_ready_count():
	var f := _farm()
	var bag := Inventory.new()
	bag.add("semilla_brote", 3)
	for i in 3:
		f.till(i)
		f.plant(i, "semilla_brote", bag)
	assert_eq(f.ready_count(), 0)
	f.advance_day()
	f.advance_day()
	assert_eq(f.ready_count(), 3)
	f.harvest(0, bag)
	assert_eq(f.ready_count(), 2)
