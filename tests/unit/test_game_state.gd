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


func test_buy_upgrade_hold():
	var gs := _gs()
	gs.credits = 1500
	assert_true(gs.buy_upgrade("bodega_ampliada"))
	assert_eq(gs.hold.capacity, 40)
	assert_eq(gs.credits, 0)
	assert_false(gs.buy_upgrade("bodega_ampliada"))
	_cleanup(gs)


func test_buy_upgrade_hull():
	var gs := _gs()
	gs.credits = 5000
	assert_true(gs.buy_upgrade("escudo_reforzado"))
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
	gs.upgrades.append("laser_minero_mk2")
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
	assert_true("laser_minero_mk2" in other.upgrades)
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
	assert_eq(gs.cell_price(gs.content.station("ojo_de_ambar")), 390)
	assert_eq(gs.cell_price(gs.content.station("bastion_ceniza")), 650)
	gs.station_id = "ojo_de_ambar"
	gs.credits = 1000
	assert_true(gs.buy_cells(2))
	assert_eq(gs.credits, 220)
	assert_eq(gs.cells(), 2)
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
	assert_eq(int(d.version), 2)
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
