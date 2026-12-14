extends SceneTree
# Capturas de la parte 2: mapa con mercados conocidos, fábrica con modos y base con el panel de «listo».
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Nacho")
	gs.running = false
	gs.flags["help_seen_space"] = true
	gs.flags["intro_seen"] = true
	gs.flags["help_seen_base"] = true
	gs.market.set_state("taller_yunque", "escasez", "comida", 3)
	gs.market.set_state("granero_cuna", "excedente", "comida", 2)
	for id in ["yunque", "cuna_verde", "escarcha"]:
		gs.visited.append(id)
	for id in ["taller_yunque", "granero_cuna", "invernadero_albor", "puesto_calima"]:
		gs.learn_station(id)
	var s
	if args[0] == "mapa":
		gs.arrival = "base"
		gs.location = "space"
		s = load("res://scenes/space/space.tscn").instantiate()
		root.add_child(s)
		for i in 5:
			await process_frame
		var m = s.open_galaxy_map()
		await process_frame
		m.select("yunque")
	else:
		gs.storage.add("trigo_solar#2", 4)
		gs.storage.add("baya_escarcha#1", 6, 1.0)
		gs.storage.add("hielo", 3)
		gs.storage.add("restos_cosecha", 6)
		gs.backpack.add("semilla_brote", 6)
		for i in 6:
			gs.farm.till(i)
			gs.farm.plant(i, "semilla_brote", gs.backpack)
		gs.farm.advance_day()
		gs.farm.advance_day()
		s = load("res://scenes/base/base.tscn").instantiate()
		root.add_child(s)
		for i in 5:
			await process_frame
		if args[0] == "fabrica":
			s.open_factory()
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[1])
	quit()
