extends "res://tests/test_case.gd"

const GameStateScript := preload("res://scripts/autoload/game_state.gd")
const SaveManagerScript := preload("res://scripts/autoload/save_manager.gd")
const TEST_PATH := "user://test_save.json"


func _gs() -> Node:
	var gs = GameStateScript.new()
	gs._ready()
	var sm = SaveManagerScript.new()
	sm.path = TEST_PATH
	gs.save = sm
	gs.new_game("Test")
	gs.hold.clear()
	# Una partida nueva puede empezar con alguna estación en escasez o excedente:
	# las pruebas parten de un mercado sin estados para que las cifras sean fijas.
	gs.market.stations = {}
	return gs


func _cleanup(gs: Node) -> void:
	if FileAccess.file_exists(TEST_PATH):
		DirAccess.remove_absolute(TEST_PATH)
	gs.save.free()
	gs.free()


func test_new_game_start_values():
	var gs := _gs()
	assert_eq(gs.credits, 500)
	assert_eq(gs.storage.count("semilla_brote"), 10)
	assert_eq(gs.storage.count("semilla_calabaza"), 4)
	assert_eq(gs.hold.capacity, 20)
	assert_eq(gs.backpack.capacity, 30)
	assert_eq(gs.storage.capacity, 200)
	assert_eq(gs.farm.unlocked, 6)
	assert_eq(gs.hull, 100)
	assert_eq(gs.location, "base")
	_cleanup(gs)


func test_tick_past_end_passes_out_and_saves():
	var gs := _gs()
	gs.credits = 1000
	gs.tick(900.0)
	assert_eq(gs.credits, 950)
	assert_eq(gs.clock.day, 2)
	assert_true(gs.save.has_save())
	_cleanup(gs)


func test_tick_does_nothing_when_not_running():
	var gs := _gs()
	gs.running = false
	gs.tick(900.0)
	assert_eq(gs.clock.day, 1)
	_cleanup(gs)


func test_pass_out_cap_and_zero():
	var gs := _gs()
	gs.credits = 20000
	gs.pass_out()
	assert_eq(gs.credits, 19500)
	gs.credits = 0
	gs.pass_out()
	assert_eq(gs.credits, 0)
	_cleanup(gs)


func test_sleep_advances_factory_overnight():
	var gs := _gs()
	gs.storage.add("helecho_plasma", 3)
	gs.storage.add("cristal", 1)
	gs.clock.minute_of_day = 1380.0
	assert_true(gs.factory.start("celulas", gs.storage))
	gs.sleep()
	assert_true(gs.factory.output_ready)
	assert_eq(gs.clock.time_string(), "06:00")
	_cleanup(gs)


func test_sleep_calls_location_provider():
	var gs := _gs()
	var called := [false]
	gs.location_provider = func(): called[0] = true
	gs.sleep()
	assert_true(called[0])
	_cleanup(gs)


func test_ship_destroyed():
	var gs := _gs()
	gs.credits = 100
	gs.hold.add("hierro", 5)
	gs.hull = 0
	gs.location = "space"
	gs.ship_destroyed()
	assert_eq(gs.credits, 0)
	assert_eq(gs.hold.total(), 0)
	assert_eq(gs.hull, gs.max_hull)
	assert_eq(gs.location, "base")
	assert_false(gs.save.has_save())
	_cleanup(gs)


func test_repair_base():
	var gs := _gs()
	gs.storage.add("placa_metal", 9)
	assert_false(gs.repair_base())
	gs.storage.add("placa_metal", 1)
	assert_true(gs.repair_base())
	assert_eq(gs.farm.unlocked, 18)
	assert_eq(gs.storage.capacity, 500)
	assert_true(gs.flags.get("base_repaired", false))
	assert_eq(gs.storage.count("placa_metal"), 0)
	_cleanup(gs)


func test_take_from_base_mixed():
	var gs := _gs()
	gs.backpack.add("placa_metal", 5)
	gs.storage.add("placa_metal", 5)
	assert_true(gs.take_from_base({"placa_metal": 10}))
	assert_eq(gs.backpack.count("placa_metal") + gs.storage.count("placa_metal"), 0)
	assert_false(gs.take_from_base({"placa_metal": 1}))
	_cleanup(gs)


func test_start_and_collect_factory_from_base():
	var gs := _gs()
	gs.backpack.add("hierro", 2)
	gs.storage.add("hierro", 1)
	assert_true(gs.start_factory("placas"))
	assert_eq(gs.backpack.count("hierro") + gs.storage.count("hierro"), 0)
	assert_false(gs.start_factory("placas"))
	assert_false(gs.collect_factory())
	gs.factory.advance(60.0)
	assert_true(gs.collect_factory())
	assert_eq(gs.storage.count("placa_metal"), 1)
	_cleanup(gs)


func test_collect_factory_falls_back_to_backpack():
	var gs := _gs()
	gs.storage.add("hierro", 3)
	gs.start_factory("placas")
	gs.factory.advance(60.0)
	gs.storage.add("cristal", gs.storage.free_space())
	assert_true(gs.collect_factory())
	assert_eq(gs.backpack.count("placa_metal"), 1)
	_cleanup(gs)


