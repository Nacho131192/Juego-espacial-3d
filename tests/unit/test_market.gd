extends "res://tests/test_case.gd"


func _market() -> Market:
	var db := ContentDB.new()
	db.load_all()
	var m := Market.new()
	m.content = db
	return m


func test_saturation_and_floor():
	var m := _market()
	assert_eq(m.sell_price("celula_energia"), 260)
	m.sell("celula_energia", 1)
	assert_eq(m.sell_price("celula_energia"), roundi(260 * 0.97))
	m.sell("celula_energia", 100)
	assert_eq(m.sell_price("celula_energia"), 130)


func test_bulk_equals_one_by_one():
	var a := _market()
	var b := _market()
	var bulk := a.sell("hierro", 30)
	var single := 0
	for i in 30:
		single += b.sell("hierro", 1)
	assert_eq(bulk, single)


func test_new_day_resets_and_varies():
	var m := _market()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	m.sell("hierro", 10)
	m.advance_day(rng)
	var p := m.sell_price("hierro")
	assert_true(p >= roundi(12 * 0.9) and p <= roundi(12 * 1.1))
	assert_eq(m.sold_today.size(), 0)


func test_seeds_not_sellable():
	assert_false(_market().can_sell("semilla_brote"))
	assert_eq(_market().buy_price("semilla_brote"), 20)
	assert_eq(_market().buy_price("hierro"), -1)
