extends "res://tests/test_case.gd"


func test_ramp_and_overcharge():
	assert_eq(Supercruise.speed_after(0.0, 2.0, false), 1000.0)
	assert_eq(Supercruise.speed_after(1900.0, 1.0, false), 2000.0)
	assert_eq(Supercruise.speed_after(2000.0, 4.0, true), 4000.0)
	assert_eq(Supercruise.speed_after(4000.0, 1.0, false), 2000.0, "sin sobrecarga vuelve al máximo normal")


func test_engage_and_drop():
	assert_false(Supercruise.can_engage(Vector3.ZERO, Vector3(0, 0, -1500)))
	assert_true(Supercruise.can_engage(Vector3.ZERO, Vector3(0, 0, -2500)))
	assert_true(Supercruise.should_drop(Vector3(0, 0, -9100), Vector3(0, 0, -10000), []))
	assert_false(Supercruise.should_drop(Vector3(0, 0, -8000), Vector3(0, 0, -10000), []))
	assert_true(Supercruise.should_drop(Vector3.ZERO, Vector3(0, 0, -10000), [Vector3(0, 0, -900)]))


func test_eta():
	assert_eq(Supercruise.eta(Vector3.ZERO, Vector3(0, 0, -20000), 2000.0), 10.0)
	assert_eq(Supercruise.eta(Vector3.ZERO, Vector3(0, 0, -20000), 0.0), INF)


func test_controls_exist():
	for a in ["supercrucero", "panel_sistema", "mapa_galactico"]:
		assert_true(InputMap.has_action(a), a)
	var help := preload("res://scripts/ui/controls_help.gd")
	var actions := []
	for e in help.ENTRIES["space"]:
		actions.append_array(e.get("actions", []))
	for a in ["supercrucero", "panel_sistema", "mapa_galactico"]:
		assert_true(a in actions, "menú H: " + a)


func _open_cuna() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.system_id = "cuna_verde"
	GameState.arrival = "jump"
	var s = load("res://scenes/space/system.tscn").instantiate()
	tree.root.add_child(s)
	return s


func _dest(s: Node, label: String) -> Node3D:
	for d in s.get_tree().get_nodes_in_group("destinations"):
		if str(d.get("label")) == label:
			return d
	return null


func test_cruise_to_planet_and_drop():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	assert_eq(s.toggle_supercruise(), "Elige un destino en el panel (N)")
	var brote := _dest(s, "Brote")
	s.select_target(brote)
	assert_eq(s.toggle_supercruise(), "")
	assert_true(s.supercruising)
	var start: float = s.player.global_position.distance_to(brote.global_position)
	for i in 600:
		s.supercruise_step(0.05, false)
		if not s.supercruising:
			break
	assert_false(s.supercruising, "se corta al llegar")
	var d: float = s.player.global_position.distance_to(brote.global_position)
	assert_true(d < start)
	assert_true(d >= brote.radius + 900.0 and d <= brote.radius + 1100.0, str(d))
	assert_eq(s.player.overheat, 0.0)
	assert_true(s.player.controls_enabled)
	s.free()
	await tree.process_frame


func test_overcharge_overheats():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	s.select_target(_dest(s, "Brote"))
	s.toggle_supercruise()
	s.supercruise_step(0.5, true)
	assert_true(s.hud_supercruise_text().begins_with("SUPERCRUCERO"), s.hud_supercruise_text())
	s.toggle_supercruise()
	assert_false(s.supercruising)
	assert_eq(s.player.overheat, Supercruise.OVERHEAT_SECONDS)
	assert_true("SOBRECALENTADO" in s.hud_supercruise_text())
	s.free()
	await tree.process_frame


func test_too_close_to_engage():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	var cuna := _dest(s, "Cuna")
	s.player.global_position = cuna.global_position + Vector3(0, 0, cuna.radius + 1500.0)
	s.select_target(cuna)
	assert_eq(s.toggle_supercruise(), "Demasiado cerca del destino")
	s.free()
	await tree.process_frame


func test_damage_drops_supercruise():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	s.select_target(_dest(s, "Brote"))
	s.toggle_supercruise()
	GameState.set_hull(GameState.hull - 5)
	assert_false(s.supercruising)
	s.free()
	await tree.process_frame


func test_system_panel_lists_destinations():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	var panel = s.open_system_panel()
	var text: String = panel.summary_text()
	assert_true("Cuna Verde" in text)
	assert_true("Granero Cuna Verde" in text)
	assert_true("Sin piratas" in text)
	assert_true("hierro" in text)
	assert_true(panel.destination_count() >= 4, str(panel.destination_count()))
	panel.choose(_dest(s, "Brote"))
	assert_eq(s.sc_target, _dest(s, "Brote"))
	s.free()
	await tree.process_frame


func test_supercruise_works_right_after_undocking():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["help_seen_space"] = true
	GameState.system_id = "cuna_verde"
	GameState.station_id = "granero_cuna"
	GameState.arrival = "station"
	var s = load("res://scenes/space/system.tscn").instantiate()
	tree.root.add_child(s)
	await tree.physics_frame
	s.select_target(_dest(s, "Brote"))
	assert_eq(s.toggle_supercruise(), "")
	s.supercruise_step(0.1, false)
	assert_true(s.supercruising, "no se corta por la estación de la que sales")
	s.free()
	await tree.process_frame


func test_sleep_and_pass_out_end_supercruise():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	s.select_target(_dest(s, "Brote"))
	s.toggle_supercruise()
	s._on_passed_out()
	assert_false(s.supercruising)
	s.select_target(_dest(s, "Brote"))
	s.toggle_supercruise()
	s.player.slot = s.player.sleep_slot()
	s._try_sleep()
	assert_false(s.supercruising)
	s.free()
	await tree.process_frame


func test_panel_blocks_ship_controls():
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	var p = s.open_system_panel()
	await tree.process_frame
	assert_false(s.player.controls_enabled, "con el panel abierto la nave no dispara ni gira")
	p.close()
	await tree.process_frame
	await tree.physics_frame
	assert_true(s.player.controls_enabled)
	var m = s.open_galaxy_map()
	await tree.process_frame
	assert_false(s.player.controls_enabled)
	m.close()
	s.free()
	await tree.process_frame


func test_system_panel_icons_per_destination_kind() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var s := _open_cuna()
	await tree.physics_frame
	var panel = s.open_system_panel()
	await tree.process_frame
	var icons: Array[String] = panel.destination_icons()
	assert_eq(icons.size(), panel.destination_count())
	for kind in ["estacion", "planeta", "cinturon", "estrella"]:
		assert_true(kind in icons, "falta el icono %s en %s" % [kind, icons])
	s.free()
	await tree.process_frame
