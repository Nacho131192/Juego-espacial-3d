class_name NatureModels
extends RefCounted
## Modelos de alto detalle del terreno: isla, acantilado, hierba, árboles y rocas.

const UP := Vector3.UP


# ================================================================ ISLA

class Terrain:
	var rx: float
	var rz: float
	var paths: Array
	var spots: Array
	var noise := FastNoiseLite.new()
	var rim_noise := FastNoiseLite.new()
	var fine := FastNoiseLite.new()

	func _init(p_rx: float, p_rz: float, p_paths: Array, p_spots: Array, seed_value: int) -> void:
		rx = p_rx
		rz = p_rz
		paths = p_paths
		spots = p_spots
		noise.seed = seed_value
		noise.frequency = 0.045
		rim_noise.seed = seed_value + 7
		rim_noise.frequency = 0.9
		fine.seed = seed_value + 19
		fine.frequency = 0.5
		fine.fractal_octaves = 3

	func k_at(a: float) -> float:
		var c := cos(a)
		var s := sin(a)
		return 1.0 + 0.11 * rim_noise.get_noise_2d(c * 2.4, s * 2.4) + 0.035 * rim_noise.get_noise_2d(c * 9.0 + 30.0, s * 9.0) \
			+ 0.012 * rim_noise.get_noise_2d(c * 30.0, s * 30.0 + 70.0)

	func rim(a: float) -> Vector2:
		var k := k_at(a)
		return Vector2(cos(a) * rx * k, sin(a) * rz * k)

	func edge(p: Vector2) -> float:
		return Vector2(p.x / rx, p.y / rz).length() / k_at(atan2(p.y / rz, p.x / rx))

	func dirt(pos: Vector2) -> float:
		var k := noise.get_noise_2d(pos.x * 3.0, pos.y * 3.0) * 0.5 + 0.5
		var d := 0.0
		for path in paths:
			var a: Vector2 = path[0]
			var b: Vector2 = path[1]
			var t := clampf((pos - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			d = maxf(d, 1.0 - smoothstep(float(path[2]) * 0.85, float(path[2]) * 1.25, pos.distance_to(a + (b - a) * t) + k * 0.6))
		for spot in spots:
			d = maxf(d, 1.0 - smoothstep(float(spot[1]) * 0.8, float(spot[1]) * 1.1, pos.distance_to(spot[0]) + k))
		return d

	func height(p: Vector2, e: float, d: float) -> float:
		return noise.get_noise_2d(p.x, p.y) * 0.5 * smoothstep(0.55, 1.0, e) - 0.6 * smoothstep(0.9, 1.0, e) \
			+ fine.get_noise_2d(p.x, p.y) * 0.07 * (1.0 - d * 0.6) - 0.07 * d

	func color(p: Vector2, e: float, d: float) -> Color:
		var k := noise.get_noise_2d(p.x * 3.0, p.y * 3.0) * 0.5 + 0.5
		var c := BaseModels.GRASS.lerp(BaseModels.GRASS_DARK, k)
		c = c.lerp(Color(0.55, 0.6, 0.28), clampf(fine.get_noise_2d(p.x * 0.35 + 50.0, p.y * 0.35) * 1.4, 0.0, 0.5))
		var soil := BaseModels.DIRT.lerp(BaseModels.DIRT_DARK, k * 0.6)
		soil = soil.lerp(BaseModels.DIRT_DARK, clampf(fine.get_noise_2d(p.x * 2.0, p.y * 2.0 + 90.0), 0.0, 0.35))
		# Franja de hierba pisada en el borde de la tierra.
		c = c.lerp(BaseModels.GRASS_DARK.lerp(BaseModels.DIRT_DARK, 0.45), smoothstep(0.02, 0.4, d) * (1.0 - smoothstep(0.4, 0.75, d)))
		c = c.lerp(soil, smoothstep(0.35, 0.75, d))
		return c.lerp(BaseModels.CLIFF.lerp(BaseModels.DIRT_DARK, k * 0.4), smoothstep(0.88, 0.99, e))


## Matas de hierba de la isla según la calidad (cada mata son 72 triángulos en alta).
const GRASS_COUNT := [5000, 20000, 46000]


## Isla flotante de alto detalle. "paths" son tramos [Vector2 a, Vector2 b, ancho] y "dirt_spots"
## círculos [Vector2 centro, radio] de tierra; en "no_grass" (círculos iguales) no crece hierba.
static func island(radius_x := 34.0, radius_z := 23.0, paths: Array = [], dirt_spots: Array = [], seed_value := 5,
		no_grass: Array = []) -> Node3D:
	var step: float = MeshKit.pick(0.8, 0.5, 0.3)
	var grass_count: int = GRASS_COUNT[MeshKit.quality()]
	var root := Node3D.new()
	root.name = "Isla"
	var T := Terrain.new(radius_x, radius_z, paths, dirt_spots, seed_value)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 31 + 3

	# --- Parte de arriba: rejilla fina y algo irregular, recortada contra el borde.
	var top: MeshKit = MeshKit.new()
	var half_x := radius_x * 1.22
	var half_z := radius_z * 1.22
	var nx := int(ceil(half_x * 2.0 / step))
	var nz := int(ceil(half_z * 2.0 / step))
	var pos := []
	var raw := PackedFloat32Array()
	var dirt := PackedFloat32Array()
	for i in nx + 1:
		for j in nz + 1:
			var p := Vector2(-half_x + i * step + rng.randf_range(-0.16, 0.16) * step * 2.0, -half_z + j * step + rng.randf_range(-0.16, 0.16) * step * 2.0)
			var e := T.edge(p)
			raw.append(e)
			if e > 1.0:
				p /= e
			var ee := minf(e, 1.0)
			var d := T.dirt(p)
			dirt.append(d)
			pos.append(Vector3(p.x, T.height(p, ee, d), p.y))
	var w := nz + 1
	for i in nx:
		for j in nz:
			var ia := i * w + j
			var ib := (i + 1) * w + j
			var ic := (i + 1) * w + j + 1
			var id := i * w + j + 1
			if raw[ia] > 1.0 and raw[ib] > 1.0 and raw[ic] > 1.0 and raw[id] > 1.0:
				continue
			var quads := [[ia, ib, ic], [ia, ic, id]] if (i + j) % 2 == 0 else [[ia, ib, id], [ib, ic, id]]
			for t in quads:
				var a: Vector3 = pos[t[0]]
				var b: Vector3 = pos[t[1]]
				var c: Vector3 = pos[t[2]]
				var mid := (a + b + c) / 3.0
				var mp := Vector2(mid.x, mid.z)
				var d: float = (dirt[t[0]] + dirt[t[1]] + dirt[t[2]]) / 3.0
				var col := T.color(mp, minf((raw[t[0]] + raw[t[1]] + raw[t[2]]) / 3.0, 1.0), d)
				top.flat(a, b, c, mid - UP, top.vary(col, 0.022))
	top.commit(root, "mate")

	# --- Acantilado: estratos, vetas y repisas; se cierra hacia el fondo.
	var cliff: MeshKit = MeshKit.new()
	var segs: int = MeshKit.pick(220, 420, 760)
	var levels: int = MeshKit.pick(18, 32, 56)
	var depth := 23.0
	var strata := FastNoiseLite.new()
	strata.seed = seed_value + 3
	strata.frequency = 0.22
	strata.fractal_octaves = 4
	var under := func(i: int, l: int) -> Vector3:
		var a := TAU * (i % segs) / segs
		var r := T.rim(a)
		var y0 := T.height(r, 1.0, 0.0)
		if l == 0:
			return Vector3(r.x * 0.972, y0 - 0.1, r.y * 0.972)
		if l == 1:
			return Vector3(r.x, y0 + 0.02, r.y)
		var f := float(l - 1) / (levels - 1)
		var y := y0 - f * depth
		var shape := pow(maxf(1.0 - f * f, 0.0), 0.6)
		var disp := 0.1 * strata.get_noise_3d(r.x * 0.5, y * 1.6, r.y * 0.5) + 0.05 * strata.get_noise_3d(r.x * 2.0, y * 5.0 + 40.0, r.y * 2.0) \
			+ 0.035 * sin(y * 1.7 + 3.0 * strata.get_noise_2d(r.x * 0.2, r.y * 0.2))
		var kk := shape * (1.0 + disp * (0.4 + 0.6 * minf(f * 6.0, 1.0)))
		return Vector3(r.x * kk, y - 1.2 * strata.get_noise_2d(i * 0.05, l * 0.9) * f, r.y * kk)
	var grid := []
	for l in levels + 1:
		var row := PackedVector3Array()
		for i in segs:
			row.append(under.call(i, l))
		grid.append(row)
	for l in levels:
		var r0: PackedVector3Array = grid[l]
		var r1: PackedVector3Array = grid[l + 1]
		for i in segs:
			var j := (i + 1) % segs
			var quads := [[r0[i], r0[j], r1[j]], [r0[i], r1[j], r1[i]]] if (i + l) % 2 == 0 else [[r0[i], r0[j], r1[i]], [r0[j], r1[j], r1[i]]]
			for t in quads:
				var mid: Vector3 = (t[0] + t[1] + t[2]) / 3.0
				var f := float(l) / levels
				var band := sin(mid.y * 2.1 + 4.0 * strata.get_noise_2d(mid.x * 0.3, mid.z * 0.3)) * 0.5 + 0.5
				var col := BaseModels.CLIFF.lerp(BaseModels.CLIFF_DARK, band * 0.75 + 0.25 * (strata.get_noise_3dv(mid * 1.5) * 0.5 + 0.5))
				col = col.lerp(BaseModels.DIRT_DARK.darkened(0.3), f * 0.85)
				if l <= 1:
					col = BaseModels.GRASS_DARK.lerp(BaseModels.DIRT_DARK, 0.25)
				elif l <= 3:
					col = BaseModels.DIRT_DARK.lerp(BaseModels.CLIFF, (l - 2) * 0.4)
				cliff.flat(t[0], t[1], t[2], Vector3(mid.x * 0.5, mid.y, mid.z * 0.5), cliff.vary(col, 0.03))
	# Rocas incrustadas en la pared y colgando por debajo.
	for i in int(MeshKit.pick(60, 120, 220)):
		var gi := rng.randi() % segs
		var gl := rng.randi_range(3, levels - 3)
		var p: Vector3 = (grid[gl] as PackedVector3Array)[gi]
		var f := float(gl) / levels
		var squash := Vector3(rng.randf_range(0.8, 1.3), rng.randf_range(0.6, 1.5 + f), rng.randf_range(0.8, 1.3))
		cliff.rock(Transform3D(Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 6.0, 0)).scaled(squash), p * Vector3(0.97, 1, 0.97)),
			rng.randf_range(0.6, 2.4), 0.4, i, BaseModels.CLIFF.lerp(BaseModels.CLIFF_DARK, rng.randf()).lerp(BaseModels.DIRT_DARK.darkened(0.3), f * 0.8), 2)
	cliff.commit(root, "mate")

	# --- Hierba: miles de matas de varias hojas, solo donde no hay tierra.
	var tuft: MeshKit = MeshKit.new()
	var blades: int = MeshKit.pick(5, 7, 9)
	var bsegs: int = MeshKit.pick(2, 3, 4)
	for b in blades:
		var ang := TAU * b / blades + rng.randf() * 0.6
		var lean := Vector3(cos(ang), 0, sin(ang))
		var side := UP.cross(lean) * 0.022
		var hgt := rng.randf_range(0.2, 0.42)
		var base := lean * 0.03
		var pts := []
		for s in bsegs + 1:
			var t := float(s) / bsegs
			pts.append(base + lean * (0.16 * t * t) + UP * (hgt * t))
		for s in bsegs:
			var w0 := 1.0 - float(s) / bsegs
			var w1 := 1.0 - float(s + 1) / bsegs
			var c0 := BaseModels.GRASS_DARK.lerp(BaseModels.LEAF_LIGHT, float(s) / bsegs)
			var nn := (UP * 0.8 + lean * 0.2).normalized()
			tuft.tri(pts[s] - side * w0, pts[s] + side * w0, pts[s + 1] + side * w1, nn, nn, nn, c0)
			tuft.tri(pts[s] - side * w0, pts[s + 1] + side * w1, pts[s + 1] - side * w1, nn, nn, nn, c0)
	var tuft_mesh: Mesh = tuft.st.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = tuft_mesh
	var xfs := []
	var cols := []
	var tries := 0
	while xfs.size() < grass_count and tries < grass_count * 6:
		tries += 1
		var p := Vector2(rng.randf_range(-half_x, half_x), rng.randf_range(-half_z, half_z))
		var e := T.edge(p)
		if e > 0.95:
			continue
		var d := T.dirt(p)
		if d > 0.3:
			continue
		var blocked := false
		for zone in no_grass:
			if p.distance_to(zone[0]) < float(zone[1]):
				blocked = true
				break
		if blocked:
			continue
		# Más densa en manchas, para que no quede uniforme.
		if T.fine.get_noise_2d(p.x * 0.6 + 20.0, p.y * 0.6) < rng.randf_range(-0.5, 0.25):
			continue
		var s := rng.randf_range(0.7, 1.7)
		xfs.append(Transform3D(Basis(UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s)), Vector3(p.x, T.height(p, e, d) - 0.01, p.y)))
		var g := rng.randf_range(0.75, 1.15)
		cols.append(Color(g * rng.randf_range(0.85, 1.1), g, g * rng.randf_range(0.7, 1.0)))
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
		mm.set_instance_color(i, cols[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Hierba"
	mmi.multimesh = mm
	var gm := StandardMaterial3D.new()
	gm.vertex_color_use_as_albedo = true
	gm.vertex_color_is_srgb = true
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	gm.roughness = 1.0
	gm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mmi.material_override = gm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mmi)

	# --- Guijarros en los caminos y flores entre la hierba.
	var small: MeshKit = MeshKit.new()
	var placed := 0
	tries = 0
	var pebbles: int = MeshKit.pick(0, 900, 2600)
	var flowers: int = MeshKit.pick(150, 500, 1400)
	while placed < pebbles and tries < 40000:
		tries += 1
		var p := Vector2(rng.randf_range(-half_x, half_x), rng.randf_range(-half_z, half_z))
		var e := T.edge(p)
		if e > 0.97:
			continue
		var d := T.dirt(p)
		if d < 0.55 or d > 0.97:
			continue
		var r := rng.randf_range(0.03, 0.11)
		small.rock(Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * 6.0, rng.randf())).scaled(Vector3(1, 0.6, 1)), Vector3(p.x, T.height(p, e, d) + r * 0.2, p.y)),
			r, 0.3, placed, BaseModels.ROCK.lerp(BaseModels.DIRT_DARK, rng.randf() * 0.6), 2)
		placed += 1
	placed = 0
	tries = 0
	var petals := [Color(0.95, 0.9, 0.5), Color(0.92, 0.6, 0.85), Color(0.95, 0.95, 0.98), Color(0.6, 0.7, 1.0)]
	while placed < flowers and tries < 60000:
		tries += 1
		var p := Vector2(rng.randf_range(-half_x, half_x), rng.randf_range(-half_z, half_z))
		var e := T.edge(p)
		if e > 0.93 or T.dirt(p) > 0.15:
			continue
		var o := Vector3(p.x, T.height(p, e, 0.0), p.y)
		var hgt := rng.randf_range(0.18, 0.34)
		small.tube(o, o + Vector3(0, hgt, 0), 0.008, BaseModels.LEAF, 4)
		var pc: Color = petals[rng.randi() % petals.size()]
		for q in 5:
			var ang := TAU * q / 5.0
			small.ball(o + Vector3(cos(ang) * 0.035, hgt, sin(ang) * 0.035), 0.026, pc, 6, Vector3(1, 0.45, 1))
		small.ball(o + Vector3(0, hgt + 0.008, 0), 0.02, Color(0.98, 0.78, 0.2), 6)
		placed += 1
	small.commit(root, "mate")
	return root


