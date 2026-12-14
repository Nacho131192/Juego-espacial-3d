extends SceneTree
# Saca una foto de UN modelo y dice cuántos triángulos tiene.
# Uso: godot --path . -s res://pruebas_estilo/ver_modelo.gd -- <salida.png> <Clase> <funcion> "<[args]>" [giro_grados] [elevacion_grados] [zoom] [calidad 0-2]
#   Clase: FarmModels, IndustryModels, VehicleModels, NatureModels, CharacterModels o BaseModels.
#   args: lista en formato de Godot, p. ej. "[]", "[4.5, 2]" o "[Vector3(0,0,0), Vector3(4,0,0)]".
const PATHS := {
	"FarmModels": "res://scripts/visual/models/farm_models.gd", "IndustryModels": "res://scripts/visual/models/industry_models.gd",
	"VehicleModels": "res://scripts/visual/models/vehicle_models.gd", "NatureModels": "res://scripts/visual/models/nature_models.gd",
	"CharacterModels": "res://scripts/visual/models/character_models.gd", "BaseModels": "res://scripts/visual/base_models.gd",
}


func _bounds(node: Node, acc: Array) -> void:
	if node is VisualInstance3D:
		var box: AABB = (node as VisualInstance3D).global_transform * (node as VisualInstance3D).get_aabb()
		acc[0] = box if acc[0] == null else (acc[0] as AABB).merge(box)
	for c in node.get_children():
		_bounds(c, acc)


func _initialize() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(1600, 900)
	if args.size() > 7:
		MeshKit.set_quality(int(args[7]), false)
	else:
		MeshKit.set_quality(2, false)
	var world := Node3D.new()
	root.add_child(world)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.06, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.8, 1.0)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.ssao_intensity = 1.4
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.1
	env.glow_intensity = 0.5
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_energy = 1.2
	sun.light_color = Color(1.0, 0.97, 0.9)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	world.add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = BaseModels.GRASS
	gm.roughness = 1.0
	ground.material_override = gm
	world.add_child(ground)
	var t0 := Time.get_ticks_msec()
	var script: GDScript = load(PATHS[args[1]])
	var model: Node3D = script.callv(args[2], str_to_var(args[3]) if args.size() > 3 else []) if script != null and script.can_instantiate() else null
	if model == null:
		print("FALLO: el modelo no se ha podido construir (mira los SCRIPT ERROR de arriba)")
		quit(1)
		return
	var ms := Time.get_ticks_msec() - t0
	world.add_child(model)
	await process_frame
	var acc := [null]
	_bounds(model, acc)
	var box: AABB = acc[0]
	if box.position.y < -0.5:
		ground.visible = false
	print("TRIANGULOS ", args[1], ".", args[2], " = ", ModelKit.count_triangles(model), "   construcción: ", ms, " ms   tamaño: ", box.size)
	var yaw := deg_to_rad(float(args[4]) if args.size() > 4 else 35.0)
	var pitch := deg_to_rad(float(args[5]) if args.size() > 5 else 22.0)
	var zoom := float(args[6]) if args.size() > 6 else 1.0
	var center := box.get_center()
	var dist := box.size.length() * 1.05 / zoom
	var cam := Camera3D.new()
	cam.fov = 45.0
	cam.far = 4000.0
	world.add_child(cam)
	cam.position = center + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
	cam.look_at(center)
	cam.current = true
	for i in 12:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(args[0])
	quit()
