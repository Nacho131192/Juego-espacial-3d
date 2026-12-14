class_name MeshKit
extends RefCounted
## Constructor de mallas de alto detalle: acumula muchas piezas (cajas biseladas,
## piezas de torno, pieles, rocas) en UNA sola malla con color por vértice, para
## tener cientos de miles de triángulos con muy pocas llamadas de dibujo.

## Calidad gráfica: 0 baja, 1 media, 2 alta. Se guarda en user://ajustes.cfg.
const SETTINGS_PATH := "user://ajustes.cfg"
const QUALITY_NAMES := ["Baja", "Media", "Alta"]
static var _quality := -1


static func quality() -> int:
	if _quality < 0:
		var cfg := ConfigFile.new()
		if cfg.load(SETTINGS_PATH) == OK and cfg.has_section_key("graficos", "calidad"):
			_quality = clampi(int(cfg.get_value("graficos", "calidad")), 0, 2)
		else:
			# Sin ajuste guardado: alta con tarjeta dedicada, media con integrada.
			_quality = 2 if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU else 1
	return _quality


static func set_quality(q: int, save := true) -> void:
	_quality = clampi(q, 0, 2)
	if save:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)
		cfg.set_value("graficos", "calidad", _quality)
		cfg.save(SETTINGS_PATH)


## Número de lados de una pieza redonda según la calidad.
static func sides_for(n: int) -> int:
	match quality():
		0:
			return maxi(int(n * 0.4), 5)
		1:
			return maxi(int(n * 0.65), 6)
	return n


## Elige un valor según la calidad (baja, media, alta).
static func pick(low, mid, high):
	return [low, mid, high][quality()]


## Detalle menudo (clavos, remaches, tornillos): solo en calidad alta.
static func fine() -> bool:
	return quality() >= 2


## Detalle intermedio: en calidad media y alta.
static func medium() -> bool:
	return quality() >= 1

var st := SurfaceTool.new()
var count := 0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_rng.seed = 7


## Triángulo con normales dadas: el lado visible es hacia donde apuntan las normales.
func tri(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, col: Color) -> void:
	var g := (b - a).cross(c - a)
	if g.length_squared() < 1e-14:
		return
	if g.dot(na + nb + nc) < 0.0:
		var t := b
		b = c
		c = t
		var tn := nb
		nb = nc
		nc = tn
	st.set_color(col)
	st.set_normal(na)
	st.add_vertex(a)
	st.set_normal(nc)
	st.add_vertex(c)
	st.set_normal(nb)
	st.add_vertex(b)
	count += 1


## Triángulo plano orientado hacia fuera de "inside".
func flat(a: Vector3, b: Vector3, c: Vector3, inside: Vector3, col: Color) -> void:
	var n := (b - a).cross(c - a)
	if n.length_squared() < 1e-14:
		return
	n = n.normalized()
	if n.dot((a + b + c) / 3.0 - inside) < 0.0:
		n = -n
	tri(a, b, c, n, n, n, col)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, nb: Vector3, nc: Vector3, nd: Vector3, col: Color) -> void:
	tri(a, b, c, na, nb, nc, col)
	tri(a, c, d, na, nc, nd, col)


## Color con una variación aleatoria suave (tablones, tejas, piedras).
func vary(col: Color, amount := 0.08) -> Color:
	var k := _rng.randf_range(-amount, amount)
	return Color(clampf(col.r + k, 0, 1), clampf(col.g + k * 0.9, 0, 1), clampf(col.b + k * 0.8, 0, 1), col.a)


