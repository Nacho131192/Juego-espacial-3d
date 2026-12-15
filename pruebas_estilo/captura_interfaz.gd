extends SceneTree
# Capturas de la interfaz en estilo C, para compararlas con las maquetas del lienzo.
# Uso: godot --path . -s res://pruebas_estilo/captura_interfaz.gd -- <pantalla> <salida.png> [ancho alto]
# Pantallas: pasar, fabrica, carta, base, espacio, vender, comprar, taller, mapa, sistema,
#            ayuda, dormir, salto, menu, escudo (espacio con escudo), nave (panel de nave),
#            hangar (ventana de naves), pista (la Mula posada), mula (la Mula en el espacio).
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var what: String = args[0]
	root.size = Vector2i(int(args[2]), int(args[3])) if args.size() >= 4 else Vector2i(1600, 900)
	MeshKit.set_quality(0, false)
	var gs = root.get_node("GameState")
	gs.new_game("Nacho")
	gs.running = false
	gs.credits = 3249
	gs.flags["help_seen_space"] = true
	gs.flags["help_seen_base"] = true
	gs.flags["intro_seen"] = what != "carta"
	gs.backpack.add("calabaza_vacio#1", 9)
	gs.backpack.add("semilla_trigo", 3)
	gs.hold.add("pan_estelar#1", 6)
	gs.hold.add("cobre", 3)
	gs.storage.add("trigo_solar#2", 4)
	gs.storage.add("hierro", 6)
	for id in ["yunque", "cuna_verde", "escarcha"]:
		gs.visited.append(id)
	var s: Node
	if what in ["pista", "mula"]:
		gs.switch_ship("mula")
	match what:
		"pasar", "fabrica", "carta", "base", "dormir", "hangar", "pista":
			gs.backpack.add("semilla_brote", 6)
			for i in 4:
				gs.farm.till(i)
				gs.farm.plant(i, "semilla_brote", gs.backpack)
			for d in 6:
				gs.farm.advance_day()
			s = load("res://scenes/base/base.tscn").instantiate()
			root.add_child(s)
			for i in 5:
				await process_frame
			if what == "pasar":
				s.open_transfer(gs.backpack, "Mochila", gs.hold, "Bodega de la nave")
			elif what == "fabrica":
				gs.start_factory("pan", 2, "normal")
				gs.factory.advance(60.0)
				s.open_factory()
			elif what == "hangar":
				s.open_hangar()
			elif what == "dormir":
				root.get_node("SceneManager").flash_message("Buenas noches, Nacho…\n\nDía 8", 60.0,
					["Partida guardada", "La fábrica terminó: Pan estelar (excelente) ×2"], "luna")
		"espacio", "mapa", "sistema", "ayuda", "salto", "escudo", "nave", "mula":
			gs.system_id = "velo_violeta"
			if what in ["escudo", "nave"]:
				gs.ship.mount("int_1", "escudo_1c")
				gs.apply_ship()
				gs.shield = 22.0
			gs.arrival = "jump"
			gs.location = "space"
			gs.hull = 82
			s = load("res://scenes/space/system.tscn").instantiate()
			root.add_child(s)
			for i in 5:
				await process_frame
			if what == "mapa":
				var m = s.open_galaxy_map()
				await process_frame
				m.select("yunque")
			elif what == "sistema" and s.has_method("open_system_panel"):
				s.open_system_panel()
			elif what == "ayuda":
				root.get_node("ControlsHelp").open("space")
			elif what == "nave":
				s.open_ship_panel()
			elif what == "salto":
				gs.hold.clear()
				gs.hold.add("celula_energia", 4)
				root.get_node("SceneManager").jump_to("yunque", 60.0)
				for i in 40:
					await process_frame
		"vender", "comprar", "taller":
			gs.location = "station"
			gs.system_id = "yunque"
			gs.station_id = "taller_yunque"
			gs.debt = 120
			gs.hull = 82
			gs.market.set_state("taller_yunque", "escasez", "comida", 3)
			gs.hold.add("hierro", 4)
			gs.sell("hierro", 2, gs.hold)
			s = load("res://scenes/station/station.tscn").instantiate()
			root.add_child(s)
			for i in 5:
				await process_frame
			if s.has_method("show_tab"):
				s.show_tab(["vender", "comprar", "taller"].find(what))
		"menu":
			s = load("res://scenes/menu/main_menu.tscn").instantiate()
			root.add_child(s)
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[1])
	quit()
