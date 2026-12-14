class_name ModelKit
extends RefCounted
## Juego de constructores para un modelo: una malla por tipo de material
## (mate, metal, cristal y una por cada color de luz). Ver MeshKit.

var mate := MeshKit.new()
var metal := MeshKit.new()
var cristal := MeshKit.new()
var _lights := {}

## Modelos ya construidos en esta sesión (se reutilizan sus mallas).
static var _cache := {}


## Constructor de piezas luminosas de un color.
func luz(col: Color, energy := 2.0) -> MeshKit:
	var key := "%s|%.1f" % [col.to_html(), energy]
	if not _lights.has(key):
		_lights[key] = [MeshKit.new(), col, energy]
	return _lights[key][0]


## Cierra todas las mallas y las cuelga de un nodo nuevo (o de "into").
func build(node_name: String, into: Node3D = null) -> Node3D:
	var n := into
	if n == null:
		n = Node3D.new()
		n.name = node_name
	mate.commit(n, "mate")
	metal.commit(n, "metal")
	cristal.commit(n, "cristal")
	for key in _lights:
		var l: Array = _lights[key]
		(l[0] as MeshKit).commit(n, "luz", l[1], l[2])
	return n


## Devuelve una copia del modelo "key" (comparte las mallas); lo construye la primera vez.
static func cached(key: String, builder: Callable) -> Node3D:
	key = "%d|%s" % [MeshKit.quality(), key]
	if not _cache.has(key):
		_cache[key] = builder.call()
	return (_cache[key] as Node3D).duplicate()


static func clear_cache() -> void:
	for key in _cache:
		(_cache[key] as Node3D).free()
	_cache.clear()


## Orientación de una pieza pegada a una pared: X a lo largo, Y arriba, Z hacia fuera.
static func wall_xf(pos: Vector3, out: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP.cross(out), Vector3.UP, out), pos)


## Triángulos de un nodo y sus hijos (para medir el presupuesto).
static func count_triangles(node: Node) -> int:
	var total := 0
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			total += _surface_tris(node.mesh.surface_get_arrays(s))
	elif node is MultiMeshInstance3D and node.multimesh != null and node.multimesh.mesh != null:
		total += _surface_tris(node.multimesh.mesh.surface_get_arrays(0)) * node.multimesh.instance_count
	for c in node.get_children():
		total += count_triangles(c)
	return total


static func _surface_tris(arr: Array) -> int:
	var idx = arr[Mesh.ARRAY_INDEX]
	if idx != null and idx.size() > 0:
		return idx.size() / 3
	return (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
