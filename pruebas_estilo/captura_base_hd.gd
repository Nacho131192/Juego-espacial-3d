extends SceneTree
# Capturas de la base del juego con los modelos de alto detalle, y recuento de triángulos.
# Uso: godot --path . -s res://pruebas_estilo/captura_base_hd.gd -- <prefijo_salida> [calidad 0-2] [vistas separadas por comas]
const VIEWS := {
	"aerea": [Vector3(6, 52, 62), Vector3(2, -4, 1), 40.0],
	"granero": [Vector3(-7.5, 3.4, 7.5), Vector3(-14.5, 3.2, -4), 50.0],
	"nave": [Vector3(8.5, 3.2, -6.5), Vector3(0, 1.9, -16), 50.0],
	"suelo": [Vector3(5.5, 1.1, 3.5), Vector3(-9, 1.6, -7), 55.0],
	"acantilado": [Vector3(34, -5, 52), Vector3(4, -7, 0), 50.0],
	"fabrica": [Vector3(6, 4.5, 6.5), Vector3(-3, 3.0, 20), 55.0],
	"cupulas": [Vector3(14, 4.0, 2), Vector3(27, 2.5, -9), 55.0],
	"huerto": [Vector3(2.5, 2.6, 9.5), Vector3(11, 0.4, 3), 55.0],
	"corral": [Vector3(-17, 2.2, 13.5), Vector3(-23, 0.8, 7), 50.0],
	"personaje": [Vector3(1.6, 1.7, -6.4), Vector3(0, 1.4, -9), 45.0],
}


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	MeshKit.set_quality(int(args[1]) if args.size() > 1 else 2, false)
	root.size = Vector2i(1600, 900)
	var gs = root.get_node("GameState")
	gs.new_game("Nacho")
	gs.running = false
	gs.flags["intro_seen"] = true
	gs.flags["help_seen_base"] = true
	gs.clock.minute_of_day = 720.0
	gs.farm.unlock_all()
	var crops := ["semilla_brote", "semilla_calabaza", "semilla_helecho", "semilla_trigo", "semilla_baya", "semilla_raiz", "semilla_flor"]
	for i in 14:
		var seed_id: String = crops[i % crops.size()]
		gs.backpack.add(seed_id, 1)
		gs.farm.till(i)
		gs.farm.plant(i, seed_id, gs.backpack)
	for d in 4:
		for i in 14:
			gs.farm.water(i)
		gs.farm.advance_day()
	var t0 := Time.get_ticks_msec()
	var s = load("res://scenes/base/base.tscn").instantiate()
	root.add_child(s)
	print("TIEMPO de montaje de la base (ms): ", Time.get_ticks_msec() - t0)
	for i in 5:
		await process_frame
	var deco: Node = s.get_node("Decorado")
	var parts := {}
	for c in deco.get_children():
		var key := String(c.name).rstrip("0123456789")
		parts[key] = int(parts.get(key, 0)) + ModelKit.count_triangles(c)
	print("TRIANGULOS por pieza: ", parts)
	print("TRIANGULOS calidad ", MeshKit.QUALITY_NAMES[MeshKit.quality()], ": total_base=", ModelKit.count_triangles(s))
	for layer in s.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	var cam := Camera3D.new()
	cam.far = 4000.0
	s.add_child(cam)
	cam.current = true
	var wanted: PackedStringArray = args[2].split(",") if args.size() > 2 else PackedStringArray(VIEWS.keys())
	for view in wanted:
		var v: Array = VIEWS[view]
		cam.fov = v[2]
		cam.position = v[0]
		cam.look_at(v[1])
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s_%s.png" % [args[0], view])
	quit()
