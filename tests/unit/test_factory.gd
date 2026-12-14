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


# ---------------------------------------------------------------- Calidad y modos

func test_modes_change_time_and_quality():
	var db := ContentDB.new()
	db.load_all()
	for case in [["normal", 0, 60.0, "pan_estelar"], ["cuidadoso", 0, 120.0, "pan_estelar#1"],
			["rapido", 1, 30.0, "pan_estelar"], ["cuidadoso", 2, 120.0, "pan_estelar#2"],
			["rapido", 0, 30.0, "pan_estelar"], ["normal", 2, 60.0, "pan_estelar#2"]]:
		var f := Factory.new()
		f.content = db
		var inv := Inventory.new()
		inv.add("trigo_solar", 2)
		assert_true(f.start("pan", inv, 1, case[0], case[1]))
		assert_eq(f.minutes_left, case[2], str(case))
		f.advance(case[2])
		assert_true(f.output_ready)
		assert_eq(f.output_key(), case[3], str(case))
		var out := Inventory.new()
		assert_true(f.collect(out))
		assert_eq(out.count(case[3]), 1, str(case))
		assert_eq(f.mode, "normal", "tras recoger vuelve a normal")


func test_unknown_mode_is_rejected_and_state_survives_save():
	var db := ContentDB.new()
	db.load_all()
	var f := Factory.new()
	f.content = db
	var inv := Inventory.new()
	inv.add("trigo_solar", 4)
	assert_false(f.start("pan", inv, 1, "turbo", 0))
	assert_eq(inv.count("trigo_solar"), 4)
	assert_true(f.start("pan", inv, 2, "cuidadoso", 1))
	var g := Factory.new()
	g.content = db
	g.load_dict(JSON.parse_string(JSON.stringify(f.to_dict())))
	assert_eq(g.mode, "cuidadoso")
	assert_eq(g.quality, 1)
	assert_eq(g.output_key(), "pan_estelar#2")
	var old := Factory.new()
	old.content = db
	old.load_dict({"recipe": "pan", "minutes_left": 10.0, "ready": false, "batches": 1})
	assert_eq(old.mode, "normal")
	assert_eq(old.output_key(), "pan_estelar")
