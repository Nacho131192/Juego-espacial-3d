extends "res://tests/test_case.gd"

const DialogUI := preload("res://scenes/ui/dialog_ui.tscn")
const BaseScript := preload("res://scripts/base/base.gd")


func test_intro_letter_fits_on_screen_and_can_be_closed_with_a_button():
	var tree := Engine.get_main_loop() as SceneTree
	# Tamaño de la ventana real del juego (en modo sin pantalla es otro).
	var old_size := tree.root.size
	tree.root.size = Vector2i(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"))
	var ui = DialogUI.instantiate()
	tree.root.add_child(ui)
	ui.show_text(BaseScript.INTRO_TITLE, BaseScript.INTRO_TEXT % "Ana")
	await tree.process_frame
	await tree.process_frame
	var screen := Rect2(Vector2.ZERO, ui.get_viewport_rect().size)
	var panel_rect: Rect2 = ui.panel.get_global_rect()
	assert_true(screen.encloses(panel_rect), "panel %s fuera de pantalla %s" % [panel_rect, screen])
	var closed := [false]
	ui.closed.connect(func(): closed[0] = true)
	assert_true(ui.close_button != null, "falta el botón de cerrar")
	assert_true(screen.encloses(ui.close_button.get_global_rect()), "botón fuera de pantalla")
	ui.close_button.pressed.emit()
	assert_true(closed[0])
	await tree.process_frame
	tree.root.size = old_size


func test_transfer_and_factory_windows_fit_on_screen():
	var tree := Engine.get_main_loop() as SceneTree
	var old_size := tree.root.size
	tree.root.size = Vector2i(
		ProjectSettings.get_setting("display/window/size/viewport_width"),
		ProjectSettings.get_setting("display/window/size/viewport_height"))
	GameState.new_game("Test")
	GameState.hold.clear()
	GameState.running = false
	for i in 12:
		GameState.storage.add(GameState.content.items.keys()[i % 11], 1)
	var transfer = preload("res://scenes/ui/transfer_ui.tscn").instantiate()
	tree.root.add_child(transfer)
	transfer.open(GameState.backpack, "Mochila", GameState.storage, "Almacén")
	var factory = preload("res://scenes/ui/factory_ui.tscn").instantiate()
	tree.root.add_child(factory)
	factory.open()
	await tree.process_frame
	await tree.process_frame
	var screen := Rect2(Vector2.ZERO, Vector2(tree.root.size))
	assert_true(screen.encloses(transfer.panel.get_global_rect()), "inventario %s" % transfer.panel.get_global_rect())
	assert_true(screen.encloses(factory.panel.get_global_rect()), "fábrica %s" % factory.panel.get_global_rect())
	transfer.free()
	factory.free()
	tree.root.size = old_size


func test_factory_window_modes():
	var tree := Engine.get_main_loop() as SceneTree
	GameState.new_game("Test")
	GameState.running = false
	GameState.storage.add("trigo_solar#2", 2)
	var ui = preload("res://scenes/ui/factory_ui.tscn").instantiate()
	tree.root.add_child(ui)
	ui.open()
	await tree.process_frame
	assert_eq(ui.mode_select.item_count, 3)
	assert_true(ui.mode_select.size.y < 90.0, "el selector de modo no ocupa media ventana: %s" % ui.mode_select.size)
	assert_eq(ui.selected_mode(), "normal")
	assert_true("tienes 2" in ui.recipe_text("pan"), ui.recipe_text("pan"))
	assert_true("excelente" in ui.recipe_text("pan"), "dice la calidad que saldrá: " + ui.recipe_text("pan"))
	ui.mode_select.select(2)
	assert_eq(ui.selected_mode(), "cuidadoso")
	assert_true("2 h" in ui.recipe_text("pan"), ui.recipe_text("pan"))
	ui.start("pan", 1)
	assert_eq(GameState.factory.mode, "cuidadoso")
	assert_eq(GameState.factory.output_key(), "pan_estelar#2")
	ui.free()
	await tree.process_frame