# ================================================================ ÁRBOLES, ROCAS Y CRÁTERES

## Abeto: tronco con corteza y raíces, y pisos de ramas que caen, más claras en la punta.
static func tree(seed_value := 0) -> Node3D:
	var k := ModelKit.new()
	var m := k.mate
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 97 + 11
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 1.3
	# Tronco.
	var tn: int = MeshKit.sides_for(16)
	var trunk := []
	var th := 3.1
	for s in 12:
		var f := s / 11.0
		var ring := PackedVector3Array()
		for i in tn:
			var a := TAU * i / tn
			var r := lerpf(0.2, 0.04, f) * (1.0 + 0.12 * noise.get_noise_2d(a * 3.0, f * 9.0))
			r += 0.13 * maxf(0.0, 1.0 - f * 7.0) * (0.5 + 0.5 * cos(a * 4.0 + seed_value))
			ring.append(Vector3(cos(a) * r, f * th, sin(a) * r))
		trunk.append(ring)
	var bark := func(s: int, i: int) -> Color:
		return BaseModels.WOOD.darkened(0.12 + 0.14 * (noise.get_noise_2d(i * 2.0, s * 1.5) * 0.5 + 0.5))
	m.loft(Transform3D.IDENTITY, trunk, BaseModels.WOOD, true, bark)
	# Pisos de ramas.
	var tiers: int = MeshKit.pick(5, 8, 10)
	for t in tiers:
		var f := float(t) / (tiers - 1)
		var y := lerpf(0.85, 2.7, f)
		var reach := lerpf(1.0, 0.28, pow(f, 0.85))
		var boughs: int = int(lerpf(float(MeshKit.pick(9, 14, 20)), 8.0, f))
		for b in boughs:
			var ang := TAU * (b + (t % 2) * 0.5) / boughs + rng.randf_range(-0.12, 0.12)
			var dir := Vector3(cos(ang), 0, sin(ang))
			var side := UP.cross(dir)
			var length := reach * rng.randf_range(0.85, 1.15)
			var droop := rng.randf_range(0.42, 0.56)
			var secs := []
			var ns: int = MeshKit.pick(4, 6, 8)
			for s in ns + 1:
				var u := float(s) / ns
				var c := dir * (length * u) + UP * (y + 0.05 * sin(u * PI) - droop * length * u * u)
				var w := 0.62 * length * sin(PI * pow(u, 0.55)) * (0.3 + 0.7 * (1.0 - u)) + 0.012
				var h := w * 0.3 + 0.01
				secs.append(PackedVector3Array([c + side * w, c + side * w * 0.5 + UP * h, c - side * w * 0.5 + UP * h, c - side * w,
					c - side * w * 0.45 - UP * h * 0.55, c + side * w * 0.45 - UP * h * 0.55]))
			var tone := rng.randf_range(0.0, 0.35)
			for s in ns:
				var c0 := BaseModels.LEAF.darkened(0.32).lerp(BaseModels.LEAF_LIGHT, clampf(pow(float(s) / ns, 1.4) * 0.95 + tone * 0.3, 0.0, 1.0))
				var s0: PackedVector3Array = secs[s]
				var s1: PackedVector3Array = secs[s + 1]
				var mid := (s0[0] + s0[3] + s1[0] + s1[3]) * 0.25
				for i in 6:
					var j := (i + 1) % 6
					m.flat(s0[i], s0[j], s1[j], mid, m.vary(c0, 0.03))
					m.flat(s0[i], s1[j], s1[i], mid, m.vary(c0, 0.03))
			# Ramillas a los lados de la rama.
			if MeshKit.medium():
				for q in 3:
					var u := 0.35 + q * 0.2
					var base := dir * (length * u) + UP * (y + 0.05 * sin(u * PI) - droop * length * u * u)
					for sgn in [-1.0, 1.0]:
						var tip: Vector3 = base + (dir * 0.45 + side * sgn).normalized() * length * 0.34 * (1.0 - u * 0.5) - UP * 0.06
						var wv := side.cross(UP) * 0.05 + dir * 0.05
						m.flat(base + wv, base - wv, tip, base - UP, m.vary(BaseModels.LEAF_LIGHT.lerp(BaseModels.LEAF, 0.4), 0.04))
						m.flat(base + UP * 0.05, base - wv, tip, base - UP, m.vary(BaseModels.LEAF.lerp(BaseModels.LEAF_LIGHT, 0.3), 0.04))
						m.flat(base + UP * 0.05, base + wv, tip, base - UP, m.vary(BaseModels.LEAF, 0.04))
	# Guía de la copa.
	m.lathe(MeshKit.at(Vector3(0, 2.55, 0)), [Vector2(0.24, 0), Vector2(0.12, 0.3), Vector2(0, 0.7)], BaseModels.LEAF_LIGHT.lerp(BaseModels.LEAF, 0.4), 9)
	var n := k.build("Arbol")
	n.rotation.y = seed_value * 1.3
	return n


