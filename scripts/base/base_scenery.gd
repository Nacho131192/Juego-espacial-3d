class_name BaseScenery
extends RefCounted
## Aspecto de la base: la isla flotante y todo lo que hay sobre ella, montado por
## código con los modelos de BaseModels. Lo que se usa (cama, fábrica, almacén,
## consola, nave y parcelas) sigue en la escena; aquí va el terreno y el decorado.

## La isla: centro y radios. El personaje no puede salir de ella.
const ISLAND_CENTER := Vector3(2, 0, -1)
const ISLAND_RX := 42.0
const ISLAND_RZ := 31.0
## Parte de la isla por la que se puede andar (el borde es irregular).
const WALK_MARGIN := 0.82


## Monta el decorado como hijo "Decorado" de la escena de la base.
static func build(base: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Decorado"
	base.add_child(root)
	var put := func(model: Node3D, pos: Vector3, yaw := 0.0, scale_k := 1.0) -> Node3D:
		model.position = pos
		model.rotation_degrees.y = yaw
		model.scale = Vector3.ONE * scale_k
		root.add_child(model, true)
		return model

	# Isla, con caminos entre la pista, el granero, las máquinas, el huerto y los invernaderos.
	var V := func(x: float, z: float) -> Vector2: return Vector2(x, z) - Vector2(ISLAND_CENTER.x, ISLAND_CENTER.z)
	var paths := [
		[V.call(0, -12), V.call(0, 0), 2.4], [V.call(0, 0), V.call(-12, 2), 2.0], [V.call(0, 0), V.call(-6, 8), 2.0],
		[V.call(0, 0), V.call(4, -1), 2.2], [V.call(4, -1), V.call(20, -6), 2.0], [V.call(-6, 8), V.call(-6, 15), 2.0],
		[V.call(4, -1), V.call(18, -1.5), 1.6], [V.call(-12, 2), V.call(-20, 5), 1.6],
	]
	var spots := [[V.call(0, -16), 11.5], [V.call(-6, 10), 6.5], [V.call(-15, -2), 6.0], [V.call(-5, 20), 10.0],
		[V.call(10.5, 3.6), 9.5], [V.call(24, -9), 5.0]]
	# Donde hay edificios o máquinas no crece la hierba.
	var no_grass := [[V.call(-15, -5), 6.2], [V.call(-22.5, -6.5), 2.3], [V.call(-9, -10), 1.7], [V.call(23, -10), 6.0],
		[V.call(32, -3), 5.2], [V.call(31, -15), 4.7], [V.call(22, 1), 3.4], [V.call(6.5, 21), 2.3], [V.call(10, 19.5), 2.3],
		[V.call(-17, 18.5), 1.9], [V.call(-19.5, 16.5), 1.9], [V.call(2.5, 14.5), 2.9], [V.call(8, -6), 1.9], [V.call(17, -8.5), 1.9],
		[V.call(-33, -9), 5.2], [V.call(37, 9), 4.2]]
	var island := BaseModels.island(ISLAND_RX, ISLAND_RZ, paths, spots, 5, no_grass)
	island.position = ISLAND_CENTER
	root.add_child(island, true)

	# Granja: granero con porche para la cama, silo, molino y cercado con vacas.
	_solid_box(put.call(BaseModels.barn(), Vector3(-15, 0, -5)), Vector3(9, 5, 6), Vector3(0, 2.5, 0))
	put.call(BaseModels.porch(4.6, 4.2), Vector3(-16, 0, 0.6))
	_solid_cyl(put.call(BaseModels.silo(), Vector3(-22.5, 0, -6.5)), 1.5, 6.0)
	_solid_cyl(put.call(BaseModels.windmill(), Vector3(-9, 0, -10), -20), 1.0, 4.0)
	put.call(BaseModels.crates(1), Vector3(-10, 0, -1.5), 20)
	var yard := [Vector3(-27, 0, 4), Vector3(-19, 0, 4), Vector3(-19, 0, 11), Vector3(-27, 0, 11)]
	for i in 4:
		if i != 0:
			root.add_child(BaseModels.fence(yard[i], yard[(i + 1) % 4]), true)
	root.add_child(BaseModels.fence(yard[0], Vector3(-22.5, 0, 4)), true)
	put.call(BaseModels.cow(0), Vector3(-24, 0, 6.5), 110)
	put.call(BaseModels.cow(1), Vector3(-21.5, 0, 9), 40, 0.9)

	# Invernaderos (decorado hasta que sean jugables).
	_solid_cyl(put.call(BaseModels.dome(5.2, 1), Vector3(23, 0, -10)), 5.4, 5.0)
	_solid_cyl(put.call(BaseModels.dome(4.5, 2), Vector3(32, 0, -3), -30), 4.7, 4.5)
	_solid_cyl(put.call(BaseModels.dome(4.0, 3), Vector3(31, 0, -15), 20), 4.2, 4.0)
	put.call(BaseModels.crop_bed("frasco", 5, 2, 1, true), Vector3(22, 0, 1), 8)

	# Complejo industrial, detrás de la fábrica y el almacén.
	_solid_box(put.call(BaseModels.factory(), Vector3(-5, 0, 21), 180), Vector3(13, 5, 6.2), Vector3(-2, 2.5, 0))
	_solid_cyl(put.call(BaseModels.tank(4.2), Vector3(6.5, 0, 21)), 1.7, 5.0)
	_solid_cyl(put.call(BaseModels.tank(3.0), Vector3(10, 0, 19.5)), 1.7, 4.0)
	put.call(BaseModels.machine(), Vector3(-17, 0, 18.5), 150)
	put.call(BaseModels.machine(), Vector3(-19.5, 0, 16.5), 150)
	_solid_cyl(put.call(BaseModels.hub(), Vector3(2.5, 0, 14.5)), 2.4, 2.5)
	root.add_child(BaseModels.conveyor([Vector3(2.5, 0, 16.8), Vector3(1, 0, 19), Vector3(-1.5, 0, 20.5)]), true)
	put.call(BaseModels.solar_array(2, 4), Vector3(12, 0, 12.5), -12)

	# Pista de aterrizaje y vehículos.
	put.call(BaseModels.landing_pad(17.0, 10.5), Vector3(0, 0, -16))
	put.call(BaseModels.cargo_cart(), Vector3(5.5, 0.3, -13), -60)
	put.call(BaseModels.helper_bot(), Vector3(-5, 0.3, -12.5))
	put.call(BaseModels.crates(3), Vector3(-6.5, 0.3, -19), 30)
	_solid_box(put.call(BaseModels.rover(), Vector3(8, 0, -6), -35), Vector3(1.7, 2, 2.8), Vector3(0, 1, 0))
	_solid_box(put.call(BaseModels.rover(), Vector3(17, 0, -8.5), 70), Vector3(1.7, 2, 2.8), Vector3(0, 1, 0))

	# Naturaleza: cráteres, árboles, rocas y matas de hierba.
	put.call(BaseModels.crater(3.6, 1), Vector3(-33, -0.3, -9))
	put.call(BaseModels.crater(2.8, 2), Vector3(37, -0.4, 9))
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for p in [Vector3(-29, 0, -2), Vector3(16, 0, 18), Vector3(-12, 0, 14), Vector3(27, 0, 12), Vector3(-30, 0, 14), Vector3(12, 0, -24)]:
		put.call(BaseModels.tree(rng.randi() % 4), p, 0, rng.randf_range(1.2, 1.9))
	for i in 18:
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.5, 0.9)
		put.call(BaseModels.rock(snappedf(rng.randf_range(0.3, 0.9), 0.1), i % 6),
			ISLAND_CENTER + Vector3(cos(a) * ISLAND_RX * d, 0, sin(a) * ISLAND_RZ * d), rng.randf() * 360.0)

	# Drones en el aire y rocas flotando alrededor de la isla.
	for p in [Vector3(10, 7, -3), Vector3(-9, 8.5, 15), Vector3(26, 6.5, 6)]:
		put.call(BaseModels.drone(), p, rng.randf() * 360.0, 1.3)
	for p in [Vector3(-52, -10, 12), Vector3(55, -14, 14), Vector3(-56, -3, -14), Vector3(58, -5, -10), Vector3(10, -8, 44)]:
		put.call(BaseModels.floating_rock(snappedf(rng.randf_range(1.2, 2.6), 0.1), int(p.x)), p, rng.randf() * 360.0)
	return root


