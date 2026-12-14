extends Node3D

## "arriba" (como la ilustración) o "pie" (a ras de suelo, como se ve jugando).
@export var vista := "arriba"
## PRUEBA DESECHABLE: la base montada como en la ilustración de referencia del autor,
## usando los modelos de scripts/visual/base_models.gd.

func _put(model: Node3D, pos: Vector3, yaw := 0.0, scale_k := 1.0) -> Node3D:
	model.position = pos
	model.rotation_degrees.y = yaw
	model.scale = Vector3.ONE * scale_k
	add_child(model)
	return model


func _ready() -> void:
	_environment()
	var V := func(x: float, z: float) -> Vector2: return Vector2(x, z)
	var paths := [
		[V.call(-14, 1), V.call(2, -3), 2.2], [V.call(2, -3), V.call(9, -5), 2.2], [V.call(2, -3), V.call(3, 6), 2.4],
		[V.call(3, 6), V.call(14, 3), 2.2], [V.call(14, 3), V.call(20, -1), 2.0], [V.call(-14, 1), V.call(-22, 0), 1.8],
		[V.call(3, 6), V.call(-6, 9), 1.8], [V.call(9, -5), V.call(4, -9), 1.6],
	]
	var spots := [[V.call(5, 13), 11.0], [V.call(-12, -5), 5.0], [V.call(22, -5), 9.0], [V.call(-30, 1), 6.0], [V.call(26, 5), 5.0]]
	add_child(BaseModels.island(36.0, 24.0, paths, spots))

	# Granja: granero, silo, molino, vallas y vacas.
	_put(BaseModels.barn(), Vector3(-12, 0, -7), 12)
	_put(BaseModels.silo(), Vector3(-20, 0, -8))
	_put(BaseModels.windmill(), Vector3(-7.5, 0, -13), -15)
	_put(BaseModels.crates(1), Vector3(-9, 0, -2.2), 20)
	_put(BaseModels.crates(2), Vector3(-15.5, 0, -2.4), -10)
	for seg in [[Vector3(-22, 0, -3), Vector3(-17, 0, -1.5)], [Vector3(-17, 0, -1.5), Vector3(-10, 0, 0)],
			[Vector3(-6, 0, -1), Vector3(-1, 0, -2.5)], [Vector3(-5.5, 0, -6), Vector3(-1.5, 0, -7.5)], [Vector3(-1.5, 0, -7.5), Vector3(-1, 0, -2.5)]]:
		add_child(BaseModels.fence(seg[0], seg[1]))
	_put(BaseModels.cow(0), Vector3(-3.5, 0, -4.8), 110)
	_put(BaseModels.cow(1), Vector3(-10.5, 0, 0.9), 60, 0.9)

	# Invernaderos.
	_put(BaseModels.dome(5.2, 1), Vector3(3, 0, -14))
	_put(BaseModels.dome(4.6, 2), Vector3(13, 0, -11), -20)
	_put(BaseModels.dome(4.0, 3), Vector3(12, 0, 0.5), 15)

	# Complejo industrial.
	_put(BaseModels.factory(), Vector3(24.5, 0, -8), -8)
	_put(BaseModels.tank(4.2), Vector3(29, 0, -1.5))
	_put(BaseModels.tank(3.4), Vector3(25.5, 0, -1), 0, 0.85)
	_put(BaseModels.machine(), Vector3(29.5, 0, 3.5), -20)
	_put(BaseModels.machine(), Vector3(32, 0, 1.5), -20)
	_put(BaseModels.hub(), Vector3(19, 0, 2.5))
	add_child(BaseModels.conveyor([Vector3(13.5, 0, 4.5), Vector3(17, 0, 3.2), Vector3(21, 0, 1), Vector3(22.5, 0, -3)]))
	_put(BaseModels.solar_array(2, 4), Vector3(19, 0, 7.5), -18)

	# Huerto.
	_put(BaseModels.crop_bed("frasco", 5, 2, 1, true), Vector3(-19, 0, 2.5), 14)
	_put(BaseModels.crop_bed("col", 5, 3, 2, true), Vector3(-25, 0, 6.5), 14)
	_put(BaseModels.crop_bed("zanahoria", 5, 3, 3), Vector3(-10, 0, 4), 14)
	_put(BaseModels.crop_bed("col", 5, 3, 4), Vector3(-3.5, 0, 6.5), 14)
	_put(BaseModels.crop_bed("col", 4, 3, 5), Vector3(-12, 0, 9), 14)
	_put(BaseModels.crop_bed("maiz", 5, 4, 6), Vector3(-18.5, 0, 11), 14)
	for p in [Vector3(-7.2, 0.4, 4.2), Vector3(-13.5, 0.4, 3.2), Vector3(-15, 0.4, 9.5)]:
		_put(BaseModels.sprinkler(), p, 14)

	# Pista, nave y vehículos.
	_put(BaseModels.landing_pad(19.0, 11.0), Vector3(5, 0, 14), -10)
	_put(BaseModels.ship(true), Vector3(6, 0.3, 14), 62, 1.45)
	_put(BaseModels.rover(), Vector3(-2.5, 0.3, 14.5), 20, 0.8)
	_put(BaseModels.cargo_cart(), Vector3(8, 0.3, 17.5), -70)
	_put(BaseModels.helper_bot(), Vector3(3, 0.3, 18))
	_put(BaseModels.crates(3), Vector3(-1, 0.3, 11.5), 40)
	_put(BaseModels.rover(), Vector3(4.5, 0, 2), -30)
	_put(BaseModels.rover(), Vector3(6, 0, -6.5), 75)
	add_child(BaseModels.fence(Vector3(14, 0, 17.5), Vector3(17.5, 0, 15.5)))

	# Cráteres, árboles y rocas.
	_put(BaseModels.crater(3.6, 1), Vector3(-29, -0.3, -3))
	_put(BaseModels.crater(2.6, 2), Vector3(-32.5, -0.4, 4))
	_put(BaseModels.tree(1), Vector3(-8, 0, 15))
	_put(BaseModels.tree(2), Vector3(-9.5, 0, 16.5), 0, 0.7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 14:
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.55, 0.92)
		_put(BaseModels.rock(rng.randf_range(0.3, 0.8), i), Vector3(cos(a) * 34 * d, 0, sin(a) * 22 * d), rng.randf() * 360)

	for i in 40:
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.2, 0.9)
		_put(BaseModels.grass_tuft(i), Vector3(cos(a) * 34 * d, 0, sin(a) * 22 * d), 0, rng.randf_range(0.8, 1.4))

	# Drones en el aire y rocas flotando alrededor.
	_put(BaseModels.drone(), Vector3(19, 9, -15), 20, 1.3)
	_put(BaseModels.drone(), Vector3(33, 8, -7), -30, 1.3)
	_put(BaseModels.drone(), Vector3(16, 4.5, 13), 50, 1.3)
	for p in [Vector3(-40, -12, 14), Vector3(42, -16, 16), Vector3(-44, -4, -8), Vector3(46, -6, -4)]:
		LowPoly.add(self, LowPoly.ico(rng.randf_range(1.0, 2.2), 0.45, int(p.x)), LowPoly.mat(BaseModels.CLIFF_DARK.lightened(0.1)), p)