func test_repair_hull_costs_per_point():
	var gs := _gs()
	gs.set_hull(40)
	gs.credits = 1000
	assert_eq(gs.hull_repair_cost(), 60 * gs.HULL_REPAIR_PER_POINT)
	assert_true(gs.repair_hull())
	assert_eq(gs.hull, 100)
	assert_eq(gs.credits, 1000 - 60 * gs.HULL_REPAIR_PER_POINT)
	assert_false(gs.repair_hull())
	_cleanup(gs)


func test_repair_hull_partial_when_short_of_credits():
	var gs := _gs()
	gs.set_hull(40)
	gs.credits = 5 * gs.HULL_REPAIR_PER_POINT
	assert_true(gs.repair_hull())
	assert_eq(gs.hull, 45)
	assert_eq(gs.credits, 0)
	_cleanup(gs)


func test_factory_batches_from_base():
	var gs := _gs()
	gs.storage.add("hierro", 10)
	assert_eq(gs.max_batches("placas"), 3)
	assert_true(gs.start_factory("placas", 3))
	assert_eq(gs.storage.count("hierro"), 1)
	assert_eq(int(gs.factory.minutes_left), 180)
	gs.factory.advance(180.0)
	assert_true(gs.collect_factory())
	assert_eq(gs.storage.count("placa_metal"), 3)
	assert_false(gs.start_factory("placas", 2))
	_cleanup(gs)


func test_buy_second_hold():
	var gs := _gs()
	gs.credits = 1500
	assert_eq(gs.buy_module("int_1", "bodega_3"), "")
	assert_eq(gs.hold.capacity, 40)
	assert_eq(gs.credits, 0)
	assert_true(gs.buy_module("int_2", "bodega_2") != "", "sin créditos no se compra")
	_cleanup(gs)


func test_buy_armour_raises_hull():
	var gs := _gs()
	gs.credits = 5000
	assert_eq(gs.buy_module("int_2", "blindaje_1"), "")
	assert_eq(gs.max_hull, 150)
	assert_eq(gs.hull, 150)
	_cleanup(gs)


func test_buy_fails_without_space_or_money():
	var gs := _gs()
	gs.credits = 10
	assert_false(gs.buy("semilla_brote", 1, gs.hold))
	gs.credits = 10000
	gs.hold.add("hierro", 20)
	assert_false(gs.buy("semilla_brote", 1, gs.hold))
	assert_eq(gs.credits, 10000)
	gs.hold.clear()
	assert_true(gs.buy("semilla_brote", 2, gs.hold))
	assert_eq(gs.credits, 9960)
	_cleanup(gs)


func test_sell_moves_credits():
	var gs := _gs()
	gs.hold.add("hierro", 3)
	var got: int = gs.sell("hierro", 3, gs.hold)
	assert_true(got > 0)
	assert_eq(gs.credits, 500 + got)
	assert_eq(gs.hold.count("hierro"), 0)
	assert_eq(gs.sell("hierro", 1, gs.hold), 0)
	_cleanup(gs)


func test_roundtrip():
	var gs := _gs()
	gs.credits = 777
	gs.clock.minute_of_day = 900.0
	gs.hold.add("cristal", 2)
	gs.farm.till(0)
	gs.storage.add("hierro", 3)
	gs.factory.start("placas", gs.storage)
	gs.flags["intro_seen"] = true
	gs.ship.mount("tool_1", "laser_minero_mk2_1")
	gs.location = "space"
	gs.ship_position = Vector3(1, 2, 3)
	var data = JSON.parse_string(JSON.stringify(gs.to_dict()))
	var other := _gs()
	other.load_dict(data)
	assert_eq(other.credits, 777)
	assert_eq(int(other.clock.minute_of_day), 900)
	assert_eq(other.hold.count("cristal"), 2)
	assert_eq(other.farm.plots[0].state, Farm.PlotState.TILLED)
	assert_eq(other.factory.recipe_id, "placas")
	assert_true(other.flags.get("intro_seen", false))
	assert_eq(other.ship.slots["tool_1"], "laser_minero_mk2_1")
	assert_eq(other.mining_power, 2.0)
	assert_eq(other.location, "space")
	assert_eq(other.ship_position, Vector3(1, 2, 3))
	assert_eq(other.player_name, "Test")
	_cleanup(other)
	_cleanup(gs)


# ---------------------------------------------------------------- Etapa 2: galaxia

func test_new_game_starts_in_brasa_visited():
	var gs := _gs()
	assert_eq(gs.system_id, "brasa")
	assert_eq(gs.visited, ["brasa"])
	assert_eq(gs.debt, 0)
	assert_true(gs.galaxy_seed != 0)
	assert_eq(gs.current_system().display_name, "Brasa")
	_cleanup(gs)


