extends SceneTree
# Uso: godot --path . -s res://pruebas_estilo/captura_escena.gd -- <sistema> <salida.png> [llegada] [escena]
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Captura")
	gs.running = false
	gs.flags["help_seen_space"] = true
	gs.system_id = args[0]
	gs.arrival = args[2] if args.size() > 2 else "jump"
	gs.location = "space"
	var path: String = args[3] if args.size() > 3 else root.get_node("SceneManager").space_scene_for(args[0]) if root.get_node("SceneManager").has_method("space_scene_for") else "res://scenes/space/space.tscn"
	var s = load(path).instantiate()
	root.add_child(s)
	for i in 40:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[1])
	quit()
