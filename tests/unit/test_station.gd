extends "res://tests/test_case.gd"

const StationScene := preload("res://scenes/station/station.tscn")


func _open(system: String, station: String, credits: int) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.market.stations = {}
	GameState.running = false
	GameState.system_id = system
	GameState.station_id = station
	GameState.credits = credits
	var s = StationScene.instantiate()
	tree.root.add_child(s)
	return s


func test_station_name_and_cells_in_ceniza():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("ceniza", "bastion_ceniza", 1000)
	await tree.process_frame
	assert_true("Bastión Ceniza" in s.header.text, s.header.text)
	var found := false
	for row in s.buy_list.get_children():
		for c in row.get_children():
			if c is Label and "Célula de energía" in c.text:
				found = true
	assert_true(found, "fila de células")
	assert_true(GameState.buy_cells(1))
	assert_eq(GameState.credits, 625)
	assert_eq(GameState.cells(), 1)
	s.free()


func test_no_cells_where_not_sold():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("cuna_verde", "granero_cuna", 1000)
	await tree.process_frame
	assert_true("Granero Cuna Verde" in s.header.text)
	assert_false(GameState.buy_cells(1))
	s.free()


func test_old_save_docked_means_ojo_de_ambar():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.debt = 0
	var s := _open("brasa", "", 500)
	GameState.debt = 25
	await tree.process_frame
	assert_eq(GameState.station_id, "ojo_de_ambar")
	assert_true("Ojo de Ámbar" in s.header.text)
	assert_true("DEUDA 25" in s.header.text, s.header.text)
	s.free()


func test_sale_message_mentions_debt():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	GameState.debt = 30
	GameState.hold.add("hierro", 10)
	await tree.process_frame
	s._sell("hierro", 10)
	assert_true("deuda" in s.info.text, s.info.text)
	var paid := 30 - GameState.debt
	assert_true(str(paid) in s.info.text, s.info.text)
	GameState.debt = 0
	GameState.hold.add("hierro", 1)
	s._sell("hierro", 1)
	assert_false("deuda" in s.info.text, s.info.text)
	s.free()


func _labels(box: Node) -> String:
	var out := ""
	for row in box.get_children():
		if row is Label:
			out += row.text + "\n"
		for c in row.get_children():
			if c is Label:
				out += c.text + "\n"
	return out


func test_engine_upgrade_only_at_industrial_stations():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("yunque", "taller_yunque", 5000)
	await tree.process_frame
	var text := _labels(s.upgrade_list)
	assert_true("Motor de salto mejorado" in text, text)
	assert_true("2× Aleación de titanio" in text, text)
	assert_true("Bodega ampliada" in text)
	s.free()
	var s2 := _open("brasa", "ojo_de_ambar", 5000)
	await tree.process_frame
	assert_false("Motor de salto mejorado" in _labels(s2.upgrade_list))
	s2.free()


func test_buy_list_shows_station_goods():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("cuna_verde", "granero_cuna", 500)
	await tree.process_frame
	var text := _labels(s.buy_list)
	assert_true("Semilla de trigo solar" in text, text)
	assert_true("Queso de algas" in text, text)
	assert_true("Pan estelar" in text, text)
	assert_false("Semilla de brote estelar" in text, text)
	assert_false("Célula de energía" in text, text)
	s.free()


func test_state_banner_and_trend_arrows():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("yunque", "taller_yunque", 500)
	GameState.market.variation_range = 0.0
	GameState.market.stations = {}
	GameState.market.set_state("taller_yunque", "escasez", "comida", 3)
	GameState.hold.clear()
	GameState.hold.add("hierro", 12)
	s._refresh()
	await tree.process_frame
	assert_true("Escasez de comida" in s.state_label.text, s.state_label.text)
	assert_true("＝" in _labels(s.sell_list), _labels(s.sell_list))
	s._sell("hierro", 6)
	await tree.process_frame
	assert_true("▼" in _labels(s.sell_list), _labels(s.sell_list))
	s.free()


func test_station_shows_ledger():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	GameState.hold.add("hierro", 5)
	await tree.process_frame
	assert_eq(s.ledger_label.text, "")
	s._sell("hierro", 5)
	await tree.process_frame
	assert_true("Minería" in s.ledger_label.text, s.ledger_label.text)
	assert_true("Día 1" in s.ledger_label.text)
	s.free()


func test_exclusive_shows_stock_and_sold_out():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("cuna_verde", "granero_cuna", 10000)
	GameState.hold.capacity = 40
	s._refresh()
	await tree.process_frame
	assert_true("quedan 10" in _labels(s.buy_list), _labels(s.buy_list))
	s._buy("queso_algas", 10)
	await tree.process_frame
	var text := _labels(s.buy_list)
	assert_true("agotado hoy" in text, text)
	assert_false("-1 cr" in text, text)
	s.free()