func test_jump_spends_cells_and_moves():
	var gs := _gs()
	gs.hold.add("celula_energia", 3)
	assert_true(gs.can_jump("cuna_verde"))
	assert_true(gs.jump("cuna_verde"))
	assert_eq(gs.cells(), 1)
	assert_eq(gs.system_id, "cuna_verde")
	assert_true("cuna_verde" in gs.visited)
	assert_eq(gs.arrival, "jump")
	assert_eq(gs.ship_position, Vector3.ZERO)
	assert_false(gs.jump("caldera"), "cuesta 2 y queda 1")
	assert_eq(gs.system_id, "cuna_verde")
	_cleanup(gs)


func test_cargo_reduces_range():
	var gs := _gs()
	gs.hold.add("celula_energia", 2)
	assert_true(gs.can_jump("escarcha"))
	gs.hold.add("hierro", 18)
	assert_eq(gs.current_range(), 7.0)
	assert_false(gs.can_jump("escarcha"), "8,2 al con la bodega llena")
	_cleanup(gs)


func test_debt_paid_from_income_never_negative():
	var gs := _gs()
	gs.credits = 0
	gs.add_debt(270)
	gs.add_credits(100)
	assert_eq(gs.credits, 0)
	assert_eq(gs.debt, 170)
	gs.add_credits(500)
	assert_eq(gs.credits, 330)
	assert_eq(gs.debt, 0)
	gs.add_credits(-1000)
	assert_eq(gs.credits, 0)
	assert_eq(gs.debt, 0)
	_cleanup(gs)


func test_tow_from_relicario_broke():
	var gs := _gs()
	gs.system_id = "relicario"
	gs.credits = 0
	var t: Dictionary = gs.tow()
	assert_eq(t, {"to": "brasa", "cost": 270})
	assert_eq(gs.system_id, "brasa")
	assert_eq(gs.debt, 270)
	assert_eq(gs.credits, 0)
	assert_eq(gs.arrival, "station")
	assert_eq(gs.station_id, "ojo_de_ambar")
	_cleanup(gs)


func test_tow_pays_what_it_can():
	var gs := _gs()
	gs.system_id = "relicario"
	gs.credits = 100
	gs.tow()
	assert_eq(gs.credits, 0)
	assert_eq(gs.debt, 170)
	_cleanup(gs)


func test_tow_not_offered_when_not_needed():
	var gs := _gs()
	gs.system_id = "yunque"
	assert_eq(gs.tow(), {}, "vende células")
	gs.system_id = "escarcha"
	gs.hold.add("celula_energia", 2)
	assert_eq(gs.tow(), {}, "puede saltar")
	assert_eq(gs.system_id, "escarcha")
	_cleanup(gs)


func test_recharge():
	var gs := _gs()
	gs.system_id = "cuna_verde"
	assert_eq(gs.add_recharge(119.0), 0)
	assert_eq(gs.add_recharge(1.0), 1)
	assert_eq(gs.cells(), 1)
	assert_eq(gs.add_recharge(250.0), 2)
	gs.system_id = "brasa"
	assert_eq(gs.add_recharge(500.0), 0)
	_cleanup(gs)


func test_recharge_stops_when_hold_full():
	var gs := _gs()
	gs.system_id = "cuna_verde"
	gs.hold.add("hierro", 20)
	assert_eq(gs.add_recharge(240.0), 0)
	_cleanup(gs)


func test_pirates_respawn_daily():
	var gs := _gs()
	gs.system_id = "yunque"
	gs.record_pirate_down()
	gs.record_pirate_down()
	assert_eq(gs.pirates_alive(4), 2)
	gs.system_id = "brasa"
	assert_eq(gs.pirates_alive(4), 4, "cada sistema lleva su cuenta")
	gs.system_id = "yunque"
	gs.sleep()
	assert_eq(gs.pirates_alive(4), 4)
	_cleanup(gs)


func test_cell_price_and_buy():
	var gs := _gs()
	assert_eq(gs.cell_price(gs.content.station("ojo_de_ambar")), 225)
	assert_eq(gs.cell_price(gs.content.station("bastion_ceniza")), 375)
	gs.station_id = "ojo_de_ambar"
	gs.credits = 1000
	assert_true(gs.buy_cells(2))
	assert_eq(gs.credits, 550)
	assert_eq(gs.cells(), 2)
	gs.credits = 200
	assert_false(gs.buy_cells(1), "no llega el dinero")
	gs.station_id = "granero_cuna"
	gs.credits = 1000
	assert_false(gs.buy_cells(1), "no vende células")
	_cleanup(gs)


func test_galaxy_roundtrip():
	var gs := _gs()
	gs.hold.add("celula_energia", 2)
	gs.jump("cuna_verde")
	gs.add_debt(50)
	gs.record_pirate_down()
	gs.add_recharge(30.0)
	gs.station_id = "granero_cuna"
	var d: Dictionary = JSON.parse_string(JSON.stringify(gs.to_dict()))
	assert_eq(int(d.version), 4)
	var gs2 := _gs()
	gs2.load_dict(d)
	assert_eq(gs2.system_id, "cuna_verde")
	assert_eq(gs2.visited, ["brasa", "cuna_verde"])
	assert_eq(gs2.debt, 50)
	assert_eq(gs2.galaxy_seed, gs.galaxy_seed)
	assert_eq(gs2.pirates_alive(4), 3)
	assert_eq(gs2.recharge_minutes, 30.0)
	assert_eq(gs2.station_id, "granero_cuna")
	_cleanup(gs)
	_cleanup(gs2)


