extends "res://tests/test_case.gd"
## Simula tres días del bucle completo: cultivar, minar, fabricar, vender, dormir y cargar.

const GameStateScript := preload("res://scripts/autoload/game_state.gd")
const SaveManagerScript := preload("res://scripts/autoload/save_manager.gd")
const TEST_PATH := "user://test_full_loop.json"


func _gs() -> Node:
	var gs = GameStateScript.new()
	gs._ready()
	var sm = SaveManagerScript.new()
	sm.path = TEST_PATH
	gs.save = sm
	return gs


func test_three_day_loop():
	var gs := _gs()
	gs.new_game("Test")
	# Día 1: sembrar 6 brotes.
	gs.storage.remove("semilla_brote", 6)
	gs.backpack.add("semilla_brote", 6)
	for i in 6:
		assert_true(gs.farm.till(i))
		assert_true(gs.farm.plant(i, "semilla_brote", gs.backpack))
		assert_true(gs.farm.water(i))
	# Minar (simulado), descargar y fabricar placas.
	gs.hold.add("hierro", 9)
	gs.hold.remove("hierro", 9)
	gs.storage.add("hierro", 9)
	assert_true(gs.start_factory("placas"))
	# Se acaba el día sin dormir: desmayo → día 2.
	gs.tick(900.0)
	assert_eq(gs.clock.day, 2)
	assert_eq(gs.credits, 475)
	# Día 2: regar, recoger placas y dormir.
	for i in 6:
		gs.farm.water(i)
	assert_true(gs.collect_factory())
	assert_eq(gs.storage.count("placa_metal"), 1)
	gs.sleep()
	assert_eq(gs.clock.day, 3)
	# Día 3: cosechar y vender (6 cosechas de 3 unidades más los restos).
	gs.hold.capacity = 40
	for i in 6:
		assert_eq(gs.farm.harvest(i, gs.hold), "brote_estelar")
	var before: int = gs.credits
	assert_true(gs.sell("brote_estelar", 6, gs.hold) > 0)
	assert_true(gs.credits > before)
	var credits: int = gs.credits
	gs.sleep()
	# Cargar la partida en un estado nuevo.
	var loaded := _gs()
	loaded.load_dict(loaded.save.load_game())
	assert_eq(loaded.clock.day, 4)
	assert_eq(loaded.credits, credits)
	assert_eq(loaded.storage.count("placa_metal"), 1)
	assert_eq(loaded.storage.count("semilla_brote"), 4)
	assert_eq(loaded.farm.plots[0].state, Farm.PlotState.TILLED)
	DirAccess.remove_absolute(TEST_PATH)
	gs.save.free()
	gs.free()
	loaded.save.free()
	loaded.free()


func test_trip_to_cuna_verde_and_back():
	var gs := _gs()
	gs.new_game("Viajero")
	gs.hold.clear()
	gs.market.stations = {}
	gs.station_id = "ojo_de_ambar"
	assert_false(gs.buy_cells(3), "con 500 créditos no llega para 3 células")
	assert_true(gs.buy_cells(2))
	assert_eq(gs.credits, 50)
	assert_true(gs.jump("cuna_verde"))
	assert_eq(gs.cells(), 0)
	assert_eq(gs.add_recharge(240.0), 2)
	assert_true(gs.jump("brasa"))
	assert_eq(gs.cells(), 0)
	gs.location = "space"
	gs.ship_position = Vector3(10, 20, 30)
	gs.sleep()
	var data: Dictionary = gs.save.load_game()
	var gs2 := _gs()
	gs2.load_dict(data)
	assert_eq(gs2.system_id, "brasa")
	assert_eq(gs2.cells(), 0)
	assert_eq(gs2.visited, ["brasa", "cuna_verde"])
	assert_eq(gs2.clock.day, 2)
	assert_eq(gs2.ship_position, Vector3(10, 20, 30))
	DirAccess.remove_absolute(TEST_PATH)
	gs.save.free()
	gs.free()
	gs2.save.free()
	gs2.free()


func test_part2_route_seed_to_scarcity_sale():
	var gs := _gs()
	gs.new_game("Granjero")
	gs.market.stations = {}
	assert_eq(gs.cells(), 2)
	# 1. A Cuna Verde a por semilla de trigo; se vuelve recargando en su estrella.
	assert_true(gs.jump("cuna_verde"))
	gs.station_id = "granero_cuna"
	assert_true(gs.buy("semilla_trigo", 3, gs.hold))
	assert_eq(gs.credits, 500 - 105)
	assert_eq(gs.add_recharge(240.0), 2)
	assert_true(gs.jump("brasa"))
	# 2. Plantar, abonar y regar los 3 días: trigo excelente.
	gs.hold.move("semilla_trigo", 3, gs.backpack)
	gs.backpack.add("abono", 3)
	for i in 3:
		assert_true(gs.farm.till(i))
		assert_true(gs.farm.plant(i, "semilla_trigo", gs.backpack))
		assert_true(gs.farm.fertilize(i, gs.backpack))
	for d in 3:
		for i in 3:
			gs.farm.water(i)
		gs.sleep()
	assert_eq(gs.clock.day, 4)
	assert_eq(gs.bulk_farm("hoe", ""), "Cosechadas 3 parcelas")
	assert_eq(gs.backpack.count("trigo_solar#2"), 9)
	assert_eq(gs.backpack.count("restos_cosecha"), 3)
	# 3. Pan en modo normal: sale excelente.
	assert_true(gs.start_factory("pan", 4))
	gs.factory.advance(240.0)
	assert_true(gs.collect_factory())
	assert_eq(gs.storage.count("pan_estelar#2"), 4)
	# 4. A Yunque, donde hay escasez de comida.
	gs.storage.move("pan_estelar#2", 4, gs.hold)
	gs.hold.add("celula_energia", 2)
	assert_true(gs.jump("yunque"))
	gs.station_id = "taller_yunque"
	gs.market.variation_range = 0.0
	gs.market.stations = {}
	gs.market.set_state("taller_yunque", "escasez", "comida", 3)
	gs.learn_station("taller_yunque")
	assert_eq(gs.unit_price("pan_estelar#2", gs.hold), 370)
	var earned: int = gs.sell("pan_estelar#2", 4, gs.hold)
	assert_true(earned > 370 * 3 and earned < 370 * 4, str(earned))
	assert_eq(gs.ledger[4].granja, earned)
	# 5. Dormir, cargar y comprobar que todo se recuerda.
	gs.location = "space"
	gs.sleep()
	var gs2 := _gs()
	gs2.load_dict(gs.save.load_game())
	assert_eq(gs2.system_id, "yunque")
	assert_eq(gs2.ledger[4].granja, earned)
	assert_eq(gs2.known["taller_yunque"].state, "Escasez de comida: paga más")
	assert_eq(gs2.market.state_of("taller_yunque").kind, "escasez")
	assert_eq(int(gs2.market.state_of("taller_yunque").days_left), 2)
	DirAccess.remove_absolute(TEST_PATH)
	gs.save.free()
	gs.free()
	gs2.save.free()
	gs2.free()
