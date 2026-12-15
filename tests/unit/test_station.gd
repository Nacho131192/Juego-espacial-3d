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
	assert_true("Célula de energía" in _labels(s.buy_list), "fila de células")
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
	assert_true(s.debt_plate.visible, "la deuda sale en su placa")
	assert_true("25" in s.debt_label.text, s.debt_label.text)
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
	for c in box.find_children("*", "Label", true, false):
		out += (c as Label).text + "\n"
	return out


func test_engine_upgrade_only_at_industrial_stations():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("yunque", "taller_yunque", 5000)
	await tree.process_frame
	s.outfitting.select_slot("core_salto")
	assert_true("salto_2a" in _offer_ids(s), str(_offer_ids(s)))
	s.outfitting.select_slot("int_1")
	assert_true("bodega_3" in _offer_ids(s), str(_offer_ids(s)))
	s.free()
	var s2 := _open("brasa", "ojo_de_ambar", 5000)
	await tree.process_frame
	s2.outfitting.select_slot("core_salto")
	assert_false("salto_2a" in _offer_ids(s2))
	s2.free()


func _offer_ids(s: Node) -> Array:
	var out := []
	for r: Dictionary in s.outfitting.offer_rows():
		out.append(r.id)
	return out


func test_taller_lists_slots():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	await tree.process_frame
	s.show_tab(2)
	assert_true(s.outfitting is Outfitting)
	assert_eq(s.outfitting.slot_buttons().size(), 8)
	var text := _labels(s.outfitting)
	for caption in ["HERRAMIENTAS", "BÁSICOS", "INTERNOS"]:
		assert_true(caption in text, caption)
	s.free()


func test_compare_hold():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	await tree.process_frame
	s.outfitting.select_slot("int_1")
	var lines: Array[String] = s.outfitting.compare_text("bodega_2")
	assert_true("Bodega 20 → 30" in lines, str(lines))
	s.free()


func test_disabled_offer_says_why():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	await tree.process_frame
	s.outfitting.select_slot("int_1")
	var rows: Array[Dictionary] = s.outfitting.offer_rows()
	assert_true(rows.size() > 0)
	var text := _labels(s.outfitting)
	for r in rows:
		assert_true(str(r.why) != "", "sin motivo: %s" % r.id)
		assert_true(str(r.why) in text, str(r.why))
	s.free()


func test_buy_from_screen():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 5000)
	await tree.process_frame
	s.outfitting.select_slot("int_1")
	var b: Button = s.outfitting.buy_button("escudo_1c")
	assert_true(b != null and not b.disabled)
	b.pressed.emit()
	assert_eq(GameState.ship.module_at("int_1").id, "escudo_1c")
	assert_eq(GameState.ship.shield_max(), 30.0)
	s.free()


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
	assert_false(s.ledger_plate.visible, "sin ventas no hay libro")
	s._sell("hierro", 5)
	await tree.process_frame
	assert_true(s.ledger_plate.visible)
	var cells := _labels(s.ledger_table).split("\n")
	var i := cells.find("Minería")
	assert_true(i >= 0, "falta la fila de minería: %s" % [cells])
	assert_true(int(cells[i + 1].replace(".", "")) > 0, "lo de hoy va en la columna Hoy: %s" % [cells])
	assert_eq(cells[i + 2], "0")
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


func test_header_has_four_chips() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 3249)
	await tree.process_frame
	assert_eq(s.header_chips.get_child_count(), 4)
	var text := _labels(s.header_chips)
	for t in ["CRÉDITOS", "3.249", "BODEGA", "CÉLULAS", "DÍA 1"]:
		assert_true(t in text, "falta %s en %s" % [t, text])
	s.free()


func test_market_state_in_orange_plate() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("yunque", "taller_yunque", 500)
	GameState.market.set_state("taller_yunque", "escasez", "comida", 3)
	s._refresh()
	await tree.process_frame
	assert_true(s.state_plate.visible)
	var st := s.state_plate.get_theme_stylebox("panel") as StyleBoxFlat
	assert_eq(st.border_color, UiStyle.ORANGE)
	assert_eq(st.border_width_left, 3)
	assert_true("3 días" in s.state_label.text, s.state_label.text)
	s.free()


func test_ledger_is_a_three_column_table() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	GameState.hold.add("hierro", 5)
	s._sell("hierro", 5)
	await tree.process_frame
	assert_eq(s.ledger_table.columns, 3)
	var heads: Array[String] = []
	for i in 3:
		heads.append((s.ledger_table.get_child(i) as Label).text)
	assert_eq(heads, ["Actividad", "Hoy", "Ayer"] as Array[String])
	s.free()


func test_debt_plate_only_with_debt() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	GameState.debt = 0
	s._refresh()
	await tree.process_frame
	assert_false(s.debt_plate.visible)
	GameState.debt = 120
	s._refresh()
	await tree.process_frame
	assert_true(s.debt_plate.visible)
	assert_true("Te quedan 120 cr" in s.debt_label.text, s.debt_label.text)
	GameState.debt = 0
	s.free()


func test_tabs_switch_content() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open("brasa", "ojo_de_ambar", 0)
	await tree.process_frame
	s.show_tab(1)
	assert_true(s.buy_list.is_visible_in_tree())
	assert_false(s.sell_list.is_visible_in_tree())
	s.show_tab(2)
	assert_true(s.outfitting.is_visible_in_tree())
	s.free()


func test_pages_do_not_run_into_the_bottom_row() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1152, 648)
	var s := _open("brasa", "ojo_de_ambar", 50)
	GameState.debt = 120
	GameState.hull = 20
	s._refresh()
	for tab in 3:
		s.show_tab(tab)
		await tree.process_frame
		await tree.process_frame
		var page: Control = s._pages[tab]
		var bottom: float = s.undock_button.get_global_rect().position.y
		assert_true(page.get_global_rect().end.y <= bottom + 0.5,
			"pestaña %d termina en %s y la fila de abajo empieza en %s" % [tab, page.get_global_rect().end.y, bottom])
	GameState.debt = 0
	s.free()
	tree.root.size = old_size