func test_death_far_away_returns_home():
	var gs := _gs()
	gs.system_id = "yunque"
	gs.station_id = "taller_yunque"
	gs.ship_destroyed()
	assert_eq(gs.system_id, "brasa")
	assert_eq(gs.station_id, "")
	assert_eq(gs.location, "base")
	_cleanup(gs)


# ---------------------------------------------------------------- Etapa 2, parte 2: mercados

func test_selling_where_needed_pays_more():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.hold.add("pan_estelar", 2)
	gs.system_id = "yunque"
	gs.station_id = "taller_yunque"
	assert_eq(gs.sell("pan_estelar", 1, gs.hold), 154)
	gs.system_id = "brasa"
	gs.station_id = "ojo_de_ambar"
	assert_eq(gs.sell("pan_estelar", 1, gs.hold), 110)
	_cleanup(gs)


func test_buying_goods_at_producer():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.hold.clear()
	gs.credits = 1000
	gs.system_id = "cuna_verde"
	gs.station_id = "granero_cuna"
	assert_true(gs.buy("pan_estelar", 2, gs.hold))
	assert_eq(gs.hold.count("pan_estelar"), 2)
	assert_eq(gs.credits, 1000 - 89 - 89)
	assert_false(gs.buy("hierro", 1, gs.hold), "Cuna no vende minerales")
	assert_true(gs.buy("semilla_trigo", 3, gs.hold))
	assert_eq(gs.credits, 1000 - 89 - 89 - 105)
	gs.credits = 10
	assert_false(gs.buy("pan_estelar", 1, gs.hold))
	_cleanup(gs)


func test_selling_without_station_uses_home_station():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.hold.add("hierro", 1)
	gs.station_id = ""
	assert_eq(gs.sell("hierro", 1, gs.hold), 12)
	_cleanup(gs)


func test_engine_upgrade_needs_materials_and_extends_range():
	var gs := _gs()
	gs.hold.clear()
	gs.credits = 3000
	gs.system_id = "yunque"
	gs.station_id = "taller_yunque"
	assert_true("materiales" in gs.buy_module("core_salto", "salto_2a"), "faltan materiales")
	assert_eq(gs.credits, 3000)
	gs.hold.add("aleacion_titanio", 2)
	gs.hold.add("circuitos", 2)
	gs.hold.add("ambar_estelar", 1)
	assert_eq(gs.buy_module("core_salto", "salto_2a"), "")
	assert_eq(gs.credits, 500)
	assert_eq(gs.hold.total(), 0)
	assert_eq(gs.current_range(), 14.0)
	var d: Dictionary = JSON.parse_string(JSON.stringify(gs.to_dict()))
	var gs2 := _gs()
	gs2.load_dict(d)
	gs2.hold.clear()
	assert_eq(gs2.current_range(), 14.0)
	assert_eq(gs2.ship.slots["core_salto"], "salto_2a")
	_cleanup(gs)
	_cleanup(gs2)


func test_upgrade_not_sold_at_wrong_station():
	var gs := _gs()
	gs.credits = 9000
	gs.hold.clear()
	gs.hold.add("aleacion_titanio", 2)
	gs.hold.add("circuitos", 2)
	gs.hold.add("ambar_estelar", 1)
	gs.station_id = "ojo_de_ambar"
	assert_true(gs.buy_module("core_salto", "salto_2a") != "")
	assert_false("salto_2a" in gs.modules_for_sale())
	assert_true("bodega_3" in gs.modules_for_sale())
	_cleanup(gs)


func test_learn_station_and_rumors():
	var gs := _gs()
	assert_true(gs.known.is_empty())
	gs.market.set_state("taller_yunque", "escasez", "comida", 3)
	gs.learn_station("taller_yunque")
	assert_eq(int(gs.known["taller_yunque"].day), 1)
	assert_eq(gs.known["taller_yunque"].state, "Escasez de comida: paga más")
	gs.learn_station("no_existe")
	assert_eq(gs.known.size(), 1)
	# Rumores: solo donde se venden y si llega el dinero.
	gs.station_id = "ojo_de_ambar"
	gs.credits = 100
	assert_eq(gs.buy_rumors(), [])
	assert_eq(gs.credits, 100)
	gs.system_id = "encrucijada"
	gs.station_id = "mercado_encrucijada"
	var names: Array = gs.buy_rumors()
	assert_eq(gs.credits, 50)
	assert_eq(names.size(), 3)
	var systems := {}
	for station_id: String in gs.known:
		systems[gs.content.station_system(station_id)] = true
	assert_false(systems.has("encrucijada"), "los rumores son de otros sistemas")
	assert_true(systems.size() >= 3)
	gs.credits = 20
	assert_eq(gs.buy_rumors(), [])
	var d: Dictionary = JSON.parse_string(JSON.stringify(gs.to_dict()))
	var gs2 := _gs()
	gs2.load_dict(d)
	assert_eq(gs2.known.size(), gs.known.size())
	assert_eq(gs2.known["taller_yunque"].state, "Escasez de comida: paga más")
	_cleanup(gs)
	_cleanup(gs2)


