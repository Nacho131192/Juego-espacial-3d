extends SceneTree
# Compara la base actual con la prueba de alto detalle (isla, granero y nave).
# Uso: godot --path . -s res://pruebas_estilo/captura_detalle.gd -- <prefijo_salida> <antes|despues> [paso_rejilla] [matas]
const HD := preload("res://pruebas_estilo/detalle/modelos_hd.gd")

const VIEWS := {
	"aerea": [Vector3(6, 52, 62), Vector3(2, -4, 1), 40.0],
	"granero": [Vector3(-7.5, 3.4, 7.5), Vector3(-14.5, 3.2, -4), 50.0],
	"nave": [Vector3(8.5, 3.2, -6.5), Vector3(0, 1.9, -16), 50.0],
	"suelo": [Vector3(5.5, 1.1, 3.5), Vector3(-9, 1.6, -7), 55.0],
	"acantilado": [Vector3(34, -5, 52), Vector3(4, -7, 0), 50.0],
}


func _count(node: Node) -> int:
	var total := 0
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			var arr: Array = node.mesh.surface_get_arrays(s)
			var idx = arr[Mesh.ARRAY_INDEX]
			total += (idx.size() if idx != null and idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3
	elif node is MultiMeshInstance3D and node.multimesh != null and node.multimesh.mesh != null:
		var arr: Array = node.multimesh.mesh.surface_get_arrays(0)
		var idx = arr[Mesh.ARRAY_INDEX]
		total += (idx.size() if idx != null and idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3 * node.multimesh.instance_count
	for c in node.get_children():
		total += _count(c)
	return total


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var hd: bool = args[1] == "despues"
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
	var deco: Node3D = s.get_node("Decorado")
	var isla: Node3D = deco.get_node("Isla")
	var granero: Node3D = deco.get_node("Granero")
	var nave: Node3D = s.get_node("LandedShip").get_node("Nave")
	if hd:
		var t0 := Time.get_ticks_msec()
		var c := Vector2(BaseScenery.ISLAND_CENTER.x, BaseScenery.ISLAND_CENTER.z)
		var V := func(x: float, z: float) -> Vector2: return Vector2(x, z) - c
		var paths := [
			[V.call(0, -12), V.call(0, 0), 2.4], [V.call(0, 0), V.call(-12, 2), 2.0], [V.call(0, 0), V.call(-6, 8), 2.0],
			[V.call(0, 0), V.call(4, -1), 2.2], [V.call(4, -1), V.call(20, -6), 2.0], [V.call(-6, 8), V.call(-6, 15), 2.0],
			[V.call(4, -1), V.call(18, -1.5), 1.6], [V.call(-12, 2), V.call(-20, 5), 1.6],
		]
		var spots := [[V.call(0, -16), 11.5], [V.call(-6, 10), 6.5], [V.call(-15, -2), 6.0], [V.call(-5, 20), 10.0],
			[V.call(10.5, 3.6), 9.5], [V.call(24, -9), 5.0]]
		var step: float = float(args[2]) if args.size() > 2 else 0.45
		var matas: int = int(args[3]) if args.size() > 3 else 26000
		var isla_hd := HD.island(BaseScenery.ISLAND_RX, BaseScenery.ISLAND_RZ, paths, spots, 5, step, matas)
		isla_hd.position = isla.position
		deco.add_child(isla_hd)
		isla.free()
		isla = isla_hd
		var granero_hd := HD.barn()
		granero_hd.transform = granero.transform
		deco.add_child(granero_hd)
		granero.free()
		granero = granero_hd
		var nave_hd := HD.ship(true)
		nave_hd.transform = nave.transform
		nave.get_parent().add_child(nave_hd)
		nave.free()
		nave = nave_hd
		print("TIEMPO de construcción (ms): ", Time.get_ticks_msec() - t0)
	print("TRIANGULOS ", args[1], " isla=", _count(isla), " granero=", _count(granero), " nave=", _count(nave), " total_base=", _count(s))
	for layer in s.find_children("*", "CanvasLayer", true, false):
		layer.visible = false
	var cam := Camera3D.new()
	cam.far = 4000.0
	s.add_child(cam)
	cam.current = true
	for view in VIEWS:
		var v: Array = VIEWS[view]
		cam.fov = v[2]
		cam.position = v[0]
		cam.look_at(v[1])
		for i in 8:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s_%s_%s.png" % [args[0], view, args[1]])
	quit()