## Grupo de rocas facetadas, medio enterradas.
static func rock(size := 0.6, seed_value := 0) -> Node3D:
	var k := ModelKit.new()
	var col := BaseModels.ROCK.darkened(0.1 * (seed_value % 3))
	k.mate.rock(Transform3D(Basis.from_scale(Vector3(1, 0.65, 1)), Vector3(0, size * 0.3, 0)), size, 0.42, seed_value, col, 3, 0.05)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 5
	for i in 3:
		var a := rng.randf() * TAU
		var r := size * rng.randf_range(0.25, 0.45)
		k.mate.rock(Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * 6.0, 0)).scaled(Vector3(1, 0.7, 1)),
			Vector3(cos(a) * size * 1.05, r * 0.3, sin(a) * size * 1.05)), r, 0.4, seed_value * 7 + i, col.lightened(rng.randf() * 0.12), 2, 0.05)
	return k.build("Roca")


## Roca que flota junto a la isla: grande, con vetas y fragmentos alrededor.
static func floating_rock(radius := 2.0, seed_value := 0) -> Node3D:
	var k := ModelKit.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 13 + 1
	var col := BaseModels.CLIFF_DARK.lightened(0.1)
	k.mate.rock(Transform3D(Basis.from_scale(Vector3(1, 0.8, 1.1)), Vector3.ZERO), radius, 0.45, seed_value, col, 4, 0.07)
	for i in 7:
		var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1)).normalized()
		var r := radius * rng.randf_range(0.08, 0.3)
		k.mate.rock(Transform3D(Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 6.0, 0)), d * radius * rng.randf_range(1.15, 1.7)), r, 0.4,
			seed_value + i * 3, col.lerp(BaseModels.CLIFF, rng.randf() * 0.6), 2, 0.06)
	return k.build("RocaFlotante")


