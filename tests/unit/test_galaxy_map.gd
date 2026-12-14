extends "res://tests/test_case.gd"

const GalaxyMap := preload("res://scripts/ui/galaxy_map.gd")


func _fresh() -> void:
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false


func test_info_unvisited_is_basic():
	_fresh()
	var t: String = GalaxyMap.system_info("caldera")
	assert_true("2 planetas" in t, t)
	assert_true("volcánico" in t, t)
	assert_true("cristal" in t, t)
	assert_true("Prospectores Libres" in t, t)
	assert_false("Puesto Calima" in t, "el nombre de la estación no se sabe hasta llegar")
	assert_true("Sin visitar" in t)


func test_info_visited_is_full():
	_fresh()
	GameState.visited.append("caldera")
	var t: String = GalaxyMap.system_info("caldera")
	assert_true("Puesto Calima" in t, t)
	assert_true("Semilla de raíz de magma" in t, t)


func test_red_warning():
	_fresh()
	GameState.system_id = "escarcha"
	GameState.hold.clear()
	GameState.hold.add("celula_energia", 2)
	assert_true(GalaxyMap.jump_warning("relicario") != "")
	GameState.hold.add("celula_energia", 2)
	assert_eq(GalaxyMap.jump_warning("relicario"), "")
	assert_eq(GalaxyMap.jump_warning("brasa"), "", "Brasa vende células")


func test_jump_button_text():
	_fresh()
	assert_eq(GalaxyMap.jump_label("cuna_verde"), "Saltar (2 células) · no tienes células suficientes")
	GameState.hold.add("celula_energia", 2)
	assert_eq(GalaxyMap.jump_label("cuna_verde"), "Saltar (2 células)")
	assert_eq(GalaxyMap.jump_label("caldera"), "Fuera de alcance")
	assert_eq(GalaxyMap.jump_label("brasa"), "Estás aquí")


func test_info_lists_belt_minerals():
	_fresh()
	var t: String = GalaxyMap.system_info("yunque")
	assert_true("cobre" in t and "titanio" in t, t)
	assert_false("hierro" in t, t)


func test_known_market_shows_on_map():
	_fresh()
	GameState.visited.append("yunque")
	assert_false("compra caro" in GalaxyMap.system_info("yunque"))
	GameState.market.set_state("taller_yunque", "escasez", "comida", 3)
	GameState.learn_station("taller_yunque")
	var t: String = GalaxyMap.system_info("yunque")
	assert_true("compra caro: comida" in t, t)
	assert_true("vende barato: piezas" in t, t)
	assert_true("Escasez de comida" in t, t)
	assert_true("visto el día 1" in t, t)


func test_rumors_reveal_unvisited_station_market():
	_fresh()
	GameState.learn_station("puesto_calima")
	var t: String = GalaxyMap.system_info("caldera")
	assert_true("Sin visitar" in t)
	assert_true("compra caro: comida" in t, t)
