extends SceneTree
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Captura")
	gs.running = false
	gs.flags["help_seen_space"] = true
	gs.system_id = "escarcha"
	gs.visited.append("escarcha")
	gs.visited.append("cuna_verde")
	gs.arrival = "jump"
	gs.hold.add("celula_energia", 2)
	var s = load(root.get_node("SceneManager").space_scene_for("escarcha")).instantiate()
	root.add_child(s)
	for i in 10:
		await process_frame
	if args[0] == "mapa":
		var m = s.open_galaxy_map()
		await process_frame
		m.select("relicario")
	else:
		root.get_node("SceneManager").jump_to("brasa", 30.0)
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[1])
	quit()