func rand(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


## Transformación con el eje Y a lo largo de a→b y origen en a.
static func along(a: Vector3, b: Vector3) -> Transform3D:
	var y := (b - a).normalized()
	var ref := Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD
	var x := ref.cross(y).normalized()
	var z := x.cross(y).normalized()
	return Transform3D(Basis(x, y, z), a)


static func at(pos: Vector3, rot_deg := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(rot_deg * PI / 180.0), pos)


## Caja con los cantos redondeados (r) en "k" pasos.
func rbox(xf: Transform3D, size: Vector3, r: float, col: Color, k := 2) -> void:
	if quality() == 0:
		# Calidad baja: caja sencilla de cantos vivos (12 triángulos).
		var hb := size * 0.5
		var bb := xf.basis.orthonormalized()
		for w in 3:
			var u := (w + 1) % 3
			var v := (w + 2) % 3
			for s in [-1.0, 1.0]:
				var corners := []
				for c in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
					var p := Vector3.ZERO
					p[w] = s * hb[w]
					p[u] = c[0] * hb[u]
					p[v] = c[1] * hb[v]
					corners.append(xf * p)
				var n := Vector3.ZERO
				n[w] = s
				n = bb * n
				quad(corners[0], corners[1], corners[2], corners[3], n, n, n, n, col)
		return
	k = maxi(k - (2 - quality()), 1)
	var h := size * 0.5
	r = minf(r, minf(h.x, minf(h.y, h.z)) * 0.98)
	var lists := []
	for ax in 3:
		var l := []
		for i in k + 1:
			l.append(-h[ax] + r * i / k)
		for i in k + 1:
			l.append(h[ax] - r + r * i / k)
		lists.append(l)
	var lim := h - Vector3(r, r, r)
	var nb := xf.basis.orthonormalized()
	for w in 3:
		var u := (w + 1) % 3
		var v := (w + 2) % 3
		var lu: Array = lists[u]
		var lv: Array = lists[v]
		for s in [-1.0, 1.0]:
			var pts := []
			var nrm := []
			for i in lu.size():
				for j in lv.size():
					var p := Vector3.ZERO
					p[w] = s * h[w]
					p[u] = lu[i]
					p[v] = lv[j]
					var inner := p.clamp(-lim, lim)
					var d := (p - inner)
					var n := d.normalized() if d.length_squared() > 1e-12 else Vector3.ZERO
					if n == Vector3.ZERO:
						n[w] = s
					pts.append(xf * (inner + n * r))
					nrm.append(nb * n)
			var m := lv.size()
			for i in lu.size() - 1:
				for j in m - 1:
					var a := i * m + j
					var b := (i + 1) * m + j
					quad(pts[a], pts[b], pts[b + 1], pts[a + 1], nrm[a], nrm[b], nrm[b + 1], nrm[a + 1], col)


## Pieza de torno: perfil de puntos (radio, altura) girado alrededor del eje Y.
## El lado visible queda a la derecha del sentido de avance del perfil (hacia fuera si sube).
## "smooth" suaviza también a lo largo del perfil; si no, cada tramo tiene su canto vivo.
func lathe(xf: Transform3D, profile: Array, col: Color, sides := 32, smooth := false, cols: Array = []) -> void:
	sides = sides_for(sides)
	var nb := xf.basis.orthonormalized()
	var seg_n := []
	for i in profile.size() - 1:
		var t: Vector2 = (profile[i + 1] as Vector2) - (profile[i] as Vector2)
		seg_n.append(Vector2(t.y, -t.x).normalized())
	for i in profile.size() - 1:
		var p0: Vector2 = profile[i]
		var p1: Vector2 = profile[i + 1]
		var n0: Vector2 = seg_n[i]
		var n1: Vector2 = seg_n[i]
		if smooth:
			if i > 0:
				n0 = ((seg_n[i - 1] as Vector2) + n0).normalized()
			if i < seg_n.size() - 1:
				n1 = ((seg_n[i + 1] as Vector2) + n1).normalized()
		var c: Color = cols[i] if i < cols.size() else col
		for s in sides:
			var a0 := TAU * s / sides
			var a1 := TAU * (s + 1) / sides
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			quad(xf * (d0 * p0.x + Vector3(0, p0.y, 0)), xf * (d1 * p0.x + Vector3(0, p0.y, 0)),
				xf * (d1 * p1.x + Vector3(0, p1.y, 0)), xf * (d0 * p1.x + Vector3(0, p1.y, 0)),
				nb * (d0 * n0.x + Vector3(0, n0.y, 0)), nb * (d1 * n0.x + Vector3(0, n0.y, 0)),
				nb * (d1 * n1.x + Vector3(0, n1.y, 0)), nb * (d0 * n1.x + Vector3(0, n1.y, 0)), c)


## Cilindro macizo de a a b, con un pequeño bisel en los extremos.
func tube(a: Vector3, b: Vector3, r: float, col: Color, sides := 16, bevel := 0.0) -> void:
	var l := a.distance_to(b)
	var bv := minf(bevel, minf(r, l * 0.5) * 0.9)
	var prof := [Vector2(0, 0), Vector2(r - bv, 0)]
	if bv > 0.0:
		prof.append(Vector2(r, bv))
		prof.append(Vector2(r, l - bv))
	prof.append(Vector2(r - bv, l))
	prof.append(Vector2(0, l))
	lathe(along(a, b), prof, col, sides)


## Tubería que pasa por varios puntos, con codos esféricos.
func pipe(points: Array, r: float, col: Color, sides := 14) -> void:
	for i in points.size() - 1:
		tube(points[i], points[i + 1], r, col, sides)
	for i in range(1, points.size() - 1):
		ball(points[i], r * 1.02, col, sides)


func ball(pos: Vector3, r: float, col: Color, sides := 16, squash := Vector3.ONE) -> void:
	var prof := []
	var n := maxi(sides_for(sides) / 2, 3)
	for i in n + 1:
		var a := -PI * 0.5 + PI * i / n
		prof.append(Vector2(cos(a) * r, sin(a) * r))
	lathe(Transform3D(Basis.from_scale(squash), pos), prof, col, sides, true)


## Anillo (toro) centrado en el eje Y de xf.
func ring(xf: Transform3D, radius: float, thickness: float, col: Color, sides := 32, tube_sides := 10) -> void:
	tube_sides = sides_for(tube_sides)
	var prof := []
	for i in tube_sides + 1:
		var a := -TAU * i / tube_sides
		prof.append(Vector2(radius + cos(a) * thickness, sin(a) * thickness))
	lathe(xf, prof, col, sides, true)


## Piel suave entre secciones (anillos cerrados con el mismo número de puntos).
## "colfn" (opcional) recibe (sección, punto) y devuelve el color.
func loft(xf: Transform3D, sections: Array, col: Color, caps := true, colfn := Callable()) -> void:
	var ns := sections.size()
	var n: int = (sections[0] as PackedVector3Array).size()
	var nb := xf.basis.orthonormalized()
	var centers := []
	for s: PackedVector3Array in sections:
		var c := Vector3.ZERO
		for p in s:
			c += p
		centers.append(c / n)
	var normals := []
	for k in ns:
		var row := []
		var s: PackedVector3Array = sections[k]
		var prev: PackedVector3Array = sections[maxi(k - 1, 0)]
		var next: PackedVector3Array = sections[mini(k + 1, ns - 1)]
		for i in n:
			var tu := s[(i + 1) % n] - s[(i - 1 + n) % n]
			var tv := next[i] - prev[i]
			var nn := tu.cross(tv)
			if nn.length_squared() < 1e-12:
				nn = s[i] - centers[k]
			nn = nn.normalized()
			if nn.dot(s[i] - centers[k]) < 0.0:
				nn = -nn
			row.append(nb * nn)
		normals.append(row)
	for k in ns - 1:
		var s0: PackedVector3Array = sections[k]
		var s1: PackedVector3Array = sections[k + 1]
		for i in n:
			var j := (i + 1) % n
			var c: Color = colfn.call(k, i) if colfn.is_valid() else col
			quad(xf * s0[i], xf * s0[j], xf * s1[j], xf * s1[i], normals[k][i], normals[k][j], normals[k + 1][j], normals[k + 1][i], c)
	if caps:
		for k in [0, ns - 1]:
			var s: PackedVector3Array = sections[k]
			var c: Vector3 = centers[k]
			var other: Vector3 = centers[1] if k == 0 else centers[ns - 2]
			var nn := nb * (c - other).normalized()
			var cc: Color = colfn.call(mini(k, ns - 2), 0) if colfn.is_valid() else col
			for i in n:
				tri(xf * c, xf * s[i], xf * s[(i + 1) % n], nn, nn, nn, cc)


## Secciones intermedias suaves (Catmull-Rom) entre las dadas.
static func resample(sections: Array, steps: int) -> Array:
	var out := []
	var ns := sections.size()
	var n: int = (sections[0] as PackedVector3Array).size()
	for k in ns - 1:
		var p0: PackedVector3Array = sections[maxi(k - 1, 0)]
		var p1: PackedVector3Array = sections[k]
		var p2: PackedVector3Array = sections[k + 1]
		var p3: PackedVector3Array = sections[mini(k + 2, ns - 1)]
		for s in steps:
			var t := float(s) / steps
			var r := PackedVector3Array()
			for i in n:
				r.append(0.5 * ((2.0 * p1[i]) + (-p0[i] + p2[i]) * t + (2.0 * p0[i] - 5.0 * p1[i] + 4.0 * p2[i] - p3[i]) * t * t
					+ (-p0[i] + 3.0 * p1[i] - 3.0 * p2[i] + p3[i]) * t * t * t))
			out.append(r)
	out.append(sections[ns - 1])
	return out


## Roca facetada: icoesfera subdividida y deformada con ruido.
func rock(xf: Transform3D, radius: float, roughness: float, seed_value: int, col: Color, subdiv := 2, col_var := 0.06) -> void:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
		Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var f := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	subdiv = maxi(subdiv - (2 - quality()), 0)
	var faces := []
	for c in f:
		faces.append([(v[c[0]] as Vector3).normalized(), (v[c[1]] as Vector3).normalized(), (v[c[2]] as Vector3).normalized()])
	for s in subdiv:
		var next := []
		for c in faces:
			var a: Vector3 = c[0]
			var b: Vector3 = c[1]
			var d: Vector3 = c[2]
			var ab := ((a + b) * 0.5).normalized()
			var bd := ((b + d) * 0.5).normalized()
			var da := ((d + a) * 0.5).normalized()
			next.append_array([[a, ab, da], [b, bd, ab], [d, da, bd], [ab, bd, da]])
		faces = next
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.8
	noise.fractal_octaves = 3
	var o := xf.origin
	for c in faces:
		var p := []
		for q: Vector3 in c:
			p.append(xf * (q * radius * (1.0 + roughness * noise.get_noise_3dv(q * 1.6))))
		flat(p[0], p[1], p[2], o, vary(col, col_var))


## Cierra la malla. "kind": mate, metal, cristal o luz (emisiva con el color dado).
func commit(parent: Node, kind := "mate", emission_color := Color.WHITE, energy := 2.0) -> MeshInstance3D:
	if count == 0:
		return null
	var mi := MeshInstance3D.new()
	st.index()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	match kind:
		"metal":
			m.metallic = 0.65
			m.roughness = 0.38
		"cristal":
			m.metallic = 0.4
			m.roughness = 0.08
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"luz":
			m.albedo_color = emission_color
			m.vertex_color_use_as_albedo = false
			m.emission_enabled = true
			m.emission = emission_color
			m.emission_energy_multiplier = energy
		_:
			m.roughness = 0.9
			m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	mi.material_override = m
	parent.add_child(mi)
	return mi