## Cráter: anillo de roca rojiza con el borde irregular, el fondo hundido y piedras sueltas.
static func crater(radius := 3.0, seed_value := 0) -> Node3D:
	var k := ModelKit.new()
	var m := k.mate
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var noise := FastNoiseLite.new()
	noise.seed = seed_value + 3
	noise.frequency = 0.7
	noise.fractal_octaves = 3
	var segs: int = MeshKit.pick(28, 60, 110)
	var rings: int = MeshKit.pick(8, 16, 26)
	var grid := []
	for r in rings + 1:
		var f := float(r) / rings
		var row := PackedVector3Array()
		for i in segs:
			var a := TAU * i / segs
			var kk := 1.0 + 0.1 * noise.get_noise_2d(cos(a) * 3.0, sin(a) * 3.0)
			var rad := radius * 1.4 * f * kk
			# Perfil: fondo hundido, borde alto en f≈0,7 y falda exterior.
			var rim := exp(-pow((f - 0.7) / 0.14, 2.0))
			var y := radius * 0.34 * rim + 0.12 * (1.0 - smoothstep(0.0, 0.5, f)) + 0.08 * radius * noise.get_noise_3d(cos(a) * 2.0 * f, f * 4.0, sin(a) * 2.0 * f) * rim
			row.append(Vector3(cos(a) * rad, y - 0.04 * smoothstep(0.9, 1.0, f), sin(a) * rad))
		grid.append(row)
	for r in rings:
		var f := (r + 0.5) / rings
		var r0: PackedVector3Array = grid[r]
		var r1: PackedVector3Array = grid[r + 1]
		for i in segs:
			var j := (i + 1) % segs
			var col := BaseModels.CLIFF_DARK.lerp(BaseModels.CLIFF, smoothstep(0.4, 0.75, f)).lerp(BaseModels.DIRT_DARK, smoothstep(0.75, 1.0, f) * 0.7)
			if f < 0.35:
				col = BaseModels.CLIFF_DARK.darkened(0.15)
			var mid := (r0[i] + r1[j]) * 0.5
			var quads := [[r0[i], r0[j], r1[j]], [r0[i], r1[j], r1[i]]] if (i + r) % 2 == 0 else [[r0[i], r0[j], r1[i]], [r0[j], r1[j], r1[i]]]
			for q in quads:
				m.flat(q[0], q[1], q[2], mid - UP * 3.0, m.vary(col, 0.035))
	for i in int(MeshKit.pick(6, 14, 26)):
		var a := rng.randf() * TAU
		var d := radius * rng.randf_range(0.2, 1.5)
		var s := radius * rng.randf_range(0.03, 0.11)
		var lift := 0.0 if d < radius * 0.5 or d > radius * 1.1 else radius * 0.2
		m.rock(Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * 6.0, 0)).scaled(Vector3(1, 0.7, 1)), Vector3(cos(a) * d, s * 0.4 + lift, sin(a) * d)),
			s, 0.4, seed_value * 5 + i, BaseModels.CLIFF.lerp(BaseModels.CLIFF_DARK, rng.randf()), 2, 0.05)
	return k.build("Crater")
