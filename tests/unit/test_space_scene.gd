extends "res://tests/test_case.gd"

const SpaceScene := preload("res://scenes/space/space.tscn")


func test_space_scene_layout():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.arrival = ""
	GameState.location = "space"
	GameState.ship_position = Vector3(0, 300, 0)
	GameState.flags["help_seen_space"] = true
	var space = SpaceScene.instantiate()
	tree.root.add_child(space)
	await tree.physics_frame
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("dock_zones").size(), 2)
	assert_eq(tree.get_nodes_in_group("enemies").size(), 4)
	assert_eq(space.station_zone.station_id, "ojo_de_ambar")
	await tree.process_frame
	assert_eq(space.hud.cells_label.text, "0")
	assert_eq(space.hud.system_label.text, "Brasa")
	assert_false(space.hud.debt_label.get_parent().visible, "sin deuda no se ve")
	assert_eq(space.hud.ready_label.text, "")
	GameState.storage.add("hierro", 3)
	GameState.start_factory("placas")
	GameState.factory.advance(60.0)
	await tree.process_frame
	assert_eq(space.hud.ready_label.text, "EN TU BASE · Listo: fábrica")
	assert_eq(tree.get_nodes_in_group("asteroids").size(), 160)
	assert_eq(space.spawn_point().origin, Vector3(0, 300, 0))
	assert_true(space.player.global_position.distance_to(Vector3(0, 300, 0)) < 5.0)
	GameState.arrival = "base"
	assert_true(space.spawn_point().origin.distance_to(Vector3(0, 140, 0)) < 1.0)
	# Al desatracar, la nave mira lejos de la estación.
	GameState.arrival = "station"
	var t: Transform3D = space.spawn_point()
	var to_station: Vector3 = space.station_zone.global_position - t.origin
	assert_true((-t.basis.z).dot(to_station) < 0.0, "la nave mira hacia la estación")
	GameState.arrival = ""
	# Al desmayarse en vuelo, la nave se detiene.
	space.player.speed = 50.0
	space.player.throttle = 50.0
	space._stop_ship()
	assert_eq(space.player.speed, 0.0)
	assert_eq(space.player.throttle, 0.0)
	space.free()
	await tree.process_frame
	assert_false(GameState.location_provider.is_valid())


func test_pirates_down_today_do_not_respawn():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.arrival = ""
	GameState.location = "space"
	GameState.ship_position = Vector3(0, 300, 0)
	GameState.flags["help_seen_space"] = true
	GameState.debt = 40
	for i in 3:
		GameState.record_pirate_down()
	var space = SpaceScene.instantiate()
	tree.root.add_child(space)
	await tree.physics_frame
	await tree.process_frame
	assert_eq(tree.get_nodes_in_group("enemies").size(), 1)
	assert_true(space.hud.debt_label.get_parent().visible, "con deuda se ve")
	assert_eq(space.hud.debt_label.text, "40")
	# Al derribar un pirata, cuenta para hoy.
	var e = tree.get_nodes_in_group("enemies")[0]
	e.destroyed.emit(100, e.global_position)
	assert_eq(GameState.pirates_alive(4), 0)
	space.free()
	await tree.process_frame


func _open_space() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.arrival = ""
	GameState.location = "space"
	GameState.ship_position = Vector3(0, 300, 0)
	GameState.flags["help_seen_space"] = true
	var space = SpaceScene.instantiate()
	tree.root.add_child(space)
	await tree.physics_frame
	await tree.process_frame
	return space


func test_status_plate_has_hull_and_hold_bars() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _open_space()
	GameState.hull = GameState.max_hull / 2
	GameState.hold.add("hierro", 5)
	await tree.process_frame
	assert_true(space.hud.hull_bar is UiStyle.FillBar, "el casco no es una barra del estilo")
	assert_true(absf(space.hud.hull_bar.fraction - 0.5) < 0.05, "casco %s" % space.hud.hull_bar.fraction)
	assert_true(absf(space.hud.hold_bar.fraction - 5.0 / GameState.hold.capacity) < 0.01)
	assert_eq(space.hud.hold_label.text, "5/%d" % GameState.hold.capacity)
	space.free()
	await tree.process_frame


func test_supercruise_text_has_its_own_plate() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _open_space()
	space.hud.show_cruise("SUPERCRUCERO → Refugio Lila · 12 s")
	assert_true(space.hud.cruise_plate.visible)
	assert_eq(space.hud.cruise_eyebrow.text, "SUPERCRUCERO")
	assert_true("Refugio Lila" in space.hud.cruise_label.text, space.hud.cruise_label.text)
	space.hud.show_cruise("")
	assert_false(space.hud.cruise_plate.visible)
	space.free()
	await tree.process_frame


func test_long_marker_name_is_not_cut() -> void:
	var Overlay := preload("res://scripts/hud_overlay.gd")
	var font := UiStyle.font(500)
	var text := "Estación de Investigación Ojo de Ámbar Norte"
	assert_true(text.length() >= 40)
	var screen := Vector2(1280, 720)
	var r: Rect2 = Overlay.chip_rect(font, text + " · 2,8 km", Vector2(1250, 300), screen)
	var w := font.get_string_size(text + " · 2,8 km", HORIZONTAL_ALIGNMENT_LEFT, -1, Overlay.CHIP_FONT).x
	assert_true(r.size.x >= w, "chip %s más estrecho que el texto %s" % [r.size.x, w])
	assert_true(Rect2(Vector2.ZERO, screen).encloses(r), "chip %s fuera de pantalla" % r)


func test_space_warning_above_panels() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _open_space()
	var layer: CanvasLayer = space.hud.warning_plate.get_canvas_layer_node()
	assert_true(layer.layer > space.hud.layer, "el aviso queda debajo del mapa y del panel")
	space.free()
	await tree.process_frame


func test_shield_row_only_with_shield() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _open_space()
	await tree.process_frame
	assert_false(space.hud.shield_bar.is_visible_in_tree(), "sin escudo no hay fila")
	GameState.ship.mount("int_1", "escudo_1c")
	GameState._change_ship(func() -> void: pass)
	GameState.shield = GameState.ship.shield_max()
	await tree.process_frame
	assert_true(space.hud.shield_bar.is_visible_in_tree(), "con escudo se ve la fila")
	assert_eq(space.hud.shield_bar.fraction, 1.0)
	space.free()
	await tree.process_frame


func test_power_indicator() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _open_space()
	GameState.cycle_power()
	await tree.process_frame
	assert_true("Motores" in space.hud.power_label.text, space.hud.power_label.text)
	GameState.power_mode = "equilibrado"
	space.free()
	await tree.process_frame


func test_ship_panel_lists_modules() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _open_space()
	var panel = space.open_ship_panel()
	await tree.process_frame
	var lines: Array[String] = panel.module_lines()
	assert_eq(lines.size(), 6, str(lines))
	var joined := "\n".join(lines)
	assert_true("Planta de energía 2C" in joined, joined)
	assert_false(space.player.controls_enabled)
	panel.close()
	await tree.process_frame
	assert_true(space.player.controls_enabled)
	space.free()
	await tree.process_frame


func test_panel_key_in_help() -> void:
	var found := false
	for e: Dictionary in ControlsHelp.ENTRIES["space"]:
		if "panel_nave" in e.get("actions", []) and e.get("group", "") == "NAVEGACIÓN":
			found = true
	assert_true(found, "falta la tecla del panel de nave en la ayuda")
	assert_true(InputMap.has_action("panel_nave"))
