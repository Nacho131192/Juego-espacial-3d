class_name LowPoly
extends RefCounted
## Piezas básicas para modelar por código en bajo poligonaje (guía de estilo):
## materiales de color plano, mallas facetadas y ayudas para colocar piezas.

static var _mats: Dictionary = {}


## Material de color plano. Se reutiliza si ya existe uno igual.
static func mat(color: Color, metallic := 0.0, roughness := 0.8, emission := 0.0) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%.2f" % [color.to_html(), metallic, roughness, emission]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	if color.a < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = Color(color.r, color.g, color.b)
		m.emission_energy_multiplier = emission
	_mats[key] = m
	return m


## Añade una pieza (malla + material) a un nodo y la devuelve.
static func add(parent: Node, mesh: Mesh, material: Material, pos := Vector3.ZERO,
		rot_deg := Vector3.ZERO, scale := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = material
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scale
	parent.add_child(mi)
	return mi


static func box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m


static func cyl(top: float, bottom: float, height: float, sides := 10) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = height
	m.radial_segments = sides
	m.rings = 1
	return m


static func sphere(radius: float, segments := 12, hemisphere := false) -> SphereMesh:
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius if hemisphere else radius * 2.0
	m.is_hemisphere = hemisphere
	m.radial_segments = segments
	m.rings = maxi(segments / 2, 3)
	return m


## Malla facetada a partir de triángulos [a, b, c, punto_interior]: cada cara se orienta
## hacia fuera del punto interior. "colors" (opcional) da un color por triángulo.
static func mesh_from(tris: Array, colors: Array = []) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in tris.size():
		var t: Array = tris[i]
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var n := (b - a).cross(c - a)
		if n.length_squared() < 1e-12:
			continue
		n = n.normalized()
		if n.dot((a + b + c) / 3.0 - (t[3] as Vector3)) < 0.0:
			var tmp := b
			b = c
			c = tmp
			n = -n
		if not colors.is_empty():
			st.set_color(colors[i])
		st.set_normal(n)
		# Godot dibuja como cara frontal la que se ve en sentido horario.
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	return st.commit()


## Material que toma el color de los vértices (para terrenos y mallas con varias zonas).
static func vertex_mat(roughness := 0.95) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	# Los colores de vértice se dan como colores normales (sRGB), no lineales.
	m.vertex_color_is_srgb = true
	m.roughness = roughness
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m


## Une secciones (anillos de puntos con el mismo número de vértices) en una piel de triángulos.
static func loft(sections: Array, caps := true) -> Array:
	var tris := []
	var n: int = (sections[0] as PackedVector3Array).size()
	var centers := []
	for s in sections:
		var c := Vector3.ZERO
		for p in s:
			c += p
		centers.append(c / n)
	for k in sections.size() - 1:
		var s0: PackedVector3Array = sections[k]
		var s1: PackedVector3Array = sections[k + 1]
		var cc: Vector3 = (centers[k] + centers[k + 1]) * 0.5
		for i in n:
			var j := (i + 1) % n
			tris.append([s0[i], s0[j], s1[j], cc])
			tris.append([s0[i], s1[j], s1[i], cc])
	if caps:
		for k in [0, sections.size() - 1]:
			var s: PackedVector3Array = sections[k]
			var c: Vector3 = centers[k]
			var other: Vector3 = centers[1] if k == 0 else centers[k - 1]
			var inside := c + (other - c).normalized() * 0.01
			for i in n:
				tris.append([c, s[i], s[(i + 1) % n], inside])
	return tris


## Prisma: un contorno 2D (en el plano XY) estirado a lo largo de Z, centrado.
static func prism(outline: PackedVector2Array, depth: float) -> ArrayMesh:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for p in outline:
		a.append(Vector3(p.x, p.y, -depth * 0.5))
		b.append(Vector3(p.x, p.y, depth * 0.5))
	return mesh_from(loft([a, b]))


## Triángulos de una icoesfera de una subdivisión, deformada con ruido (rocas, copas, arbustos).
static func ico_tris(radius: float, roughness := 0.0, seed_value := 0, shape := Vector3.ONE) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
		Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var f := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var faces := []
	for c in f:
		var a: Vector3 = (v[c[0]] as Vector3).normalized()
		var b: Vector3 = (v[c[1]] as Vector3).normalized()
		var d: Vector3 = (v[c[2]] as Vector3).normalized()
		var ab := ((a + b) * 0.5).normalized()
		var bd := ((b + d) * 0.5).normalized()
		var da := ((d + a) * 0.5).normalized()
		faces.append_array([[a, ab, da], [b, bd, ab], [d, da, bd], [ab, bd, da]])
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.9
	var tris := []
	for c in faces:
		var tri := []
		for p: Vector3 in c:
			tri.append(p * radius * (1.0 + roughness * noise.get_noise_3dv(p * 1.7)) * shape)
		tri.append(Vector3.ZERO)
		tris.append(tri)
	return tris


static func ico(radius: float, roughness := 0.0, seed_value := 0, shape := Vector3.ONE) -> ArrayMesh:
	return mesh_from(ico_tris(radius, roughness, seed_value, shape))


## Barra fina entre dos puntos (armazones, tuberías, patas).
static func bar(parent: Node, a: Vector3, b: Vector3, thickness: float, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = box(Vector3(thickness, thickness, a.distance_to(b)))
	mi.material_override = material
	parent.add_child(mi)
	mi.position = (a + b) * 0.5
	var dir := (b - a).normalized()
	mi.basis = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT)
	return mi
