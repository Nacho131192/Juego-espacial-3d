extends "res://tests/test_case.gd"

const StationScene := preload("res://scenes/station/station.tscn")


func _open(system: String, station: String, credits: int) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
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
	assert_eq(GameState.credits, 350)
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