func test_new_game_has_two_cells():
	var gs := _gs()
	gs.new_game("Test")
	assert_eq(gs.cells(), 2)
	assert_eq(gs.hold.total(), 2)
	_cleanup(gs)


func test_ledger_by_activity():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.hold.clear()
	gs.hold.capacity = 40
	gs.credits = 2000
	gs.hold.add("hierro", 5)
	gs.station_id = "ojo_de_ambar"
	var iron: int = gs.sell("hierro", 5, gs.hold)
	assert_eq(gs.ledger[1].mineria, iron)
	# Compro 4 panes en Cuna, añado 2 míos y vendo los 6 en Yunque.
	gs.system_id = "cuna_verde"
	gs.station_id = "granero_cuna"
	assert_true(gs.buy("pan_estelar", 4, gs.hold))
	gs.hold.add("pan_estelar", 2)
	gs.system_id = "yunque"
	gs.station_id = "taller_yunque"
	var total: int = gs.sell("pan_estelar", 6, gs.hold)
	assert_eq(gs.ledger[1].comercio + gs.ledger[1].granja, total)
	assert_eq(gs.ledger[1].comercio, roundi(total * 4.0 / 6.0))
	assert_eq(gs.bought.get("pan_estelar", 0), 0)
	gs.add_income("piratas", 150)
	assert_eq(gs.ledger[1].piratas, 150)
	assert_true("Minería" in gs.ledger_text(1), gs.ledger_text(1))
	assert_eq(gs.ledger_text(5), "")
	_cleanup(gs)


func test_ledger_keeps_seven_days_and_survives_save():
	var gs := _gs()
	for d in 8:
		gs.add_income("piratas", 10)
		gs.sleep()
	assert_eq(gs.clock.day, 9)
	gs.add_income("piratas", 10)
	var days: Array = gs.ledger.keys()
	days.sort()
	assert_eq(days, [3, 4, 5, 6, 7, 8, 9])
	var gs2 := _gs()
	gs2.load_dict(JSON.parse_string(JSON.stringify(gs.to_dict())))
	assert_eq(gs2.ledger[9].piratas, 10)
	assert_eq(gs2.ledger.size(), 7)
	_cleanup(gs)
	_cleanup(gs2)


func test_buying_more_exclusives_than_stock():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.hold.capacity = 40
	gs.credits = 10000
	gs.system_id = "cuna_verde"
	gs.station_id = "granero_cuna"
	assert_true(gs.buy("queso_algas", 15, gs.hold))
	assert_eq(gs.hold.count("queso_algas"), 10, "solo las 10 que había")
	assert_eq(gs.credits, 10000 - 288 * 10)
	assert_false(gs.buy("queso_algas", 1, gs.hold), "agotada")
	_cleanup(gs)


func test_quality_sells_for_more():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.station_id = "ojo_de_ambar"
	gs.hold.add("pan_estelar#2", 1)
	gs.hold.add("pan_estelar#1", 1)
	assert_eq(gs.sell("pan_estelar#2", 1, gs.hold), 165)
	gs.market.stations = {}
	assert_eq(gs.sell("pan_estelar#1", 1, gs.hold), 138)
	assert_eq(gs.unit_price("pan_estelar#2", gs.hold), roundi(110 * 0.97 * 1.5))
	_cleanup(gs)


func test_freshness_curve():
	var gs := _gs()
	gs.hold.add("baya_escarcha", 1, 1.0)
	gs.hold.add("trigo_solar", 1, 1.0)
	gs.hold.add("helecho_plasma", 1)
	for case in [[3, 1.0], [4, 0.9], [9, 0.4], [20, 0.4]]:
		gs.clock.day = case[0]
		assert_true(absf(gs.freshness("baya_escarcha", gs.hold) - case[1]) < 0.001, "día %d" % case[0])
		assert_eq(gs.freshness("trigo_solar", gs.hold), 1.0, "el trigo no caduca")
		assert_eq(gs.freshness("helecho_plasma", gs.hold), 1.0, "sin fecha de cosecha (partida vieja)")
	assert_eq(gs.freshness_text("baya_escarcha", gs.hold), "pasado: −60 %")
	assert_eq(gs.freshness_text("trigo_solar", gs.hold), "")
	_cleanup(gs)


func test_stale_sells_for_less():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.station_id = "ojo_de_ambar"
	gs.hold.add("baya_escarcha", 1, 1.0)
	gs.clock.day = 8
	assert_eq(gs.unit_price("baya_escarcha", gs.hold), 14)
	assert_eq(gs.sell("baya_escarcha", 1, gs.hold), 14)
	# La calidad y la frescura se multiplican.
	gs.market.stations = {}
	gs.hold.add("baya_escarcha#2", 1, 1.0)
	assert_eq(gs.sell("baya_escarcha#2", 1, gs.hold), 21)
	_cleanup(gs)


