extends SceneTree
# Capturas de la base real del juego. Uso: -- <salida.png> <x> <z> <giro_camara_grados> [arriba]
func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Nacho")
	gs.running = false
	gs.flags["intro_seen"] = true
	gs.flags["help_seen_base"] = true
	gs.clock.minute_of_day = 720.0
	gs.farm.unlock_all()
	var crops := ["semilla_brote", "semilla_calabaza", "semilla_helecho", "semilla_trigo", "semilla_baya", "semilla_raiz", "semilla_flor"]
	for i in 16:
		var seed_id: String = crops[i % crops.size()]
		gs.backpack.add(seed_id, 1)
		gs.farm.till(i)
		gs.farm.plant(i, seed_id, gs.backpack)
	for d in 4:
		for i in 16:
			gs.farm.water(i)
		gs.farm.advance_day()
	var s = load("res://scenes/base/base.tscn").instantiate()
	root.add_child(s)
	for i in 5:
		await process_frame
	s.character.global_position = Vector3(float(args[1]), 0.5, float(args[2]))
	s.character.pivot.rotation.y = deg_to_rad(float(args[3]))
	if args.size() > 4:
		var cam := Camera3D.new()
		cam.fov = 40.0
		cam.far = 4000.0
		s.add_child(cam)
		cam.position = Vector3(6, 52, 62)
		cam.look_at(Vector3(2, -4, 1))
		cam.current = true
	for i in 30:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[0])
	quit()
