extends "res://tests/test_case.gd"

const BaseScene := preload("res://scenes/base/base.tscn")


func test_base_scene_layout_and_hoe():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	GameState.flags["intro_seen"] = true
	GameState.flags["help_seen_base"] = true
	var base = BaseScene.instantiate()
	tree.root.add_child(base)
	await tree.physics_frame
	assert_eq(tree.get_nodes_in_group("plots").size(), 18)
	for g in ["bed", "landed_ship", "storage_chest", "factory_machine", "repair_console"]:
		assert_eq(tree.get_nodes_in_group(g).size(), 1, g)
	var plot0 = null
	for p in tree.get_nodes_in_group("plots"):
		if p.index == 0:
			plot0 = p
	plot0.use_tool("hoe", null)
	assert_eq(GameState.farm.plots[0].state, Farm.PlotState.TILLED)
	assert_eq(GameState.location, "base")
	base.free()
	await tree.process_frame


func _open() -> Node:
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


func test_new_look_scenery():
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	var scenery: Node = base.get_node("Decorado")
	var names := {}
	for c in scenery.get_children():
		var key: String = str(c.name).rstrip("0123456789")
		names[key] = int(names.get(key, 0)) + 1
	for n in ["Isla", "Granero", "Silo", "Molino", "Fabrica", "Pista"]:
		assert_true(names.has(n), "falta " + n)
	assert_true(int(names.get("Cupula", 0)) >= 2, str(names))
	assert_true(int(names.get("Vaca", 0)) >= 1, str(names))
	# Lo visual antiguo ya no se ve.
	assert_false(base.get_node("Ground/Mesh").visible)
	assert_false(base.get_node("Pad").visible)
	assert_false(base.get_node("Habitat/Roof").visible)
	# La nave aterrizada usa el modelo nuevo.
	assert_true(tree.get_first_node_in_group("landed_ship").has_node("Nave"))
	base.free()
	await tree.process_frame


func test_daylight_is_never_dark():
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	GameState.clock.minute_of_day = float(GameClock.DAY_START)
	base._process(0.0)
	assert_true(base.sun.light_energy >= 0.45, str(base.sun.light_energy))
	assert_true(base.environment.ambient_light_energy >= 0.4)
	base.free()
	await tree.process_frame


func test_character_cannot_walk_off_the_island():
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	base.character.global_position = Vector3(200, 0.5, 0)
	base.keep_on_island()
	assert_true(base.character.global_position.x < 45.0, str(base.character.global_position))
	var inside := Vector3(4, 0.5, 3)
	base.character.global_position = inside
	base.keep_on_island()
	assert_eq(base.character.global_position, inside)
	base.free()
	await tree.process_frame


func test_plot_shows_crop_models():
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	var plot0 = null
	for p in tree.get_nodes_in_group("plots"):
		if p.index == 0:
			plot0 = p
	assert_eq(plot0.plants.get_child_count(), 0)
	GameState.backpack.add("semilla_brote", 1)
	GameState.farm.till(0)
	GameState.farm.plant(0, "semilla_brote", GameState.backpack)
	plot0.refresh()
	assert_eq(plot0.plants.get_child_count(), 9, "nueve plantas por parcela")
	var small: float = plot0.plants.scale.y
	GameState.farm.advance_day()
	GameState.farm.advance_day()
	plot0.refresh()
	assert_true(plot0.plants.scale.y > small, "crecen")
	assert_true(plot0.ready_marker.visible)
	GameState.farm.harvest(0, GameState.backpack)
	plot0.refresh()
	assert_eq(plot0.plants.get_child_count(), 0)
	assert_false(plot0.ready_marker.visible)
	base.free()
	await tree.process_frame


func test_hud_bar_has_tool_icons() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	await tree.process_frame
	assert_eq(base.bar.icons, ["azada", "regadera", "semilla", "abono"])
	assert_eq(base.bar.get_child_count(), 4)
	base.free()
	await tree.process_frame


func test_hud_ready_plate_shows_ready_plots() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	await tree.process_frame
	assert_false(base.ready_plate.visible, "sin nada listo no se ve")
	GameState.backpack.add("semilla_brote", 1)
	GameState.farm.till(0)
	GameState.farm.plant(0, "semilla_brote", GameState.backpack)
	for d in 10:
		GameState.farm.advance_day()
	await tree.process_frame
	assert_true(base.ready_plate.visible, "con una parcela lista se ve")
	assert_eq(base.ready_label.text, "Listo: 1 parcela")
	base.free()
	await tree.process_frame


func test_hud_plates_do_not_overlap_at_1280x720() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(1280, 720)
	var base = await _open()
	await tree.process_frame
	await tree.process_frame
	var status: Rect2 = base.status_plate.get_global_rect()
	var bar: Rect2 = base.bar.get_global_rect()
	var screen := Rect2(Vector2.ZERO, Vector2(1280, 720))
	assert_false(status.intersects(bar), "estado %s y barra %s se pisan" % [status, bar])
	assert_true(screen.encloses(status), "estado fuera: %s" % status)
	assert_true(screen.encloses(bar), "barra fuera: %s" % bar)
	assert_false(base.key_chips.get_global_rect().intersects(bar), "chips de teclas y barra se pisan")
	base.free()
	await tree.process_frame
	tree.root.size = old_size


func test_warning_stays_above_open_windows() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	var base = await _open()
	base.open_factory()
	base.show_warning("Aviso de prueba")
	await tree.process_frame
	var hud: CanvasLayer = base.get_node("HUD")
	var layer: CanvasLayer = base.warning_plate.get_canvas_layer_node()
	assert_true(layer != null and layer.layer > hud.layer, "el aviso queda debajo de la ventana")
	assert_true(base.warning_plate.visible)
	base.free()
	await tree.process_frame
