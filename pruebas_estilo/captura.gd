extends SceneTree
# Uso: godot --path . -s res://pruebas_estilo/captura.gd -- <estilo> <escena> <salida.png> [fotogramas]
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var n := Node3D.new()
	n.set_script(load("res://pruebas_estilo/estilo.gd"))
	n.set("estilo", args[0])
	n.set("escena", args[1])
	root.add_child(n)
	var f := int(args[3]) if args.size() > 3 else 20
	for i in f:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[2])
	quit()
