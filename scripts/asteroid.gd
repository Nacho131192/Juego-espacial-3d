extends StaticBody3D
## Asteroide con forma irregular generada por código. Se destruye a disparos.

signal destroyed(points: int, where: Vector3)

const ExplosionScript := preload("res://scripts/explosion.gd")
const MESH_VARIANTS := 6
const OrePickupScript := preload("res://scripts/space/ore_pickup.gd")
## Probabilidad de que cada fragmento de un asteroide con mineral raro sea de ese mineral.
const RARE_FRAGMENT_CHANCE := 0.3

# Formas compartidas por todos los asteroides (se generan una sola vez).
static var _meshes: Array[ArrayMesh] = []
static var _material: StandardMaterial3D
## Materiales por mineral (se crean la primera vez que hacen falta).
static var _materials: Dictionary = {}

## Tamaño del asteroide. Asígnalo antes de añadirlo a la escena.
@export var radius := 4.0
## Mineral que da siempre, mineral raro y si este asteroide lo contiene.
@export var common_id := "hierro"
@export var rare_id := "cristal"
@export var has_rare := false

var health := 3
var _spin := Vector3.ZERO

@onready var mesh_instance: MeshInstance3D = $Mesh
@onready var collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("asteroids")
	if _meshes.is_empty():
		_build_meshes()
	mesh_instance.mesh = _meshes.pick_random()
	var mat := _material_for(common_id, rare_id if has_rare else "")
	if mat != null:
		mesh_instance.material_override = mat
	mesh_instance.scale = Vector3(randf_range(0.8, 1.2), randf_range(0.7, 1.1), randf_range(0.8, 1.2)) * radius
	mesh_instance.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)

	var shape := SphereShape3D.new()
	shape.radius = radius * 0.85
	collision.shape = shape

	_spin = Vector3(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4), randf_range(-0.4, 0.4))
	health = int(ceil(radius / 2.0))


func _physics_process(delta: float) -> void:
	mesh_instance.rotation += _spin * delta


func take_damage(amount: int, kind := "combat") -> void:
	if health <= 0:
		return
	health -= amount
	if health <= 0:
		if kind == "mining":
			_spawn_ore()
		var boom = ExplosionScript.new()
		boom.size = radius * 0.8
		boom.color = Color(1.0, 0.7, 0.4)
		boom.position = global_position
		get_parent().add_child(boom)
		destroyed.emit(int(radius) * 5, global_position)
		queue_free()


func _spawn_ore() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var drops := roll_drops(radius, common_id, rare_id, has_rare, rng)
	for id in drops:
		for i in drops[id]:
			var ore = OrePickupScript.new()
			ore.item_id = id
			var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
			ore.position = global_position + dir * radius * 0.5
			ore.drift = dir * rng.randf_range(2.0, 6.0)
			get_parent().add_child(ore)


## Fragmentos que suelta un asteroide: ceil(radio) en total, del mineral común
## y, si lo tiene, del raro.
static func roll_drops(r: float, common: String, rare: String, with_rare: bool, rng: RandomNumberGenerator) -> Dictionary:
	var result := {}
	for i in ceili(r):
		var id := rare if with_rare and rng.randf() < RARE_FRAGMENT_CHANCE else common
		result[id] = int(result.get(id, 0)) + 1
	return result


## Material de la roca: teñida por su mineral común y con vetas brillantes del raro.
## null = la roca gris de siempre (hierro sin mineral raro).
static func _material_for(common: String, rare: String) -> StandardMaterial3D:
	if common == "hierro" and rare == "":
		return null
	var key := common + "|" + rare
	if _materials.has(key):
		return _materials[key]
	var mat := StandardMaterial3D.new()
	var rock := Color(0.42, 0.38, 0.35)
	var c: ItemData = GameState.content.item(common)
	if c != null and common != "hierro":
		rock = rock.lerp(c.color, 0.45)
	mat.albedo_color = rock
	mat.roughness = 0.9
	var ra: ItemData = GameState.content.item(rare)
	if ra != null:
		mat.albedo_color = rock.lerp(ra.color, 0.25)
		mat.roughness = 0.6
		mat.emission_enabled = true
		mat.emission = ra.color
		mat.emission_energy_multiplier = 0.6
	_materials[key] = mat
	return mat


## Deforma una esfera con ruido para obtener rocas con caras planas.
static func _build_meshes() -> void:
	_material = StandardMaterial3D.new()
	_material.albedo_color = Color(0.42, 0.38, 0.35)
	_material.roughness = 0.95

	for i in MESH_VARIANTS:
		var sphere := SphereMesh.new()
		sphere.radius = 1.0
		sphere.height = 2.0
		sphere.radial_segments = 14
		sphere.rings = 9
		var arrays := sphere.get_mesh_arrays()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]

		var noise := FastNoiseLite.new()
		noise.seed = randi()
		noise.frequency = 0.8

		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)  # normales planas: aspecto rocoso
		for idx in indices:
			var v := verts[idx]
			st.add_vertex(v * (1.0 + noise.get_noise_3dv(v * 1.5) * 0.45))
		st.generate_normals()
		var mesh := st.commit()
		mesh.surface_set_material(0, _material)
		_meshes.append(mesh)
