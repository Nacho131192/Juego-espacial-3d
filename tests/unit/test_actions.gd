extends "res://tests/test_case.gd"
## E como tecla de acción, barra de selección y salto.

const BaseScene := preload("res://scenes/base/base.tscn")
const SpaceScene := preload("res://scenes/space/space.tscn")


func _keys(action: String) -> Array:
	var out := []
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey:
			out.append(ev.physical_keycode)
	return out


func _press(node: Node, action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	node._unhandled_input(ev)


func _base() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["intro_seen"] = true
	GameState.flags["help_seen_base"] = true
	var base = BaseScene.instantiate()
	tree.root.add_child(base)
	await tree.physics_frame
	return base


func _space() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.arrival = ""
	GameState.location = "space"
	GameState.ship_position = Vector3(0, 600, 0)
	GameState.flags["help_seen_space"] = true
	var space = SpaceScene.instantiate()
	tree.root.add_child(space)
	await tree.physics_frame
	await tree.physics_frame
	return space


func test_key_bindings():
	assert_eq(_keys("interactuar"), [KEY_E])
	# Nave: W/S acelerar y frenar, A/D inclinar, flechas para el morro y girar.
	assert_eq(_keys("acelerar"), [KEY_W])
	assert_eq(_keys("frenar"), [KEY_S])
	assert_eq(_keys("alabeo_izquierda"), [KEY_A])
	assert_eq(_keys("alabeo_derecha"), [KEY_D])
	assert_eq(_keys("morro_arriba"), [KEY_UP])
	assert_eq(_keys("morro_abajo"), [KEY_DOWN])
	assert_eq(_keys("girar_izquierda"), [KEY_LEFT])
	assert_eq(_keys("girar_derecha"), [KEY_RIGHT])
	# A pie, A/D caminan y no deben girar la cámara.
	assert_eq(_keys("camara_izquierda"), [KEY_Z])
	assert_eq(_keys("camara_derecha"), [KEY_C])
	assert_eq(_keys("saltar"), [KEY_SPACE])
	assert_eq(_keys("correr"), [KEY_SHIFT])
	assert_false(InputMap.has_action("modo_laser"))
	assert_false(InputMap.has_action("dormir"))


func test_e_uses_selected_tool_then_harvests():
	var base = await _base()
	var c = base.character
	var plot = null
	for p in (Engine.get_main_loop() as SceneTree).get_nodes_in_group("plots"):
		if p.index == 0:
			plot = p
	GameState.backpack.add("semilla_brote", 1)
	plot.interact(c)
	assert_eq(GameState.farm.plots[0].state, Farm.PlotState.TILLED)
	_press(c, "herramienta_3")
	plot.interact(c)
	assert_eq(GameState.farm.plots[0].state, Farm.PlotState.PLANTED)
	_press(c, "herramienta_2")
	for d in 2:
		plot.interact(c)
		GameState.farm.advance_day()
	assert_true("3 × Brote estelar" in plot.get_prompt(), plot.get_prompt())
	plot.interact(c)
	assert_eq(GameState.backpack.count("brote_estelar"), 3)
	base.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_wheel_cycles_tools_and_bar_shows_them():
	var base = await _base()
	var c = base.character
	assert_eq(c.selected_slot(), 0)
	_press(c, "barra_anterior")
	assert_eq(c.tool, "fertilizer")
	_press(c, "barra_siguiente")
	assert_eq(c.tool, "hoe")
	assert_eq(c.slot_labels().size(), 4)
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_eq(base.bar.get_child_count(), 4)
	base.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_jump_only_when_controls_enabled():
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _base()
	var c = base.character
	for i in 40:
		await tree.physics_frame
	assert_true(c.is_on_floor(), "no llegó al suelo")
	c.controls_enabled = false
	Input.action_press("saltar")
	await tree.physics_frame
	await tree.physics_frame
	assert_true(c.velocity.y <= 0.0, "saltó con los controles bloqueados")
	Input.action_release("saltar")
	await tree.physics_frame
	c.controls_enabled = true
	Input.action_press("saltar")
	await tree.physics_frame
	await tree.physics_frame
	assert_true(c.velocity.y > 0.0, "no saltó")
	Input.action_release("saltar")
	base.free()
	await tree.process_frame


func test_ship_bar_selects_lasers_and_sleep():
	var space = await _space()
	var p = space.player
	_press(p, "herramienta_2")
	assert_eq(p.laser_mode, "mining")
	_press(p, "herramienta_3")
	assert_eq(p.slot, 2)
	assert_eq(p.laser_mode, "mining")
	_press(p, "barra_siguiente")
	assert_eq(p.slot, 0)
	assert_eq(p.laser_mode, "combat")
	space.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_e_sleeps_only_with_sleep_selected():
	var tree := Engine.get_main_loop() as SceneTree
	var space = await _space()
	var real_save = GameState.save
	GameState.save = null
	space.do_action()
	assert_eq(GameState.clock.day, 1)
	space.player.select_slot(1)
	space.player.select_slot(2)
	space.do_action()
	assert_eq(GameState.clock.day, 2)
	assert_eq(space.player.slot, 1, "debe volver al último láser")
	await tree.create_timer(3.6).timeout
	GameState.save = real_save
	space.free()
	await tree.process_frame


func _right_button(node: Node, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_RIGHT
	ev.pressed = pressed
	node._unhandled_input(ev)


func _drag(node: Node, rel: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.relative = rel
	node._unhandled_input(ev)


func test_camera_turns_only_while_right_button_is_held():
	var base = await _base()
	var c = base.character
	var start: float = c.pivot.rotation.y
	_drag(c, Vector2(100, 0))
	assert_eq(c.pivot.rotation.y, start, "giró sin pulsar el botón")
	_right_button(c, true)
	_drag(c, Vector2(100, 0))
	var turned: float = c.pivot.rotation.y
	assert_true(turned != start, "no giró al arrastrar")
	_right_button(c, false)
	_drag(c, Vector2(100, 0))
	assert_eq(c.pivot.rotation.y, turned, "siguió girando tras soltar")
	base.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_fertilizer_tool():
	var base = await _base()
	var c = base.character
	var plot = null
	for p in (Engine.get_main_loop() as SceneTree).get_nodes_in_group("plots"):
		if p.index == 0:
			plot = p
	GameState.backpack.add("semilla_brote", 1)
	GameState.backpack.add("abono", 2)
	plot.interact(c)
	_press(c, "herramienta_3")
	plot.interact(c)
	assert_true(InputMap.has_action("herramienta_4"))
	_press(c, "herramienta_4")
	assert_eq(c.tool, "fertilizer")
	assert_eq(c.slot_labels().size(), 4)
	assert_true("Abono ×2" in c.slot_labels()[3], str(c.slot_labels()))
	plot.interact(c)
	assert_true(GameState.farm.plots[0].fertilized)
	assert_eq(GameState.backpack.count("abono"), 1)
	assert_true("con abono" in plot.get_prompt(), plot.get_prompt())
	# Regada los 2 días y con abono: cosecha excelente, con su nombre.
	_press(c, "herramienta_2")
	for d in 2:
		plot.interact(c)
		GameState.farm.advance_day()
	assert_true("excelente" in plot.get_prompt(), plot.get_prompt())
	plot.interact(c)
	assert_eq(GameState.backpack.count("brote_estelar#2"), 3)
	assert_eq(GameState.backpack.count("restos_cosecha"), 1)
	base.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_bulk_key_needs_to_be_near_the_farm():
	var base = await _base()
	var c = base.character
	assert_true(InputMap.has_action("accion_en_bloque"))
	var plot0: Node3D = null
	for p in (Engine.get_main_loop() as SceneTree).get_nodes_in_group("plots"):
		if p.index == 0:
			plot0 = p
	c.global_position = plot0.global_position + Vector3(60, 0, 60)
	base.bulk_action()
	assert_eq(GameState.farm.plots[0].state, Farm.PlotState.EMPTY)
	assert_true("Acércate al huerto" in base.warning_label.text, base.warning_label.text)
	c.global_position = plot0.global_position + Vector3(2, 0, 2)
	base.bulk_action()
	assert_eq(GameState.farm.plots[0].state, Farm.PlotState.TILLED)
	assert_true("Labradas 6 parcelas" in base.warning_label.text, base.warning_label.text)
	await (Engine.get_main_loop() as SceneTree).process_frame
	assert_false("Listo" in base.ready_label.text)
	assert_false(base.ready_plate.visible)
	base.free()
	await (Engine.get_main_loop() as SceneTree).process_frame


func test_repair_console_counts_quality_plates():
	var base = await _base()
	GameState.storage.add("placa_metal#1", 4)
	GameState.backpack.add("placa_metal", 2)
	var console = (Engine.get_main_loop() as SceneTree).get_first_node_in_group("repair_console")
	if console == null:
		for n in (Engine.get_main_loop() as SceneTree).get_nodes_in_group("interactables"):
			if n.get_script() != null and n.get_script().resource_path.ends_with("repair_console.gd"):
				console = n
	assert_true(console != null)
	assert_true("6 / 10" in console.get_prompt(), console.get_prompt())
	base.free()
	await (Engine.get_main_loop() as SceneTree).process_frame
