extends "res://tests/test_case.gd"

var db: ContentDB


## Mercado sin variación diaria, para comprobar cifras exactas.
func _market() -> Market:
	db = ContentDB.new()
	db.load_all()
	var g := Galaxy.new()
	g.content = db
	var m := Market.new()
	m.content = db
	m.galaxy = g
	m.variation_range = 0.0
	return m


func _st(id: String) -> StationData:
	return db.station(id)


func test_pressure_and_floor():
	var m := _market()
	var ojo := _st("ojo_de_ambar")
	assert_eq(m.price(ojo, "celula_energia"), 150)
	m.sell(ojo, "celula_energia", 1)
	assert_eq(m.price(ojo, "celula_energia"), roundi(150 * 0.97))
	m.sell(ojo, "celula_energia", 100)
	assert_eq(m.price(ojo, "celula_energia"), 75)


func test_bulk_equals_one_by_one():
	var a := _market()
	var bulk := a.sell(_st("ojo_de_ambar"), "hierro", 30)
	var b := _market()
	var single := 0
	for i in 30:
		single += b.sell(_st("ojo_de_ambar"), "hierro", 1)
	assert_eq(bulk, single)


func test_each_station_has_its_own_prices():
	var m := _market()
	m.sell(_st("ojo_de_ambar"), "hierro", 20)
	assert_eq(m.price(_st("mercado_encrucijada"), "hierro"), 12)


func test_new_day_varies_within_range():
	var m := _market()
	m.variation_range = 0.1
	m.advance_day(2, 7)
	var p := m.price(_st("ojo_de_ambar"), "celula_energia")
	assert_true(p >= 135 and p <= 165, str(p))
	var m2 := _market()
	m2.variation_range = 0.1
	m2.advance_day(2, 7)
	assert_eq(m2.price(_st("ojo_de_ambar"), "celula_energia"), p, "misma semilla y día, mismo precio")


func test_seeds_not_sellable_and_sold_only_where_listed():
	var m := _market()
	assert_false(m.can_sell("semilla_brote"))
	assert_true(m.can_sell("hierro"))
	assert_eq(m.buy_price(_st("ojo_de_ambar"), "semilla_brote"), 20)
	assert_eq(m.buy_price(_st("ojo_de_ambar"), "semilla_trigo"), -1)
	assert_eq(m.buy_price(_st("granero_cuna"), "semilla_trigo"), 35)
	assert_eq(m.buy_price(_st("ojo_de_ambar"), "hierro"), -1)


func test_kind_factors():
	var m := _market()
	assert_eq(m.price(_st("taller_yunque"), "pan_estelar"), 154)
	assert_eq(m.price(_st("granero_cuna"), "pan_estelar"), 77)
	assert_eq(m.price(_st("ojo_de_ambar"), "pan_estelar"), 110)
	assert_eq(m.buy_price(_st("granero_cuna"), "pan_estelar"), 89)
	assert_eq(m.buy_price(_st("taller_yunque"), "pan_estelar"), -1)
	assert_eq(m.buy_price(_st("taller_yunque"), "placa_metal"), roundi(40 * 0.7 * 1.15))


func test_pressure_and_recovery():
	var m := _market()
	var ojo := _st("ojo_de_ambar")
	m.sell(ojo, "hierro", 10)
	assert_eq(m.price(ojo, "hierro"), 9)
	for d in [2, 3, 4]:
		m.advance_day(d, 1)
	assert_true(m.price(ojo, "hierro") >= 11, str(m.price(ojo, "hierro")))


func test_buying_raises_price():
	var m := _market()
	var cuna := _st("granero_cuna")
	var first := m.buy_price(cuna, "pan_estelar")
	var cost := m.buy(cuna, "pan_estelar", 5)
	assert_true(cost > first * 5)
	assert_true(m.buy_price(cuna, "pan_estelar") > first)
	assert_eq(m.buy_cost(cuna, "pan_estelar", 3), m.buy(cuna, "pan_estelar", 3), "el coste previsto coincide")


func test_no_profit_in_same_station():
	var m := _market()
	for station_id in ["granero_cuna", "taller_yunque"]:
		var st := _st(station_id)
		var item := "pan_estelar" if station_id == "granero_cuna" else "placa_metal"
		for round in 3:
			for n in [1, 10, 40]:
				var paid := m.buy(st, item, n)
				var got := m.sell(st, item, n)
				assert_true(got < paid, "%s %d: %d >= %d" % [station_id, n, got, paid])
	var cuna := _st("granero_cuna")
	for n in [1, 4, 5]:
		var paid := m.buy(cuna, "queso_algas", n)
		assert_true(m.sell(cuna, "queso_algas", n) < paid, "exclusiva en su origen")


func test_exclusive_grows_with_distance():
	var m := _market()
	assert_eq(m.price(_st("granero_cuna"), "queso_algas"), 250)
	assert_eq(m.price(_st("taller_yunque"), "queso_algas"), 500)
	assert_eq(m.price(_st("ojo_de_ambar"), "queso_algas"), 418)
	assert_eq(m.buy_price(_st("granero_cuna"), "queso_algas"), 288)
	assert_eq(m.buy_price(_st("ojo_de_ambar"), "queso_algas"), -1)


func test_sell_multiplier():
	var m := _market()
	assert_eq(m.sell(_st("ojo_de_ambar"), "pan_estelar", 1, 1.5), 165)


