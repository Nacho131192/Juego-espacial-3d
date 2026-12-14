extends SceneTree
# Capturas de tu nave en el espacio: vista de juego (detrás) y vistas cercanas.
# Uso: godot --path . -s res://pruebas_estilo/captura_nave_espacio.gd -- <prefijo_salida> <sistema> [calidad 0-2]
const VIEWS := {
	"juego": [],
	"lateral": [Vector3(5.5, 1.2, 1.5), Vector3(0, 0.2, 0.3)],
	"frente": [Vector3(-3.5, 1.6, -6.0), Vector3(0, 0.1, 0.2)],
	"trasera": [Vector3(2.8, 1.8, 6.0), Vector3(0, 0.1, 1.0)],
}


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	MeshKit.set_quality(int(args[2]) if args.size() > 2 else 2, false)
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Captura")
	gs.running = false
	gs.flags["help_seen_space"] = true
	gs.system_id = args[1]
	gs.arrival = "jump"
	gs.location = "space"
	var s = load(root.get_node("SceneManager").space_scene_for(args[1])).instantiate()
	root.add_child(s)
	var player: Node3D = s.get_tree().get_first_node_in_group("player")
	print("TRIANGULOS nave en el espacio: ", ModelKit.count_triangles(player.get_node("Model")))
	for i in 60:
		await process_frame
	for view in VIEWS:
		var v: Array = VIEWS[view]
		var cam: Camera3D = player.camera
		if not v.is_empty():
			cam = Camera3D.new()
			cam.fov = 45.0
			cam.far = 60000.0
			player.add_child(cam)
			cam.position = v[0]
			cam.look_at(player.to_global(v[1]))
			cam.current = true
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s_%s.png" % [args[0], view])
		if cam != player.camera:
			cam.queue_free()
	quit()
