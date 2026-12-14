extends "res://scripts/space/space_flight.gd"
## Sistema estelar genérico: se monta a partir de su ficha (SystemData).
## La identidad viene de la ficha; la semilla de la partida varía los detalles.

const AsteroidScene := preload("res://scenes/asteroid.tscn")
const EnemyScene := preload("res://scenes/enemy.tscn")
const StationBody := preload("res://scenes/space/station_body.tscn")
const SkyShader := preload("res://scripts/visual/space_sky.gdshader")
const PlanetShader := preload("res://scripts/visual/planet.gdshader")
const DestinationScript := preload("res://scripts/space/destination.gd")
const GalaxyMapScript := preload("res://scripts/ui/galaxy_map.gd")

## Al llegar de un salto, distancia a la superficie del planeta más cercano.
const ARRIVAL_GAP := 2500.0
## La nave sale de una estación a esta distancia de su centro.
const STATION_EXIT := Vector3(0, 0, 180)
## Radio visual de la estrella según su tipo.
const STAR_RADIUS := {
	"enana_roja": 250.0, "enana_naranja": 300.0, "enana_blanca": 150.0, "amarilla": 450.0,
	"blanca": 500.0, "azul": 600.0, "gigante_amarilla": 900.0, "gigante_roja": 1100.0,
}
const CAMERA_FAR := 60000.0

var data: SystemData
var rng := RandomNumberGenerator.new()

@onready var bodies: Node3D = $Bodies
@onready var asteroids: Node3D = $Asteroids


func _ready() -> void:
	data = GameState.current_system()
	rng.seed = layout_seed()
	super()
	player.camera.far = CAMERA_FAR


## Semilla de la disposición: la misma partida y el mismo sistema dan lo mismo.
func layout_seed() -> int:
	return hash([GameState.galaxy_seed, GameState.system_id])


## Para recargar hay que acercarse a la estrella: a menos de esta distancia de su superficie.
const RECHARGE_GAP := 1500.0


func has_star() -> bool:
	return true


func recharge_radius() -> float:
	return float(STAR_RADIUS.get(data.star_type, 450.0)) + RECHARGE_GAP


func star_position() -> Vector3:
	return Vector3.ZERO


func nearest_planet() -> PlanetData:
	var best: PlanetData = null
	for p: PlanetData in data.planets:
		if best == null or p.position.length() < best.position.length():
			best = p
	return best


## Al llegar de un salto: junto al planeta más cercano a la estrella, del lado de la estrella, mirándolo.
func arrival_point() -> Transform3D:
	var planet := nearest_planet()
	if planet == null:
		var pos := Vector3(0, 0, 4000)
		return Transform3D(Basis.looking_at(-pos, Vector3.UP), pos)
	var to_star := (star_position() - planet.position).normalized()
	var pos := planet.position + to_star * (planet.radius + ARRIVAL_GAP)
	return Transform3D(Basis.looking_at(planet.position - pos, Vector3.UP), pos)


func spawn_point() -> Transform3D:
	match GameState.arrival:
		"jump":
			return arrival_point()
		"station":
			var st := GameState.current_station()
			if st != null:
				var pos := st.position + STATION_EXIT
				return Transform3D(Basis.looking_at(pos - st.position, Vector3.UP), pos)
	if GameState.ship_position != Vector3.ZERO:
		var pos := GameState.ship_position
		return Transform3D(Basis.looking_at(star_position() - pos + Vector3(0, 0.01, 0), Vector3.UP), pos)
	return arrival_point()


func build_content() -> void:
	_build_environment()
	_build_star()
	for p: PlanetData in data.planets:
		_build_planet(p)
	for b: BeltData in data.belts:
		_build_belt(b)
	for st: StationData in data.stations:
		_build_station(st)
	_spawn_pirates()


# ---------------------------------------------------------------- Montaje

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	sm.shader = SkyShader
	sm.set_shader_parameter("fondo", data.sky_fondo)
	sm.set_shader_parameter("neb1", data.sky_neb1)
	sm.set_shader_parameter("neb2", data.sky_neb2)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.3, 0.5, 1.0)
	env.ambient_light_energy = 0.12
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.0
	env.glow_intensity = 0.9
	env.glow_bloom = 0.04
	env.ssao_enabled = true
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.15
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	# Contraluz fría, sin disco en el cielo.
	var fill := DirectionalLight3D.new()
	fill.light_color = Color(0.3, 0.5, 1.0)
	fill.light_energy = 0.35
	fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	fill.rotation_degrees = Vector3(20, -40, 0)
	add_child(fill)