func test_harvest_day_travels_with_the_goods():
	var gs := _gs()
	gs.backpack.add("semilla_baya", 1)
	gs.farm.till(0)
	gs.farm.plant(0, "semilla_baya", gs.backpack)
	for d in 4:
		gs.farm.water(0)
		gs.sleep()
	assert_eq(gs.clock.day, 5)
	gs.farm.harvest(0, gs.backpack, gs.clock.day)
	assert_eq(gs.backpack.born_of("baya_escarcha"), 5.0)
	gs.backpack.move("baya_escarcha", 3, gs.storage)
	assert_eq(gs.storage.born_of("baya_escarcha"), 5.0)
	var gs2 := _gs()
	gs2.load_dict(JSON.parse_string(JSON.stringify(gs.to_dict())))
	assert_eq(gs2.storage.born_of("baya_escarcha"), 5.0)
	_cleanup(gs)
	_cleanup(gs2)


func test_factory_uses_best_ingredients_and_takes_lowest_quality():
	var gs := _gs()
	gs.storage.add("trigo_solar#2", 2)
	gs.storage.add("trigo_solar", 2)
	assert_eq(gs.max_batches("pan"), 2, "cuenta todas las calidades")
	assert_true(gs.start_factory("pan", 1))
	assert_eq(gs.storage.count("trigo_solar#2"), 0, "gasta primero los mejores")
	assert_eq(gs.storage.count("trigo_solar"), 2)
	gs.factory.advance(60.0)
	assert_true(gs.collect_factory())
	assert_eq(gs.storage.count("pan_estelar#2"), 1)
	# Dos tandas mezclando calidades: sale la más baja.
	gs.storage.add("trigo_solar#1", 2)
	assert_true(gs.start_factory("pan", 2))
	gs.factory.advance(120.0)
	gs.collect_factory()
	assert_eq(gs.storage.count("pan_estelar"), 2)
	_cleanup(gs)


func test_factory_modes_from_game_state():
	var gs := _gs()
	gs.storage.add("trigo_solar", 2)
	assert_true(gs.start_factory("pan", 1, "cuidadoso"))
	assert_eq(gs.factory.minutes_left, 120.0)
	gs.factory.advance(120.0)
	gs.collect_factory()
	assert_eq(gs.storage.count("pan_estelar#1"), 1)
	# Los minerales no tienen calidad: la aleación sale normal, o buena en modo cuidadoso.
	gs.storage.add("titanio", 2)
	gs.storage.add("hierro", 1)
	assert_true(gs.start_factory("aleacion", 1, "cuidadoso"))
	gs.factory.advance(240.0)
	gs.collect_factory()
	assert_eq(gs.storage.count("aleacion_titanio#1"), 1)
	_cleanup(gs)


func test_take_from_base_is_all_or_nothing_and_reports_quality():
	var gs := _gs()
	gs.backpack.add("trigo_solar#1", 1)
	gs.storage.add("trigo_solar#2", 1)
	assert_eq(gs.take_quality({"trigo_solar": 3}), -1, "no hay bastante")
	assert_eq(gs.backpack.count("trigo_solar#1"), 1)
	assert_eq(gs.take_quality({"trigo_solar": 2}), 1, "la más baja usada")
	assert_eq(gs.backpack.total() + gs.storage.count("trigo_solar#2"), 0)
	gs.storage.add("hierro", 3)
	assert_eq(gs.take_quality({"hierro": 3}), 0, "solo minerales")
	_cleanup(gs)


# ---------------------------------------------------------------- Acciones en bloque y «listo»

func _plant_all(gs: Node, n: int) -> void:
	gs.backpack.add("semilla_brote", n)
	for i in n:
		gs.farm.till(i)
		gs.farm.plant(i, "semilla_brote", gs.backpack)


func test_bulk_harvest_and_ready_text():
	var gs := _gs()
	assert_eq(gs.ready_text(), "")
	_plant_all(gs, 6)
	gs.farm.advance_day()
	gs.farm.advance_day()
	assert_eq(gs.ready_text(), "Listo: 6 parcelas")
	gs.storage.add("hierro", 3)
	gs.start_factory("placas")
	gs.factory.advance(60.0)
	assert_eq(gs.ready_text(), "Listo: 6 parcelas · fábrica")
	assert_eq(gs.bulk_farm("hoe", ""), "Cosechadas 6 parcelas")
	assert_eq(gs.backpack.count("brote_estelar"), 12, "sin regar: 2 por parcela")
	assert_eq(gs.ready_text(), "Listo: fábrica")
	_cleanup(gs)


func test_bulk_harvest_stops_when_backpack_is_full():
	var gs := _gs()
	_plant_all(gs, 6)
	gs.farm.advance_day()
	gs.farm.advance_day()
	gs.backpack.clear()
	gs.backpack.capacity = 5
	assert_eq(gs.bulk_farm("water", ""), "Cosechadas 2 parcelas · 4 no caben en la mochila")
	assert_eq(gs.farm.ready_count(), 4)
	gs.backpack.capacity = 1
	gs.backpack.clear()
	gs.backpack.add("hierro", 1)
	assert_eq(gs.bulk_farm("water", ""), "La mochila está llena")
	_cleanup(gs)


