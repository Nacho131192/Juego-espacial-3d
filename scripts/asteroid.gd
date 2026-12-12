extends StaticBody3D
## Asteroide con forma irregular generada por código. Se destruye a disparos.

signal destroyed(points: int, where: Vector3)

const ExplosionScript := preload("res://scripts/explosion.gd")
const MESH_VARIANTS := 6

# Formas compartidas por todos los asteroides (se generan una sola vez).
static var _meshes: Array[ArrayMesh] = []
static var _material: StandardMaterial3D

## Tamaño del asteroide. Asígnalo antes de añadirlo a la escena.
@export var radius := 4.0

var health := 3
var _spin := Vector3.ZERO

@onready var mesh_instance: MeshInstance3D = $Mesh
@onready var collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group("asteroids")
	if _meshes.is_empty():
		_build_meshes()
	mesh_instance.mesh = _meshes.pick_random()
	mesh_instance.scale = Vector3(randf_range(0.8, 1.2), randf_range(0.7, 1.1), randf_range(0.8, 1.2)) * radius
	mesh_instance.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)

	var shape := SphereShape3D.new()
	shape.radius = radius * 0.85
	collision.shape = shape

	_spin = Vector3(randf_range(-0.4, 0.4), randf_range(-0.4, 0.4), randf_range(-0.4, 0.4))
	health = int(ceil(radius / 2.0))


func _physics_process(delta: float) -> void:
	mesh_instance.rotation += _spin * delta


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	if health <= 0:
		var boom = ExplosionScript.new()
		boom.size = radius * 0.8
		boom.color = Color(1.0, 0.7, 0.4)
		boom.position = global_position
		get_parent().add_child(boom)
		destroyed.emit(int(radius) * 5, global_position)
		queue_free()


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