## Cielo estrellado, luz de día suave y el planeta de anillos al fondo.
static func setup_sky(base: Node3D, env: Environment) -> void:
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = load("res://scripts/visual/space_sky.gdshader")
	sm.set_shader_parameter("fondo", Color(0.012, 0.014, 0.045))
	sm.set_shader_parameter("neb1", Color(0.03, 0.05, 0.16))
	sm.set_shader_parameter("neb2", Color(0.1, 0.04, 0.16))
	sm.set_shader_parameter("tam_sol", 2.0)
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.8, 1.0)
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.ssao_intensity = 1.4
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.1
	env.glow_intensity = 0.5
	env.glow_bloom = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	var planet := MeshInstance3D.new()
	planet.name = "PlanetaAnillos"
	planet.mesh = LowPoly.sphere(130.0, 32)
	var pm := ShaderMaterial.new()
	pm.shader = load("res://scripts/visual/planet.gdshader")
	pm.set_shader_parameter("c1", Color(0.85, 0.68, 0.48))
	pm.set_shader_parameter("c2", Color(0.6, 0.42, 0.3))
	pm.set_shader_parameter("atm", Color(1.0, 0.85, 0.7))
	pm.set_shader_parameter("atm_fuerza", 0.5)
	pm.set_shader_parameter("bandas", 9.0)
	planet.material_override = pm
	planet.position = Vector3(-700, 420, -1500)
	planet.rotation_degrees = Vector3(18, 0, -18)
	planet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	base.add_child(planet)
	var ring := TorusMesh.new()
	ring.inner_radius = 165.0
	ring.outer_radius = 250.0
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
	ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	planet.add_child(ring_mi)


## Devuelve la posición más cercana dentro de la zona de la isla por la que se puede andar.
static func clamp_to_island(pos: Vector3) -> Vector3:
	var dx := (pos.x - ISLAND_CENTER.x) / (ISLAND_RX * WALK_MARGIN)
	var dz := (pos.z - ISLAND_CENTER.z) / (ISLAND_RZ * WALK_MARGIN)
	var d := sqrt(dx * dx + dz * dz)
	if d <= 1.0:
		return pos
	return Vector3(ISLAND_CENTER.x + dx / d * ISLAND_RX * WALK_MARGIN, pos.y, ISLAND_CENTER.z + dz / d * ISLAND_RZ * WALK_MARGIN)


# ---------------------------------------------------------------- Colisiones sencillas

static func _solid_box(model: Node3D, size: Vector3, offset: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	_solid(model, shape, offset)


static func _solid_cyl(model: Node3D, radius: float, height: float) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	_solid(model, shape, Vector3(0, height * 0.5, 0))


static func _solid(model: Node3D, shape: Shape3D, offset: Vector3) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = shape
	col.position = offset
	body.add_child(col)
	model.add_child(body)