func test_bulk_tools():
	var gs := _gs()
	assert_eq(gs.bulk_farm("hoe", ""), "Labradas 6 parcelas")
	assert_eq(gs.bulk_farm("hoe", ""), "Nada que hacer con la azada")
	gs.backpack.add("semilla_brote", 3)
	assert_eq(gs.bulk_farm("seed", "semilla_brote"), "Plantadas 3 parcelas")
	assert_eq(gs.bulk_farm("seed", ""), "No llevas semillas en la mochila")
	assert_eq(gs.bulk_farm("water", ""), "Regadas 3 parcelas")
	assert_eq(gs.bulk_farm("water", ""), "Nada que hacer con la regadera")
	gs.backpack.add("abono", 2)
	assert_eq(gs.bulk_farm("fertilizer", ""), "Abonadas 2 parcelas")
	assert_eq(gs.bulk_farm("fertilizer", ""), "No llevas abono en la mochila")
	gs.backpack.add("semilla_brote", 1)
	assert_eq(gs.bulk_farm("seed", "semilla_brote"), "Plantada 1 parcela")
	_cleanup(gs)


# ---------------------------------------------------------------- Arreglos de la revisión final (parte 2)

func test_cells_and_fertilizer_never_carry_quality():
	var gs := _gs()
	gs.storage.add("helecho_plasma#2", 3)
	gs.storage.add("cristal", 1)
	assert_true(gs.start_factory("celulas", 1, "cuidadoso"))
	gs.factory.advance(10000.0)
	gs.collect_factory()
	assert_eq(gs.storage.count("celula_energia"), 1, "una célula es una célula: sirve para saltar")
	gs.storage.add("restos_cosecha", 3)
	gs.storage.add("hielo", 1)
	assert_true(gs.start_factory("abono", 1, "cuidadoso"))
	gs.factory.advance(10000.0)
	gs.collect_factory()
	assert_eq(gs.storage.count("abono"), 2)
	_cleanup(gs)


func test_upgrade_accepts_quality_materials():
	var gs := _gs()
	gs.credits = 3000
	gs.system_id = "yunque"
	gs.station_id = "taller_yunque"
	gs.hold.add("aleacion_titanio#1", 1)
	gs.hold.add("aleacion_titanio", 1)
	gs.hold.add("circuitos#1", 2)
	gs.hold.add("ambar_estelar", 1)
	assert_eq(gs.hold_count("aleacion_titanio"), 2)
	assert_eq(gs.buy_module("core_salto", "salto_2a"), "")
	assert_eq(gs.hold.total(), 0)
	_cleanup(gs)


func test_sell_then_buy_back_is_never_profitable():
	var gs := _gs()
	gs.market.variation_range = 0.0
	for case in [["granero_cuna", "pan_estelar"], ["taller_yunque", "aleacion_titanio"], ["granero_cuna", "calabaza_vacio"], ["puesto_calima", "cobre"]]:
		for n in [1, 10, 23, 40]:
			gs.market.stations = {}
			var st: StationData = gs.content.station(case[0])
			var got: int = gs.market.sell(st, case[1], n)
			var paid: int = gs.market.buy(st, case[1], n)
			assert_true(paid > got, "%s %s ×%d: cobras %d y recompras por %d" % [case[0], case[1], n, got, paid])
	_cleanup(gs)


func test_no_cell_arbitrage_during_energy_scarcity():
	var gs := _gs()
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.station_id = "ojo_de_ambar"
	gs.market.set_state("ojo_de_ambar", "escasez", "energia", 3)
	gs.credits = 5000
	assert_true(gs.buy_cells(5))
	var paid: int = 5000 - gs.credits
	var got: int = gs.sell("celula_energia", 5, gs.hold)
	assert_true(got < paid, "cobras %d y pagaste %d" % [got, paid])
	_cleanup(gs)


func test_losing_the_ship_forgets_bought_goods():
	var gs := _gs()
	gs.credits = 1000
	gs.system_id = "cuna_verde"
	gs.station_id = "granero_cuna"
	gs.buy("pan_estelar", 2, gs.hold)
	gs.ship_destroyed()
	assert_true(gs.bought.is_empty())
	_cleanup(gs)


func test_cells_cost_more_during_energy_scarcity():
	var gs := _gs()
	gs.market.variation_range = 0.0
	var ojo: StationData = gs.content.station("ojo_de_ambar")
	assert_eq(gs.cell_price(ojo), 225)
	gs.market.set_state("ojo_de_ambar", "escasez", "energia", 3)
	assert_eq(gs.cell_price(ojo), 276, "150 × 1,6 × 1,15: nunca más barata que lo que la estación paga")
	_cleanup(gs)


func test_night_report_lists_save_and_factory_product():
	var gs := _gs()
	gs.night_report.append("algo de ayer")
	gs.storage.add("helecho_plasma", 3)
	gs.storage.add("cristal", 1)
	gs.clock.minute_of_day = 1380.0
	assert_true(gs.factory.start("celulas", gs.storage))
	gs.sleep()
	assert_false("algo de ayer" in gs.night_report, "se vacía al dormir")
	assert_true("Partida guardada" in gs.night_report, str(gs.night_report))
	var product: String = gs.content.item("celula_energia").display_name
	var found := false
	for line in gs.night_report:
		if product in line:
			found = true
	assert_true(found, "falta el producto en %s" % [gs.night_report])
	_cleanup(gs)


