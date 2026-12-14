extends SceneTree
# Uso: godot --path . -s res://pruebas_estilo/captura_estacion.gd -- <sistema> <estacion> <salida.png> [pestaña]
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Captura")
	gs.running = false
	gs.system_id = args[0]
	gs.station_id = args[1]
	gs.credits = 3200
	gs.hold.capacity = 40
	for id in ["pan_estelar", "hierro", "queso_algas", "baya_escarcha", "titanio"]:
		gs.hold.add(id, 4)
	gs.market.set_state(args[1], "escasez", "comida", 3)
	var s = load("res://scenes/station/station.tscn").instantiate()
	root.add_child(s)
	await process_frame
	s._sell("hierro", 3)
	if args.size() > 3:
		s.get_node("Margin/VBox/Tabs").current_tab = int(args[3])
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[2])
	quit()
