extends SceneTree
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var n := Node3D.new()
	n.set_script(load("res://pruebas_estilo/base_ref.gd"))
	if args.size() > 1:
		n.set("vista", args[1])
	root.add_child(n)
	for i in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[0])
	quit()