func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/visual/space_sky.gdshader")
	sm.set_shader_parameter("fondo", Color(0.012, 0.014, 0.045))
	sm.set_shader_parameter("neb1", Color(0.03, 0.05, 0.16))
	sm.set_shader_parameter("neb2", Color(0.1, 0.04, 0.16))
	sm.set_shader_parameter("tam_sol", 2.0)
	sky.sky_material = sm
	env.sky = sky
	# Luz de día clara y suave, con colores vivos.
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.8, 1.0)
	env.ambient_light_energy = 0.62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.ssao_enabled = true
	env.ssao_intensity = 1.4
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.1
	env.glow_intensity = 0.5
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -38, 0)
	sun.light_color = Color(1.0, 0.97, 0.9)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	sun.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(sun)
	# Planeta con anillos al fondo.
	var planet := MeshInstance3D.new()
	planet.mesh = LowPoly.sphere(26.0, 32)
	var pm := ShaderMaterial.new()
	pm.shader = load("res://scripts/visual/planet.gdshader")
	pm.set_shader_parameter("c1", Color(0.85, 0.68, 0.48))
	pm.set_shader_parameter("c2", Color(0.6, 0.42, 0.3))
	pm.set_shader_parameter("atm", Color(1.0, 0.85, 0.7))
	pm.set_shader_parameter("atm_fuerza", 0.5)
	pm.set_shader_parameter("bandas", 9.0)
	planet.material_override = pm
	planet.position = Vector3(-216, -132, -301)
	planet.rotation_degrees = Vector3(18, 0, -18)
	add_child(planet)
	var ring := TorusMesh.new()
	ring.inner_radius = 33.0
	ring.outer_radius = 50.0
	ring.rings = 64
	ring.ring_segments = 4
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.78, 0.66, 0.52, 0.7)
	rm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var ring_mi := MeshInstance3D.new()
	ring_mi.mesh = ring
	ring_mi.material_override = rm
	ring_mi.scale = Vector3(1, 0.02, 1)
	planet.add_child(ring_mi)
	var cam := Camera3D.new()
	cam.fov = 36.0
	cam.far = 2000.0
	add_child(cam)
	if vista == "pie":
		cam.fov = 62.0
		cam.position = Vector3(1.5, 3.2, 9.5)
		cam.look_at(Vector3(-6, 2.2, -6))
	else:
		cam.position = Vector3(5, 47, 60)
		cam.look_at(Vector3(0, -5, 3))
	cam.current = true