func _build_star() -> void:
	var r: float = STAR_RADIUS.get(data.star_type, 450.0)
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = 32
	mesh.rings = 16
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = data.star_color * 4.0
	mat.disable_fog = true
	var star := MeshInstance3D.new()
	star.name = "Star"
	star.mesh = mesh
	star.material_override = mat
	star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star.position = star_position()
	bodies.add_child(star)
	var star_text: String = GalaxyMapScript.STAR_TEXT.get(data.star_type, data.star_type)
	var star_detail := star_text.left(1).to_upper() + star_text.substr(1)
	if GameState.galaxy.can_recharge(data.id):
		star_detail += " · recarga células acercándote"
	_add_destination(star_position(), "Estrella de %s" % data.display_name, r, "estrella", star_detail)
	# El sol ilumina desde la estrella hacia la zona de llegada.
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.light_color = data.star_color
	sun.light_energy = 2.4
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 600.0
	add_child(sun)
	var toward := arrival_point().origin - star_position()
	if toward.length() > 1.0:
		sun.basis = Basis.looking_at(toward.normalized(), Vector3.UP if absf(toward.normalized().y) < 0.99 else Vector3.FORWARD)


func _build_planet(p: PlanetData) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = p.radius
	mesh.height = p.radius * 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	var mat := ShaderMaterial.new()
	mat.shader = PlanetShader
	mat.set_shader_parameter("c1", p.color_a)
	mat.set_shader_parameter("c2", p.color_b)
	var body := StaticBody3D.new()
	body.name = p.display_name
	body.position = p.position
	body.collision_layer = 4
	body.collision_mask = 0
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.rotation_degrees = Vector3(rng.randf_range(-25, 25), rng.randf_range(0, 360), 0)
	body.add_child(mi)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = p.radius
	shape.shape = sphere
	body.add_child(shape)
	bodies.add_child(body)
	_add_destination(p.position, p.display_name, p.radius, "planeta",
		"Planeta %s" % GalaxyMapScript.KIND_TEXT.get(p.kind, p.kind))


func _build_belt(b: BeltData) -> void:
	for i in b.count:
		var pos: Vector3
		if b.kind == "anillo":
			var a := rng.randf_range(0.0, TAU)
			var r := rng.randf_range(b.size.z, b.size.x)
			pos = b.center + Vector3(cos(a) * r, rng.randf_range(-0.5, 0.5) * b.size.y, sin(a) * r)
		else:
			pos = b.center + Vector3(rng.randf_range(-0.5, 0.5) * b.size.x,
				rng.randf_range(-0.5, 0.5) * b.size.y, rng.randf_range(-0.5, 0.5) * b.size.z)
		var a = AsteroidScene.instantiate()
		a.radius = rng.randf_range(2.0, 6.0) if rng.randf() < 0.85 else rng.randf_range(8.0, 14.0)
		a.common_id = b.common_id
		a.rare_id = b.rare_id
		a.has_rare = rng.randf() < b.rare_chance
		a.position = pos
		asteroids.add_child(a)
	_add_destination(b.center, b.display_name, 0.0, "cinturon",
		"Cinturón · " + ", ".join(GalaxyMapScript.belt_minerals(b)))


func _build_station(st: StationData) -> void:
	var body = StationBody.instantiate()
	body.name = st.id
	body.position = st.position
	var zone = body.get_node("DockZone")
	zone.label = st.display_name
	zone.station_id = st.id
	zone.exit_point = st.position + STATION_EXIT
	bodies.add_child(body)


## Marcador de destino (supercrucero y panel), sin zona de atraque.
func _add_destination(pos: Vector3, label: String, radius: float, kind := "", detail := "") -> void:
	var m := DestinationScript.new()
	m.name = "Destino_" + label
	m.position = pos
	m.label = label
	m.radius = radius
	m.kind = kind
	m.detail = detail
	m.add_to_group("destinations")
	bodies.add_child(m)


func _spawn_pirates() -> void:
	var n := GameState.pirates_alive(data.pirate_count)
	for i in n:
		var e = EnemyScene.instantiate()
		var angle := TAU * i / maxi(data.pirate_count, 1)
		var pos := data.danger_center + Vector3(cos(angle), 0, sin(angle)) * 200.0
		e.home = data.danger_center
		e.target = player
		e.transform = Transform3D(Basis.looking_at(data.danger_center - pos + Vector3(0, 0.01, 0)), pos)
		add_pirate(e)
