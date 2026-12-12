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
	# Día 3: cosechar y vender.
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