func test_night_report_without_factory_has_only_save():
	var gs := _gs()
	gs.sleep()
	assert_eq(gs.night_report, ["Partida guardada"] as Array[String])
	_cleanup(gs)


func test_flash_message_shows_night_details():
	var tree := Engine.get_main_loop() as SceneTree
	var sm = tree.root.get_node("SceneManager")
	sm.flash_message("Buenas noches, Ana…\n\nDía 2", 0.05, ["Partida guardada", "La fábrica terminó: Pan ×2"], "luna")
	assert_eq(sm.message_title.text, "Buenas noches, Ana…")
	assert_eq(sm.message_subtitle.text, "Día 2")
	assert_true(sm.night_plate.visible)
	assert_true("Partida guardada" in sm.night_text(), sm.night_text())
	sm.flash_message("Caes rendido…", 0.05)
	assert_false(sm.night_plate.visible, "sin detalles no hay placa")
	await tree.create_timer(0.6).timeout


func test_new_game_uses_caza():
	var gs := _gs()
	assert_eq(gs.hold.capacity, 20)
	assert_eq(gs.max_hull, 100)
	assert_eq(gs.current_range(), 10.0)
	assert_eq(gs.ship.ship_id, "caza")
	_cleanup(gs)


func test_old_save_keeps_all_four_upgrades():
	var gs := _gs()
	var d: Dictionary = JSON.parse_string(JSON.stringify(gs.to_dict()))
	d.erase("ship")
	d.erase("stored_modules")
	d["version"] = 3
	d["upgrades"] = ["bodega_ampliada", "escudo_reforzado", "laser_minero_mk2", "motor_salto"]
	d["hull"] = 150
	var gs2 := _gs()
	gs2.load_dict(d)
	assert_eq(gs2.hold.capacity, 40)
	assert_eq(gs2.max_hull, 150)
	assert_eq(gs2.hull, 150)
	assert_eq(gs2.mining_power, 2.0)
	assert_eq(gs2.ship.jump_base(), 14.0)
	assert_true(gs2.ship.energy_used() <= gs2.ship.energy_total())
	_cleanup(gs)
	_cleanup(gs2)


func test_buy_module_reasons():
	var gs := _gs()
	gs.credits = 0
	var why: String = gs.buy_module("int_1", "escudo_1c")
	assert_true("créditos" in why, why)
	assert_eq(gs.ship.slots["int_1"], "")
	gs.credits = 5000
	assert_eq(gs.buy_module("int_1", "escudo_1c"), "")
	assert_eq(gs.credits, 5000 - gs.content.module("escudo_1c").price)
	assert_eq(gs.shield, gs.ship.shield_max())
	assert_eq(gs.shield, 30.0)
	_cleanup(gs)


func test_cannot_unmount_hold_with_cargo():
	var gs := _gs()
	gs.credits = 5000
	assert_eq(gs.buy_module("int_1", "bodega_3"), "")
	gs.hold.clear()
	gs.hold.add("hierro", 30)
	var why: String = gs.why_not_unmount("int_1")
	assert_true("carga" in why, why)
	assert_true(gs.unmount_module("int_1") != "")
	assert_eq(gs.hold.capacity, 40)
	assert_true("carga" in gs.why_not_buy("int_1", "bodega_1"), "cambiar por una bodega menor tampoco")
	_cleanup(gs)


func test_stored_and_sold():
	var gs := _gs()
	gs.credits = 5000
	assert_eq(gs.buy_module("int_1", "escudo_1c"), "")
	assert_eq(gs.unmount_module("int_1"), "")
	assert_eq(gs.stored_modules, ["escudo_1c"] as Array[String])
	assert_eq(gs.shield, 0.0)
	var before: int = gs.credits
	assert_eq(gs.sell_stored("escudo_1c"), roundi(gs.content.module("escudo_1c").price * 0.8))
	assert_eq(gs.credits, before + roundi(gs.content.module("escudo_1c").price * 0.8))
	assert_eq(gs.stored_modules.size(), 0)
	assert_eq(gs.mount_stored("int_1", "escudo_1c"), "No tienes ese módulo guardado")
	_cleanup(gs)


func test_save_round_trip_v4():
	var gs := _gs()
	gs.credits = 9000
	assert_eq(gs.buy_module("int_1", "escudo_1c"), "")
	assert_eq(gs.buy_module("int_1", "escudo_1b"), "")
	assert_eq(gs.stored_modules, ["escudo_1c"] as Array[String])
	var d: Dictionary = JSON.parse_string(JSON.stringify(gs.to_dict()))
	assert_eq(int(d["version"]), 4)
	var gs2 := _gs()
	gs2.load_dict(d)
	assert_eq(gs2.ship.to_dict(), gs.ship.to_dict())
	assert_eq(gs2.stored_modules, ["escudo_1c"] as Array[String])
	_cleanup(gs)
	_cleanup(gs2)
