extends "res://tests/test_case.gd"


func _setup() -> Array:
	var db := ContentDB.new()
	db.load_all()
	var g := Galaxy.new()
	g.content = db
	return [db, g]


func test_no_crop_is_useless():
	var db: ContentDB = _setup()[0]
	var best := Balance.best_farm_per_day(db)
	for id: String in db.crops:
		var v := Balance.farm_per_day(db, id)
		assert_true(v >= best * 0.5, "%s da %.0f frente a %.0f" % [id, v, best])


func test_no_activity_dominates():
	var s := _setup()
	var db: ContentDB = s[0]
	var values := {
		"granja": Balance.best_farm_per_day(db),
		"minería segura": Balance.home_mining_per_day(db, 0),
		"minería peligrosa": Balance.home_mining_per_day(db, 1),
		"comercio": Balance.best_trade_per_day(db, s[1]),
	}
	var lo: float = values.values().min()
	var hi: float = values.values().max()
	assert_true(lo > 0.0, str(values))
	assert_true(hi <= lo * 2.0, str(values))


func test_trade_pays_the_fuel():
	var s := _setup()
	var db: ContentDB = s[0]
	# Toda exclusiva tiene al menos un destino a un salto donde llevarla da beneficio tras pagar las células.
	for it: ItemData in db.items.values():
		if it.group == "exclusiva":
			assert_true(Balance.best_route(db, s[1], it.id).profit > 0.0, it.id)


func test_factory_adds_value():
	var db: ContentDB = _setup()[0]
	for r: RecipeData in db.recipes.values():
		var cost := 0
		for k in r.inputs:
			cost += db.item(k).base_price * int(r.inputs[k])
		assert_true(db.item(r.output_id).base_price * r.output_qty > cost, r.id)


func test_every_module_fits_somewhere_on_the_caza():
	var db: ContentDB = _setup()[0]
	var caza := Loadout.from_ship(db, "caza")
	for id: String in db.modules:
		var m: ModuleData = db.modules[id]
		# Los básicos solo caben si son del tamaño exacto del caza (2).
		if m.size > 2 or (m.slot_type == "core" and m.size != 2):
			continue
		var ok := false
		for key in caza.slot_keys():
			var why := caza.why_not_fit(key, id)
			if not (why.begins_with("No cabe") or why.begins_with("Este hueco es para")):
				ok = true
		assert_true(ok, "%s no cabe en ningún hueco del caza" % id)


func test_caza_can_carry_passengers_and_cargo():
	var db: ContentDB = _setup()[0]
	var caza := Loadout.from_ship(db, "caza")
	assert_eq(caza.why_not_fit("int_2", "pasaje_2"), "")
	assert_eq(caza.mount("int_2", "pasaje_2"), "")
	assert_true(caza.energy_used() <= caza.energy_total())
	assert_eq(caza.passenger_seats(), 4)
	assert_eq(caza.hold_capacity(), 20)


func test_prices_rise_with_rating():
	var db: ContentDB = _setup()[0]
	for id: String in db.modules:
		var m: ModuleData = db.modules[id]
		if m.rating != "C":
			continue
		var base := id.substr(0, id.length() - 1)
		var b := db.module(base + "b")
		var a := db.module(base + "a")
		assert_true(b != null and a != null, base)
		assert_true(m.price < b.price and b.price < a.price, "%s: %d, %d, %d" % [base, m.price, b.price, a.price])


func test_mula_out_carries_the_caza_but_is_slower():
	var db: ContentDB = _setup()[0]
	var caza := Loadout.from_ship(db, "caza")
	var mula := Loadout.from_ship(db, "mula")
	assert_true(mula.hold_capacity() >= caza.hold_capacity() * 2)
	assert_true(mula.speed_mult() < caza.speed_mult())
	assert_true(mula.max_hull() > caza.max_hull())
