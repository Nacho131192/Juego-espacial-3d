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


func _open_map() -> Control:
	var tree := Engine.get_main_loop() as SceneTree
	var m: Control = GalaxyMap.new()
	tree.root.add_child(m)
	await tree.process_frame
	return m


func test_map_draws_with_new_look() -> void:
	_fresh()
	var tree := Engine.get_main_loop() as SceneTree
	var m = await _open_map()
	assert_true("Mapa galáctico" in m.title_label.text, m.title_label.text)
	assert_eq(GalaxyMap.MAP_BG, Color("#0B0F1A"))
	m.select("cuna_verde")
	m._canvas.queue_redraw()
	await tree.process_frame
	assert_true("Alcance" in m.range_chip_text(), m.range_chip_text())
	m.free()


func test_red_warning_in_its_own_plate() -> void:
	_fresh()
	GameState.system_id = "escarcha"
	GameState.hold.clear()
	GameState.hold.add("celula_energia", 2)
	var m = await _open_map()
	m.select("relicario")
	assert_true(m.warning_plate.visible, "el aviso rojo tiene placa")
	assert_true(m.warning_plate.is_ancestor_of(m._warning))
	m.select("escarcha")
	assert_false(m.warning_plate.visible)
	m.free()


func test_route_hint_when_out_of_range() -> void:
	_fresh()
	GameState.hold.add("celula_energia", 2)
	assert_eq(GalaxyMap.route_hint("cuna_verde"), "", "a un salto no hace falta ruta")
	var hint: String = GalaxyMap.route_hint("caldera")
	assert_true(hint.begins_with("Fuera de alcance en un salto: ve por "), hint)


func test_map_fits_on_a_small_screen_for_every_system() -> void:
	_fresh()
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1152, 648)
	var m = await _open_map()
	var screen := Rect2(Vector2.ZERO, Vector2(1152, 648))
	for id: String in GameState.content.systems:
		m.select(id)
		await tree.process_frame
		await tree.process_frame
		assert_true(screen.encloses(m.panel.get_global_rect()), "%s: mapa %s" % [id, m.panel.get_global_rect()])
	m.free()
	tree.root.size = old_size