func test_trend():
	var m := _market()
	var ojo := _st("ojo_de_ambar")
	assert_eq(m.trend(ojo, "hierro"), 0)
	m.sell(ojo, "hierro", 5)
	assert_eq(m.trend(ojo, "hierro"), -1)


func test_roundtrip_and_old_save():
	var m := _market()
	m.sell(_st("ojo_de_ambar"), "hierro", 10)
	var m2 := _market()
	m2.load_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	assert_eq(m2.price(_st("ojo_de_ambar"), "hierro"), 9)
	var old := _market()
	old.load_dict({"variation": {"hierro": 1.05}, "sold": {"hierro": 3}})
	assert_eq(old.price(_st("ojo_de_ambar"), "hierro"), 12)


# ---------------------------------------------------------------- Estados de estación

func test_scarcity_pays_more():
	var m := _market()
	m.set_state("taller_yunque", "escasez", "comida", 3)
	assert_eq(m.price(_st("taller_yunque"), "pan_estelar"), 246)
	assert_eq(m.price(_st("taller_yunque"), "hierro"), 12, "otros grupos no cambian")
	assert_eq(m.state_text("taller_yunque"), "Escasez de comida: paga más")
	assert_eq(m.state_text("ojo_de_ambar"), "")


func test_surplus_sells_cheaper():
	var m := _market()
	var yunque := _st("taller_yunque")
	var normal := m.buy_price(yunque, "placa_metal")
	m.set_state("taller_yunque", "excedente", "piezas", 4)
	assert_eq(m.buy_price(yunque, "placa_metal"), roundi(40 * 0.7 * 0.6 * 1.15))
	assert_true(m.buy_price(yunque, "placa_metal") < normal)
	assert_eq(m.state_text("taller_yunque"), "Excedente de piezas: vende más barato")


func test_state_ends():
	var m := _market()
	m.set_state("taller_yunque", "escasez", "comida", 3)
	m.advance_day(2, 1)
	m.advance_day(3, 1)
	assert_eq(m.state_of("taller_yunque").days_left, 1)
	m.advance_day(4, 1)
	assert_true(m.state_of("taller_yunque").get("kind", "") != "escasez" or m.state_of("taller_yunque").days_left > 1,
		"el estado fijado terminó (puede empezar otro nuevo)")


func test_states_are_reproducible_and_reasonably_frequent():
	var a := _market()
	var b := _market()
	var with_state := {}
	for day in range(2, 202):
		a.advance_day(day, 99)
		b.advance_day(day, 99)
		for station_id: String in db.stations:
			assert_eq(a.state_of(station_id), b.state_of(station_id))
			var s := a.state_of(station_id)
			if not s.is_empty():
				with_state[station_id] = int(with_state.get(station_id, 0)) + 1
				assert_true(s.kind in ["escasez", "excedente"])
				assert_true(s.days_left >= 1 and s.days_left <= 5)
				var st := _st(station_id)
				if s.kind == "excedente":
					assert_true(s.group in st.produces, station_id)
				else:
					assert_false(s.group in st.produces, station_id)
					assert_true(s.group in ["comida", "minerales", "piezas", "lujo", "energia"])
	for station_id: String in db.stations:
		var frac := float(with_state.get(station_id, 0)) / 200.0
		assert_true(frac >= 0.15 and frac <= 0.45, "%s %.2f" % [station_id, frac])


func test_state_survives_save():
	var m := _market()
	m.set_state("granero_cuna", "excedente", "comida", 2)
	var m2 := _market()
	m2.load_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	assert_eq(m2.state_of("granero_cuna").kind, "excedente")
	assert_eq(int(m2.state_of("granero_cuna").days_left), 2)


# ---------------------------------------------------------------- Existencias de las exclusivas

func test_exclusive_stock_is_limited_and_restocks():
	var m := _market()
	var cuna := _st("granero_cuna")
	assert_eq(m.stock_left(cuna, "queso_algas"), 10)
	assert_eq(m.stock_left(cuna, "pan_estelar"), -1, "lo demás no tiene límite")
	var first := m.buy_price(cuna, "queso_algas")
	assert_eq(m.buy(cuna, "queso_algas", 4), first * 4, "el precio de la exclusiva no sube al comprar")
	assert_eq(m.stock_left(cuna, "queso_algas"), 6)
	assert_eq(m.buy_cost(cuna, "queso_algas", 20), first * 6, "solo se puede comprar lo que queda")
	assert_eq(m.buy(cuna, "queso_algas", 20), first * 6)
	assert_eq(m.stock_left(cuna, "queso_algas"), 0)
	assert_eq(m.buy_price(cuna, "queso_algas"), -1, "agotada")
	m.advance_day(2, 1)
	assert_eq(m.stock_left(cuna, "queso_algas"), 10)


func test_stations_sell_only_their_list():
	var m := _market()
	var cuna := _st("granero_cuna")
	assert_eq(m.goods(cuna), ["semilla_trigo", "queso_algas", "trigo_solar", "pan_estelar", "calabaza_vacio"])
	assert_eq(m.buy_price(cuna, "estofado_magma"), -1, "produce comida, pero no vende toda la comida del juego")
	assert_eq(m.buy_price(cuna, "baya_escarcha"), -1)
	assert_eq(m.price(cuna, "estofado_magma"), roundi(190 * 0.7), "lo que produce lo sigue pagando barato")
