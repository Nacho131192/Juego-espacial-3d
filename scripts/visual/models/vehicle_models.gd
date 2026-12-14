class_name VehicleModels
extends RefCounted
## Modelos de alto detalle de la nave, los vehículos, los robots y la pista.

const UP := Vector3.UP
const BOLT := Color(0.3, 0.31, 0.35)
const RUBBER := Color(0.09, 0.09, 0.1)


# ================================================================ PIEZAS COMUNES

## Tornillo o remache: cabeza pequeña que sobresale de "pos" hacia "nrm".
static func _bolt(m: MeshKit, pos: Vector3, nrm: Vector3, r := 0.012, col := BOLT, sides := 6) -> void:
	m.lathe(MeshKit.along(pos - nrm * r * 0.3, pos + nrm), [Vector2(r, 0), Vector2(r, r * 0.9), Vector2(r * 0.6, r * 1.3), Vector2(0, r * 1.3)], col, sides)


## Barra de sección rectangular de a a b (ancho en X local, fondo en Z local).
static func _bar(m: MeshKit, a: Vector3, b: Vector3, w: float, d: float, col: Color, r := 0.01, k := 1) -> void:
	var l := a.distance_to(b)
	m.rbox(MeshKit.along(a, b) * MeshKit.at(Vector3(0, l * 0.5, 0)), Vector3(w, l, d), r, col, k)


## Punto de una piel (lista de secciones cerradas) en coordenadas fraccionarias (sección, punto).
static func _sp(secs: Array, s: float, u: float) -> Vector3:
	var ns := secs.size()
	s = clampf(s, 0.0, ns - 1.0)
	var s0 := mini(int(floorf(s)), ns - 2)
	var fs := s - s0
	var r0: PackedVector3Array = secs[s0]
	var r1: PackedVector3Array = secs[s0 + 1]
	var n := r0.size()
	u = fposmod(u, float(n))
	var i0 := int(floorf(u)) % n
	var i1 := (i0 + 1) % n
	var fu := u - floorf(u)
	return r0[i0].lerp(r0[i1], fu).lerp(r1[i0].lerp(r1[i1], fu), fs)


## Normal exterior de la piel en ese punto.
static func _sn(secs: Array, s: float, u: float) -> Vector3:
	var ns := secs.size()
	var n: int = (secs[0] as PackedVector3Array).size()
	var tu := _sp(secs, s, u + 0.5) - _sp(secs, s, u - 0.5)
	var tv := _sp(secs, minf(s + 0.5, ns - 1.0), u) - _sp(secs, maxf(s - 0.5, 0.0), u)
	var nn := tu.cross(tv)
	var c := (_sp(secs, s, 0) + _sp(secs, s, n * 0.25) + _sp(secs, s, n * 0.5) + _sp(secs, s, n * 0.75)) * 0.25
	var p := _sp(secs, s, u)
	if nn.length_squared() < 1e-16:
		return (p - c).normalized()
	nn = nn.normalized()
	return -nn if nn.dot(p - c) < 0.0 else nn


## Marco apoyado en la piel: Y = normal, Z = a lo largo de las secciones, X = a lo largo del anillo.
static func _sxf(secs: Array, s: float, u: float, off := 0.0) -> Transform3D:
	var ns := secs.size()
	var nn := _sn(secs, s, u)
	var tv := _sp(secs, minf(s + 0.5, ns - 1.0), u) - _sp(secs, maxf(s - 0.5, 0.0), u)
	tv = (tv - nn * tv.dot(nn)).normalized()
	return Transform3D(Basis(nn.cross(tv), nn, tv), _sp(secs, s, u) + nn * off)


## Índice (fraccionario) de la sección cuyo primer punto está en la coordenada z.
static func _sz(secs: Array, z: float) -> float:
	for i in secs.size() - 1:
		var a: float = (secs[i] as PackedVector3Array)[0].z
		var b: float = (secs[i + 1] as PackedVector3Array)[0].z
		if z >= a and z <= b and b > a:
			return i + (z - a) / (b - a)
	return 0.0 if z < (secs[0] as PackedVector3Array)[0].z else secs.size() - 1.0


## Cordón en relieve que sigue una lista de puntos con sus normales.
static func _strip(m: MeshKit, pts: Array, nrms: Array, w: float, h: float, col: Color) -> void:
	var cnt := pts.size()
	var prev := []
	for i in cnt:
		var p: Vector3 = pts[i]
		var nn: Vector3 = nrms[i]
		var a: Vector3 = pts[maxi(i - 1, 0)]
		var b: Vector3 = pts[mini(i + 1, cnt - 1)]
		var side := (b - a).cross(nn).normalized()
		var cur := [p - side * w - nn * 0.003, p - side * w * 0.45 + nn * h, p + side * w * 0.45 + nn * h, p + side * w - nn * 0.003]
		if i > 0:
			var fn := [(nn * 0.55 * w - side * h).normalized(), nn, (nn * 0.55 * w + side * h).normalized()]
			for j in 3:
				var q: Vector3 = fn[j]
				m.quad(prev[j], prev[j + 1], cur[j + 1], cur[j], q, q, q, q, col)
		prev = cur


## Línea de panel en relieve sobre una piel, recta en coordenadas (sección, punto).
static func _seam(m: MeshKit, secs: Array, s0: float, u0: float, s1: float, u1: float, w: float, h: float, col: Color) -> void:
	var steps := maxi(int(ceil(maxf(absf(s1 - s0), absf(u1 - u0)))), 1)
	var pts := []
	var nrms := []
	for i in steps + 1:
		var t := float(i) / steps
		pts.append(_sp(secs, lerpf(s0, s1, t), lerpf(u0, u1, t)))
		nrms.append(_sn(secs, lerpf(s0, s1, t), lerpf(u0, u1, t)))
	_strip(m, pts, nrms, w, h, col)


## Fila de remaches sobre una piel, cada "spacing" metros.
static func _rivets(m: MeshKit, secs: Array, s0: float, u0: float, s1: float, u1: float, spacing: float, r := 0.011, col := BOLT) -> void:
	if not MeshKit.fine():
		return
	var length := 0.0
	var prev := _sp(secs, s0, u0)
	for i in range(1, 9):
		var q := _sp(secs, lerpf(s0, s1, i / 8.0), lerpf(u0, u1, i / 8.0))
		length += prev.distance_to(q)
		prev = q
	var cnt := int(length / spacing)
	for i in cnt:
		var t := (i + 0.5) / cnt
		var s := lerpf(s0, s1, t)
		var u := lerpf(u0, u1, t)
		_bolt(m, _sp(secs, s, u), _sn(secs, s, u), r, col)


## Placa en relieve que se adapta a la piel (trampilla, blindaje, compuerta), con canto en chaflán
## y tornillos opcionales cada "bolts" metros por el borde.
static func _plate(m: MeshKit, secs: Array, s0: float, s1: float, u0: float, u1: float, th: float, col: Color, bolts := 0.0, bolt_col := BOLT) -> void:
	var cs := maxi(int(ceil(s1 - s0)), 1)
	var cu := maxi(int(ceil(u1 - u0)), 1)
	var sm := (s0 + s1) * 0.5
	var um := (u0 + u1) * 0.5
	var len_s := maxf(_sp(secs, sm + 0.5, um).distance_to(_sp(secs, sm - 0.5, um)), 0.001)
	var len_u := maxf(_sp(secs, sm, um + 0.5).distance_to(_sp(secs, sm, um - 0.5)), 0.001)
	var es := th / len_s
	var eu := th / len_u
	var top := []
	var nrm := []
	var base := []
	for a in cs + 1:
		var s := lerpf(s0, s1, float(a) / cs)
		for b in cu + 1:
			var u := lerpf(u0, u1, float(b) / cu)
			var nn := _sn(secs, s, u)
			top.append(_sp(secs, s, u) + nn * th)
			nrm.append(nn)
			var bs := s
			var bu := u
			if a == 0:
				bs -= es
			if a == cs:
				bs += es
			if b == 0:
				bu -= eu
			if b == cu:
				bu += eu
			base.append(_sp(secs, bs, bu) - nn * 0.004)
	var w := cu + 1
	var inside := _sp(secs, sm, um) - _sn(secs, sm, um) * 0.08
	for a in cs:
		for b in cu:
			var i := a * w + b
			m.quad(top[i], top[i + 1], top[i + w + 1], top[i + w], nrm[i], nrm[i + 1], nrm[i + w + 1], nrm[i + w], col)
			var edge := col.darkened(0.12)
			if a == 0:
				m.flat(top[i], top[i + 1], base[i + 1], inside, edge)
				m.flat(top[i], base[i + 1], base[i], inside, edge)
			if a == cs - 1:
				m.flat(top[i + w], top[i + w + 1], base[i + w + 1], inside, edge)
				m.flat(top[i + w], base[i + w + 1], base[i + w], inside, edge)
			if b == 0:
				m.flat(top[i], top[i + w], base[i + w], inside, edge)
				m.flat(top[i], base[i + w], base[i], inside, edge)
			if b == cu - 1:
				m.flat(top[i + 1], top[i + w + 1], base[i + w + 1], inside, edge)
				m.flat(top[i + 1], base[i + w + 1], base[i + 1], inside, edge)
	if bolts > 0.0 and MeshKit.fine():
		var ms := minf(0.035 / len_s, (s1 - s0) * 0.25)
		var mu := minf(0.035 / len_u, (u1 - u0) * 0.25)
		var ks := maxi(int(round((s1 - s0) * len_s / bolts)), 1)
		var ku := maxi(int(round((u1 - u0) * len_u / bolts)), 1)
		for i in ks + 1:
			var s := lerpf(s0 + ms, s1 - ms, float(i) / ks)
			for u: float in [u0 + mu, u1 - mu]:
				_bolt(m, _sp(secs, s, u) + _sn(secs, s, u) * th, _sn(secs, s, u), 0.011, bolt_col)
		for i in range(1, ku):
			var u := lerpf(u0 + mu, u1 - mu, float(i) / ku)
			for s: float in [s0 + ms, s1 - ms]:
				_bolt(m, _sp(secs, s, u) + _sn(secs, s, u) * th, _sn(secs, s, u), 0.011, bolt_col)


## Igual que _plate pero reflejando el rango de puntos (u -> total - u) en el lado negativo.
static func _plate_m(m: MeshKit, secs: Array, side: float, total: float, s0: float, s1: float, u0: float, u1: float, th: float, col: Color, bolts := 0.0) -> void:
	if side < 0.0:
		_plate(m, secs, s0, s1, total - u1, total - u0, th, col, bolts)
	else:
		_plate(m, secs, s0, s1, u0, u1, th, col, bolts)


## Rueda con el eje en Y: neumático de hombros redondos con surcos y tacos, llanta con radios y tuercas.
static func _wheel(k: ModelKit, xf: Transform3D, R: float, W: float, lugs: int, rim_col: Color, spokes := 6) -> void:
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var hw := W * 0.5
	var rr := R * 0.6
	var sh := minf(W * 0.3, R * 0.22)
	var prof := [Vector2(rr, -hw * 0.86), Vector2(rr + (R - rr) * 0.25, -hw * 0.96), Vector2(R - sh, -hw)]
	for i in range(1, 5):
		var a := PI * 0.5 * i / 4.0
		prof.append(Vector2(R - sh + sin(a) * sh, -hw + sh - cos(a) * sh))
	var g := (hw - sh) * 0.22
	var gd := R * 0.045
	for c: float in [-0.5, 0.5]:
		var y := c * (hw - sh) * 1.1
		prof.append_array([Vector2(R, y - g), Vector2(R - gd, y - g * 0.6), Vector2(R - gd, y + g * 0.6), Vector2(R, y + g)])
	for i in range(0, 5):
		var a := PI * 0.5 * i / 4.0
		prof.append(Vector2(R - sh + cos(a) * sh, hw - sh + sin(a) * sh))
	prof.append_array([Vector2(rr + (R - rr) * 0.25, hw * 0.96), Vector2(rr, hw * 0.86)])
	var sides := 36 if R > 0.3 else 28
	m.lathe(xf, prof, BaseModels.TYRE, sides, false)
	# Letras/costillas del flanco.
	if MeshKit.medium():
		for sy: float in [-1.0, 1.0]:
			m.ring(xf * MeshKit.at(Vector3(0, sy * hw * 0.97, 0)), rr + (R - rr) * 0.55, R * 0.012, BaseModels.TYRE.lightened(0.08), sides, 4)
	for i in lugs:
		for row in 2:
			var ang := TAU * (i + row * 0.5) / lugs
			var sy := -1.0 if row == 0 else 1.0
			var lx := xf * Transform3D(Basis(UP, ang), Vector3.ZERO) * Transform3D(Basis(Vector3(1, 0, 0), deg_to_rad(24.0 * sy)), Vector3(R + R * 0.02, sy * hw * 0.52, 0))
			m.rbox(lx, Vector3(R * 0.11, hw * 0.92, TAU * R / lugs * 0.42), R * 0.02, BaseModels.TYRE.lightened(0.04), 1)
	# Llanta: plato por las dos caras, radios, buje y tuercas.
	var dish := [Vector2(rr, hw * 0.86), Vector2(rr * 0.9, hw * 0.9), Vector2(rr * 0.82, hw * 0.55), Vector2(rr * 0.36, hw * 0.45), Vector2(rr * 0.3, hw * 0.8), Vector2(rr * 0.14, hw * 0.88), Vector2(0, hw * 0.88)]
	var back := []
	for i in dish.size():
		var q: Vector2 = dish[dish.size() - 1 - i]
		back.append(Vector2(q.x, -q.y))
	var rs := 28 if R > 0.3 else 20
	mt.lathe(xf, dish, rim_col, rs, false)
	mt.lathe(xf, back, rim_col, rs, false)
	for sy: float in [-1.0, 1.0]:
		for i in spokes:
			var sx := xf * Transform3D(Basis(UP, TAU * i / spokes), Vector3.ZERO)
			mt.rbox(sx * MeshKit.at(Vector3(rr * 0.6, sy * hw * 0.56, 0)), Vector3(rr * 0.52, hw * 0.2, rr * 0.2), rr * 0.035, rim_col.darkened(0.25), 1)
			if MeshKit.fine():
				var bp := sx * Vector3(rr * 0.22, sy * hw * 0.84, rr * 0.0)
				_bolt(mt, bp, xf.basis.orthonormalized() * Vector3(0, sy, 0), rr * 0.045, BOLT)


# ================================================================ NAVE

static func _hull_ring(z: float, w: float, h: float, n: int, y := 0.0) -> PackedVector3Array:
	var r := PackedVector3Array()
	for i in n:
		var a := TAU * i / n
		var cx := cos(a)
		var sy := sin(a)
		var x := w * signf(cx) * pow(absf(cx), 0.75)
		var yy := 0.1 * h + 0.9 * h * pow(sy, 0.8) if sy >= 0.0 else 0.1 * h - 0.95 * h * pow(-sy, 0.9)
		r.append(Vector3(x, yy + y, z))
	return r


static func _airfoil(n: int, thick: float, origin: Vector3, chord_dir: Vector3, up_dir: Vector3, chord: float) -> PackedVector3Array:
	var r := PackedVector3Array()
	var half := n / 2
	for i in n:
		var upper := i < half
		var u := float(i) / half if upper else 1.0 - float(i - half) / half
		var shape := sin(PI * pow(u, 0.62))
		var t := thick * shape * (1.0 if upper else -0.55)
		r.append(origin + chord_dir * (u * chord) + up_dir * t)
	return r


## Tren de aterrizaje de la nave: pata, amortiguador, compás, tirante, latiguillo, dos ruedas y compuerta.
static func _ship_gear(k: ModelKit, p: Vector3, hull: Color, dark: Color) -> void:
	var mt: MeshKit = k.metal
	var chrome := Color(0.85, 0.87, 0.9)
	var top: Vector3 = p + Vector3(0, 1.0, 0)
	var axle: Vector3 = p + Vector3(0, 0.24, 0)
	mt.tube(top, p + Vector3(0, 0.55, 0), 0.075, dark, 16, 0.015)
	for y: float in [0.57, 0.72, 0.9]:
		mt.ring(MeshKit.at(p + Vector3(0, y, 0)), 0.078, 0.014, BOLT, 16, 6)
	mt.tube(p + Vector3(0, 0.55, 0), axle, 0.045, chrome, 14)
	mt.ring(MeshKit.at(p + Vector3(0, 0.36, 0)), 0.048, 0.012, dark, 14, 6)
	# Tirante trasero con sus rótulas.
	mt.tube(top + Vector3(0, -0.1, 0.5), p + Vector3(0, 0.6, 0.06), 0.03, dark, 10)
	mt.tube(top + Vector3(0, -0.08, 0.46), p + Vector3(0, 0.74, 0.2), 0.018, chrome, 8)
	mt.ball(p + Vector3(0, 0.6, 0.07), 0.045, BOLT, 10)
	# Compás (tijera) por delante.
	var s0: Vector3 = p + Vector3(0, 0.62, -0.075)
	var s1: Vector3 = p + Vector3(0, 0.46, -0.21)
	var s2: Vector3 = p + Vector3(0, 0.3, -0.05)
	_bar(mt, s0, s1, 0.07, 0.022, dark)
	_bar(mt, s1, s2, 0.07, 0.022, dark)
	for q: Vector3 in [s0, s1, s2]:
		mt.tube(q + Vector3(-0.05, 0, 0), q + Vector3(0.05, 0, 0), 0.018, BOLT, 8, 0.004)
	# Latiguillo hidráulico.
	k.mate.pipe([top + Vector3(0.06, -0.12, 0.05), p + Vector3(0.095, 0.66, 0.04), p + Vector3(0.075, 0.5, 0.05), p + Vector3(0.06, 0.3, 0.02)], 0.011, RUBBER, 6)
	# Eje, frenos y ruedas.
	mt.tube(axle + Vector3(-0.23, 0, 0), axle + Vector3(0.23, 0, 0), 0.035, dark, 10, 0.008)
	for wx: float in [-0.16, 0.16]:
		_wheel(k, MeshKit.at(axle + Vector3(wx, 0, 0), Vector3(0, 0, 90)), 0.24, 0.13, 0, Color(0.6, 0.62, 0.66), 5)
		mt.tube(axle + Vector3(wx * 0.48, 0, 0), axle + Vector3(wx * 0.6, 0, 0), 0.085, BOLT, 14, 0.006)
	# Compuerta con bisagras y refuerzos.
	var sgn: float = signf(p.x) if p.x != 0.0 else 1.0
	var door := MeshKit.at(top + Vector3(0.3 * sgn, -0.25, 0), Vector3(0, 0, 70 * sgn))
	mt.rbox(door, Vector3(0.6, 0.03, 0.7), 0.012, hull.darkened(0.1), 2)
	for dz: float in [-0.22, 0.0, 0.22]:
		mt.rbox(door * MeshKit.at(Vector3(0, -0.022 * sgn, dz)), Vector3(0.5, 0.02, 0.05), 0.006, dark, 1)
	for dz: float in [-0.25, 0.25]:
		mt.tube(door * Vector3(-0.3 * sgn, 0, dz - 0.06), door * Vector3(-0.3 * sgn, 0, dz + 0.06), 0.02, BOLT, 8, 0.004)
	mt.tube(door * Vector3(-0.05 * sgn, -0.02 * sgn, 0), p + Vector3(0, 0.86, 0), 0.014, chrome, 6)
	if MeshKit.fine():
		for dx: float in [-0.25, -0.08, 0.08, 0.25]:
			for dz: float in [-0.31, 0.31]:
				_bolt(mt, door * Vector3(dx, 0.015 * sgn, dz), door.basis * Vector3(0, sgn, 0), 0.01)


static func ship(landed := true) -> Node3D:
	var k := ModelKit.new()
	var root := Node3D.new()
	root.name = "Nave"
	var hull := BaseModels.HULL
	var dark := BaseModels.METAL_DARK
	var accent := BaseModels.ACCENT
	var seam_c := hull.darkened(0.32)
	var mt: MeshKit = k.metal
	var lift := 1.25 if landed else 0.0
	var B := MeshKit.at(Vector3(0, lift, 0))
	var I := Transform3D.IDENTITY

	# Casco: piel suave con franja roja y panza gris; las secciones llevan ya la altura.
	var n := 64
	var raw := []
	for d in [[-4.85, 0.02, 0.015], [-4.6, 0.13, 0.09], [-3.2, 0.6, 0.4], [-1.4, 1.0, 0.64], [0.8, 1.15, 0.74], [2.6, 1.05, 0.64], [3.25, 0.74, 0.45]]:
		raw.append(_hull_ring(d[0], d[1], d[2], n, lift))
	var secs: Array = MeshKit.resample(raw, 12)
	var hull_col := func(s: int, i: int) -> Color:
		var a := TAU * (i + 0.5) / n
		var z: float = (secs[s] as PackedVector3Array)[0].z
		var c := hull
		if sin(a) < -0.45:
			c = hull.darkened(0.3)
		if z >= -4.2 and z < -3.76:
			return accent
		var pid := int(floorf((z + 5.0) / 0.9)) * 7 + i / 8
		return c.darkened(0.035 * ((pid * 37) % 3))
	mt.loft(I, secs, hull, true, hull_col)

	# Líneas de panel en relieve con sus filas de remaches.
	var s_end := secs.size() - 1.0
	for z: float in [-4.2, -3.76, -3.0, -2.1, -1.2, -0.3, 0.6, 1.5, 2.4, 3.0]:
		var s := _sz(secs, z)
		_seam(mt, secs, s, 0, s, n, 0.012, 0.006, seam_c)
		if z > -3.9:
			_rivets(mt, secs, _sz(secs, z - 0.05), -7, _sz(secs, z - 0.05), 39, 0.17)
			_rivets(mt, secs, _sz(secs, z + 0.05), -7, _sz(secs, z + 0.05), 39, 0.17)
	for u: float in [4, 12, 20, 28, 36, 44, 52, 60]:
		_seam(mt, secs, _sz(secs, -3.76), u, s_end, u, 0.011, 0.006, seam_c)
	for u: float in [4.6, 27.4, 11.4, 20.6]:
		_rivets(mt, secs, _sz(secs, -3.7), u, _sz(secs, 0.0), u, 0.18)
	# Tapa del morro (radomo) con anillo de tornillos.
	mt.ring(MeshKit.at(Vector3(0, lift + 0.01, -4.6), Vector3(90, 0, 0)), 0.125, 0.012, dark, 24, 6)

	# Cabina: cristal, armazón y un interior visible.
	var cn := 32
	var cab := []
	for d in [[-3.0, 0.03, 0.02, 0.4], [-2.6, 0.24, 0.16, 0.46], [-1.9, 0.4, 0.29, 0.55], [-0.8, 0.44, 0.33, 0.6], [0.1, 0.27, 0.2, 0.58], [0.5, 0.05, 0.04, 0.5]]:
		cab.append(_hull_ring(d[0], d[1], d[2], cn, d[3] + lift))
	cab = MeshKit.resample(cab, 6)
	k.cristal.loft(I, cab, Color(0.2, 0.42, 0.62, 0.42))
	for s: int in [6, 12, 18, 24]:
		var ring: PackedVector3Array = cab[s]
		for i in cn / 2:
			mt.tube(ring[i] * Vector3(1.02, 1.0, 1) + Vector3(0, 0.012, 0), ring[i + 1] * Vector3(1.02, 1.0, 1) + Vector3(0, 0.012, 0), 0.022, hull, 8)
	for s in range(3, cab.size() - 4):
		var r0: PackedVector3Array = cab[s]
		var r1: PackedVector3Array = cab[s + 1]
		mt.tube(r0[cn / 4] + Vector3(0, 0.012, 0), r1[cn / 4] + Vector3(0, 0.012, 0), 0.022, hull, 8)
		# Larguero bajo de la cúpula, a ras del casco.
		for i: int in [2, cn / 2 - 2]:
			mt.tube(r0[i] * Vector3(1.02, 1, 1), r1[i] * Vector3(1.02, 1, 1), 0.02, hull.darkened(0.1), 6)
	# Bañera oscura de la cabina, asiento, panel de instrumentos y palanca.
	var tub := Color(0.1, 0.11, 0.13)
	_plate(k.mate, secs, _sz(secs, -2.6), _sz(secs, 0.15), 12.7, 19.3, 0.006, tub)
	var seat_c := Color(0.2, 0.22, 0.27)
	k.mate.rbox(B * MeshKit.at(Vector3(0, 0.7, -0.62), Vector3(-12, 0, 0)), Vector3(0.36, 0.36, 0.09), 0.035, seat_c, 2)
	k.mate.rbox(B * MeshKit.at(Vector3(0, 0.83, -0.6), Vector3(-12, 0, 0)), Vector3(0.2, 0.13, 0.11), 0.04, accent.darkened(0.2), 2)
	for sx: float in [-1.0, 1.0]:
		k.mate.rbox(B * MeshKit.at(Vector3(0.15 * sx, 0.7, -0.68), Vector3(-12, 0, 0)), Vector3(0.05, 0.3, 0.14), 0.02, seat_c.darkened(0.2), 1)
		k.mate.rbox(B * MeshKit.at(Vector3(0.09 * sx, 0.74, -0.67), Vector3(-12, 0, 8 * sx)), Vector3(0.035, 0.26, 0.012), 0.004, Color(0.75, 0.6, 0.2), 1)
		k.mate.rbox(B * MeshKit.at(Vector3(0.3 * sx, 0.63, -1.35)), Vector3(0.1, 0.09, 1.1), 0.025, tub.lightened(0.1), 1)
		for j in 4:
			k.luz(Color(1.0, 0.7, 0.3) if j % 2 == 0 else BaseModels.GLOW, 2.0).rbox(B * MeshKit.at(Vector3(0.3 * sx, 0.68, -1.7 + j * 0.2)), Vector3(0.05, 0.012, 0.07), 0.004, Color.WHITE, 1)
	k.mate.rbox(B * MeshKit.at(Vector3(0, 0.6, -2.05), Vector3(-25, 0, 0)), Vector3(0.56, 0.2, 0.3), 0.05, tub.lightened(0.08), 2)
	for j in 3:
		k.luz(BaseModels.GLOW, 2.2).rbox(B * MeshKit.at(Vector3(-0.17 + j * 0.17, 0.635, -1.905), Vector3(-25, 0, 0)), Vector3(0.14, 0.1, 0.012), 0.004, BaseModels.GLOW, 1)
	k.cristal.rbox(B * MeshKit.at(Vector3(0, 0.76, -2.12), Vector3(-35, 0, 0)), Vector3(0.2, 0.12, 0.008), 0.003, Color(0.5, 1.0, 0.8, 0.35), 1)
	mt.tube(B * Vector3(0, 0.6, -1.5), B * Vector3(0, 0.76, -1.45), 0.014, dark, 8)
	k.mate.ball(B * Vector3(0, 0.78, -1.445), 0.03, tub.lightened(0.15), 10, Vector3(1, 1.5, 1))

	# Trampillas, blindaje, compuertas de bodega, rejillas y tomas del casco.
	var armor := hull.darkened(0.16)
	for side: float in [-1.0, 1.0]:
		# Placas de blindaje del morro y de los hombros.
		_plate_m(mt, secs, side, 32.0, _sz(secs, -3.62), _sz(secs, -3.08), 1.0, 7.4, 0.022, armor, 0.14)
		_plate_m(mt, secs, side, 32.0, _sz(secs, -3.62), _sz(secs, -3.08), 8.4, 14.6, 0.022, armor, 0.14)
		_plate_m(mt, secs, side, 32.0, _sz(secs, -2.9), _sz(secs, -2.2), -5.5, -1.0, 0.02, armor, 0.14)
		_plate_m(mt, secs, side, 32.0, _sz(secs, 0.75), _sz(secs, 1.4), 8.6, 13.6, 0.016, hull.darkened(0.08), 0.12)
		_plate_m(mt, secs, side, 32.0, _sz(secs, 1.6), _sz(secs, 2.3), 8.6, 13.6, 0.016, hull.darkened(0.08), 0.12)
		# Compuerta de bodega en el flanco, con marco, bisagras, tirador y franjas de aviso.
		var d0 := _sz(secs, -2.0)
		var d1 := _sz(secs, -0.95)
		_plate_m(mt, secs, side, 32.0, d0, d1, -0.5, 7.0, 0.014, dark, 0.0)
		_plate_m(mt, secs, side, 32.0, d0 + 0.5, d1 - 0.5, 0.0, 6.5, 0.03, hull.lightened(0.04), 0.13)
		_plate_m(mt, secs, side, 32.0, d0 + 1.2, d1 - 1.2, 0.6, 1.3, 0.04, BaseModels.PAINT, 0.0)
		_plate_m(mt, secs, side, 32.0, d0 + 1.4, d1 - 1.4, 2.6, 5.0, 0.04, hull.darkened(0.1), 0.0)
		var um := 6.75 if side > 0.0 else 32.0 - 6.75
		for sh: float in [d0 + 1.6, d1 - 1.6]:
			mt.tube(_sp(secs, sh - 0.5, um) + _sn(secs, sh, um) * 0.03, _sp(secs, sh + 0.5, um) + _sn(secs, sh, um) * 0.03, 0.022, BOLT, 8, 0.005)
		var hx := _sxf(secs, (d0 + d1) * 0.5, 1.9 if side > 0.0 else 30.1, 0.05)
		mt.rbox(hx, Vector3(0.05, 0.03, 0.26), 0.012, dark, 2)
		# Trampillas pequeñas de servicio y tapón de repostaje.
		_plate_m(mt, secs, side, 32.0, _sz(secs, -2.9), _sz(secs, -2.45), 1.5, 5.5, 0.012, hull.darkened(0.07), 0.1)
		_plate_m(mt, secs, side, 32.0, _sz(secs, 0.3), _sz(secs, 0.55), 1.0, 3.2, 0.012, hull.darkened(0.07), 0.08)
		var fx := _sxf(secs, _sz(secs, -2.3), 5.0 if side > 0.0 else 27.0, -0.01)
		mt.lathe(fx, [Vector2(0.085, 0), Vector2(0.085, 0.022), Vector2(0.07, 0.03), Vector2(0.05, 0.03), Vector2(0.04, 0.02), Vector2(0, 0.02)], accent, 18)
		if MeshKit.fine():
			for j in 6:
				_bolt(mt, fx * Vector3(cos(TAU * j / 6.0) * 0.062, 0.03, sin(TAU * j / 6.0) * 0.062), fx.basis.y, 0.008)
		# Rejillas de ventilación traseras: marco y lamas.
		var g0 := _sz(secs, 2.5)
		var g1 := _sz(secs, 3.08)
		_plate_m(mt, secs, side, 32.0, g0, g1, 8.4, 13.8, 0.01, Color(0.12, 0.12, 0.14), 0.0)
		for j in 9:
			var gs := lerpf(g0 + 0.5, g1 - 0.5, j / 8.0)
			var ua := 8.9 if side > 0.0 else 32.0 - 8.9
			var ub := 13.3 if side > 0.0 else 32.0 - 13.3
			_seam(mt, secs, gs, ua, gs, ub, 0.016, 0.02, dark)
		# Luces de formación en el flanco.
		var lx := _sxf(secs, _sz(secs, -1.0), 9.0 if side > 0.0 else 23.0, 0.004)
		k.luz(Color(0.6, 1.0, 0.7), 1.6).rbox(lx, Vector3(0.04, 0.012, 0.5), 0.004, Color.WHITE, 1)
		# Toma dorsal tipo NACA.
		mt.rbox(B * MeshKit.at(Vector3(0.36 * side, 0.74, 0.55), Vector3(8, 0, -16 * side)), Vector3(0.2, 0.1, 0.5), 0.04, hull.darkened(0.05), 2)
		mt.rbox(B * MeshKit.at(Vector3(0.36 * side, 0.75, 0.31), Vector3(8, 0, -16 * side)), Vector3(0.15, 0.065, 0.04), 0.012, Color(0.05, 0.05, 0.07), 1)

	for side: float in [-1.0, 1.0]:
		# Ala con perfil, punta roja, borde de ataque oscuro, flap y alerón en relieve.
		var wn := 40
		var wsec := []
		for d in [[0.85, -0.6, 2.7, 0.17, -0.1], [2.7, 0.9, 2.9, 0.11, -0.25], [4.4, 1.9, 3.0, 0.055, -0.36], [4.62, 2.2, 3.0, 0.02, -0.375]]:
			wsec.append(_airfoil(wn, d[3], Vector3(d[0] * side, d[4] + lift, d[1]), Vector3(0, 0, 1), UP, d[2] - d[1]))
		wsec = MeshKit.resample(wsec, 12)
		var wing_col := func(s: int, i: int) -> Color:
			var c := accent if s >= 22 else hull
			if i <= 1 or i >= wn - 2:
				c = dark
			elif s < 22:
				c = c.darkened(0.03 * (((s / 6) * 5 + i / 7) % 3))
			return c
		mt.loft(I, wsec, hull, true, wing_col)
		for face in 2:
			var fu := func(u: float) -> float: return u if face == 0 else wn - u
			# Largueros, costillas y sus remaches.
			for u: float in [4.0, 13.6]:
				_seam(mt, wsec, 0.5, fu.call(u), 35.0, fu.call(u), 0.01, 0.005, seam_c)
				_rivets(mt, wsec, 0.8, fu.call(u - 0.5), 21.5, fu.call(u - 0.5), 0.17, 0.009)
				_rivets(mt, wsec, 0.8, fu.call(u + 0.5), 21.5, fu.call(u + 0.5), 0.17, 0.009)
			for s: float in [5.0, 12.0, 17.0, 21.8]:
				_seam(mt, wsec, s, fu.call(2.2), s, fu.call(19.0), 0.01, 0.005, seam_c)
				_rivets(mt, wsec, s + 0.3, fu.call(4.6), s + 0.3, fu.call(13.0), 0.17, 0.009)
			# Flap, alerón y registros.
			for pl in [[1.2, 11.4, 14.4, 19.3, 0.012, 0.0], [12.6, 21.2, 14.4, 19.3, 0.012, 0.0], [1.6, 4.2, 5.2, 9.5, 0.01, 0.1], [6.6, 10.4, 6.0, 11.0, 0.01, 0.1], [13.4, 16.2, 5.6, 9.6, 0.01, 0.1], [18.2, 20.6, 6.0, 12.0, 0.01, 0.1]]:
				var ua: float = fu.call(pl[2])
				var ub: float = fu.call(pl[3])
				_plate(mt, wsec, pl[0], pl[1], minf(ua, ub), maxf(ua, ub), pl[4], hull.darkened(0.07 if face == 0 else 0.14), pl[5])
		# Bisagras del flap y del alerón, valla del ala y descargadores de estática.
		for s: float in [2.5, 6.0, 9.8, 13.8, 17.0, 20.2]:
			var hxf := _sxf(wsec, s, 14.3, 0.008)
			mt.rbox(hxf, Vector3(0.12, 0.03, 0.06), 0.012, dark, 1)
		mt.rbox(_sxf(wsec, 8.2, 8.0, 0.04), Vector3(1.0, 0.09, 0.022), 0.01, hull.darkened(0.1), 1)
		for s: float in [13.0, 16.0, 19.0, 26.0, 30.0]:
			var te := _sp(wsec, s, wn * 0.5)
			mt.tube(te + Vector3(0, 0, -0.02), te + Vector3(0, 0.0, 0.2), 0.006, Color(0.1, 0.1, 0.12), 5)
		# Carenados de los actuadores y góndola de punta de ala con luces de posición.
		for wx: float in [1.6, 2.9]:
			var wy := lerpf(-0.1, -0.36, (wx - 0.85) / 3.55) - 0.1
			mt.ball(B * Vector3(wx * side, wy, 2.3), 0.09, dark, 14, Vector3(1, 0.8, 5.0))
		mt.tube(B * Vector3(4.6 * side, -0.37, 1.7), B * Vector3(4.6 * side, -0.37, 3.15), 0.07, hull, 16, 0.03)
		mt.ball(B * Vector3(4.6 * side, -0.37, 1.7), 0.07, dark, 14, Vector3(1, 1, 2.2))
		for zz: float in [2.0, 2.45, 2.9]:
			mt.ring(B * MeshKit.at(Vector3(4.6 * side, -0.37, zz), Vector3(90, 0, 0)), 0.071, 0.007, dark, 16, 5)
		var nav := Color(1.0, 0.15, 0.12) if side < 0.0 else Color(0.2, 1.0, 0.35)
		k.luz(nav, 3.0).ball(B * Vector3(4.6 * side, -0.37, 1.62), 0.045, nav, 10)
		k.luz(Color(1, 1, 1), 3.0).ball(B * Vector3(4.6 * side, -0.37, 3.16), 0.035, Color.WHITE, 8)
		k.luz(nav, 1.6).rbox(B * MeshKit.at(Vector3(4.672 * side, -0.37, 2.2)), Vector3(0.012, 0.03, 0.3), 0.004, nav, 1)
		# Depósito bajo el ala con pilón, abrazaderas y aletas.
		mt.ball(B * Vector3(2.9 * side, -0.62, 1.9), 0.2, hull.darkened(0.08), 22, Vector3(1, 1, 4.6))
		mt.rbox(B * MeshKit.at(Vector3(2.9 * side, -0.42, 1.9)), Vector3(0.08, 0.22, 0.7), 0.02, dark, 2)
		for zz: float in [1.6, 2.2]:
			mt.ring(B * MeshKit.at(Vector3(2.9 * side, -0.62, zz), Vector3(90, 0, 0)), 0.2, 0.012, accent, 22, 5)
		for fa: float in [45.0, 135.0, 225.0, 315.0]:
			mt.rbox(B * MeshKit.at(Vector3(2.9 * side, -0.62, 2.62), Vector3(0, 0, fa)) * MeshKit.at(Vector3(0.13, 0, 0)), Vector3(0.16, 0.012, 0.22), 0.005, dark, 1)

		# Motor: góndola de torno con labio, anillos, álabes y tobera de pétalos.
		var mx: float = 1.45 * side
		var E: Transform3D = B * MeshKit.along(Vector3(mx, -0.05, 0.2), Vector3(mx, -0.05, 3.9))
		var prof := [Vector2(0.4, 0.4), Vector2(0.43, 0.08), Vector2(0.47, 0.0), Vector2(0.55, 0.03), Vector2(0.62, 0.16), Vector2(0.655, 0.5),
			Vector2(0.65, 1.3), Vector2(0.66, 1.34), Vector2(0.66, 1.46), Vector2(0.65, 1.5), Vector2(0.62, 2.5), Vector2(0.56, 3.1),
			Vector2(0.58, 3.14), Vector2(0.58, 3.3), Vector2(0.54, 3.34), Vector2(0.44, 3.62), Vector2(0.4, 3.62), Vector2(0.37, 3.0)]
		var pc := [dark, hull, hull, hull, hull, dark, dark, accent, dark, dark, dark, dark, accent, dark, dark, dark, dark]
		mt.lathe(E, prof, dark, 56, false, pc)
		mt.lathe(E, [Vector2(0, 0.4), Vector2(0.4, 0.4)], Color(0.07, 0.07, 0.09), 40)
		mt.lathe(E, [Vector2(0, 0.02), Vector2(0.06, 0.08), Vector2(0.13, 0.25), Vector2(0.16, 0.4)], hull, 28, true)
		mt.ring(E * MeshKit.at(Vector3(0, 0.3, 0)), 0.165, 0.012, accent, 28, 6)
		for i in 24:
			var bx := E * Transform3D(Basis(UP, TAU * i / 24.0), Vector3(0, 0.33, 0))
			mt.rbox(bx * Transform3D(Basis(Vector3(1, 0, 0), deg_to_rad(32)), Vector3(0.27, 0, 0)), Vector3(0.24, 0.015, 0.11), 0.005, Color(0.5, 0.52, 0.56), 1)
		for i in 24:
			var px := E * Transform3D(Basis(UP, TAU * (i + 0.5) / 24.0), Vector3(0, 3.48, 0))
			mt.rbox(px * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(20)), Vector3(0.5, 0, 0)), Vector3(0.025, 0.3, 0.11), 0.008, Color(0.3, 0.31, 0.35), 1)
			# Actuadores de los pétalos.
			if i % 2 == 0:
				mt.tube(px * Vector3(0.595, -0.3, 0), px * Vector3(0.53, -0.02, 0), 0.012, Color(0.8, 0.82, 0.86), 6)
		var glow: MeshKit = k.luz(Color(1.0, 0.72, 0.38), 4.0) if not landed else mt
		glow.lathe(E, [Vector2(0.37, 3.0), Vector2(0.12, 3.0), Vector2(0, 3.25)], Color(0.1, 0.1, 0.12), 32)
		# Estabilizador de llama: anillo y brazos dentro de la tobera.
		mt.ring(E * MeshKit.at(Vector3(0, 3.06, 0)), 0.24, 0.016, Color(0.2, 0.2, 0.23), 28, 6)
		for i in 8:
			var a := TAU * i / 8.0
			mt.tube(E * Vector3(cos(a) * 0.12, 3.04, sin(a) * 0.12), E * Vector3(cos(a) * 0.38, 3.08, sin(a) * 0.38), 0.012, Color(0.2, 0.2, 0.23), 6)
		for y: float in [3.2, 3.38, 3.52]:
			mt.ring(E * MeshKit.at(Vector3(0, y, 0)), lerpf(0.375, 0.4, (y - 3.0) / 0.62), 0.01, Color(0.16, 0.16, 0.18), 32, 5)
		for y: float in [0.9, 2.0, 2.8]:
			mt.ring(E * MeshKit.at(Vector3(0, y, 0)), lerpf(0.655, 0.585, clampf((y - 0.5) / 2.6, 0, 1)), 0.018, Color(0.3, 0.32, 0.36), 56, 6)
		# Piel de la góndola para apoyar registros, remaches y tuberías.
		var nn := 56
		var nac := []
		for j in 27:
			var y := 0.5 + j * 0.1
			var r := lerpf(0.655, 0.65, (y - 0.5) / 0.8) if y < 1.3 else (0.65 if y < 1.5 else (lerpf(0.65, 0.62, y - 1.5) if y < 2.5 else lerpf(0.62, 0.56, (y - 2.5) / 0.6)))
			var ring := PackedVector3Array()
			for i in nn:
				var a := TAU * i / nn
				ring.append(E * Vector3(cos(a) * r, y, sin(a) * r))
			nac.append(ring)
		for pl in [[4.7, 7.6, 2.0, 9.0, 0.1], [10.6, 14.4, 1.0, 6.5, 0.1], [16.0, 22.0, 3.0, 10.0, 0.12], [16.4, 21.6, 15.0, 20.0, 0.12], [5.0, 7.4, 16.0, 21.0, 0.1]]:
			_plate_m(mt, nac, side, 56.0, pl[0], pl[1], 28.0 + pl[2], 28.0 + pl[3], 0.012, dark.lightened(0.1), pl[4])
		for s: float in [0.4, 7.7, 10.3, 25.2]:
			_rivets(mt, nac, s, 0, s, nn, 0.13, 0.011, Color(0.55, 0.57, 0.6))
		for du: float in [11.6, 13.0]:
			var uu := 28.0 + du * side
			var pts := []
			for j: int in [1, 5, 9, 13, 17, 21, 25]:
				pts.append(_sp(nac, j, uu) + _sn(nac, j, uu) * 0.034)
			for j in pts.size() - 1:
				mt.tube(pts[j], pts[j + 1], 0.016 if du < 12.0 else 0.011, Color(0.78, 0.6, 0.3) if du < 12.0 else Color(0.8, 0.82, 0.86), 8)
			for j: int in [3, 11, 19]:
				mt.rbox(_sxf(nac, j, uu, 0.02), Vector3(0.05, 0.045, 0.03), 0.008, BOLT, 1)
		# Pilón que une el motor al casco.
		mt.rbox(B * MeshKit.at(Vector3(1.02 * side, -0.02, 1.9)), Vector3(0.5, 0.2, 2.2), 0.08, hull.darkened(0.12), 3)
		if MeshKit.fine():
			for j in 12:
				_bolt(mt, B * Vector3(1.0 * side, 0.08, 0.95 + j * 0.172), UP, 0.011)

		# Deriva inclinada con perfil, punta roja y timón.
		var fnn := 24
		var fsec := []
		for d in [[0.42, 1.55, 3.2, 0.1, 0.48], [1.2, 2.1, 3.27, 0.07, 0.75], [1.8, 2.55, 3.32, 0.035, 0.96]]:
			fsec.append(_airfoil(fnn, d[3], Vector3(d[4] * side, d[0] + lift, d[1]), Vector3(0, 0, 1), Vector3(1, 0, 0), d[2] - d[1]))
		fsec = MeshKit.resample(fsec, 8)
		var fin_col := func(s: int, i: int) -> Color:
			return accent if s >= 12 else (dark if i == 0 or i == fnn - 1 else hull)
		mt.loft(I, fsec, hull, true, fin_col)
		for face in 2:
			var fu := func(u: float) -> float: return u if face == 0 else fnn - u
			var ua: float = fu.call(8.3)
			var ub: float = fu.call(11.6)
			_plate(mt, fsec, 1.5, 11.0, minf(ua, ub), maxf(ua, ub), 0.01, hull.darkened(0.08), 0.0)
			_seam(mt, fsec, 0.5, fu.call(3.0), 15.5, fu.call(3.0), 0.009, 0.005, seam_c)
			_seam(mt, fsec, 6.0, fu.call(1.5), 6.0, fu.call(8.0), 0.009, 0.005, seam_c)
			_rivets(mt, fsec, 0.6, fu.call(3.6), 11.5, fu.call(3.6), 0.17, 0.009)
			_rivets(mt, fsec, 0.6, fu.call(7.7), 11.5, fu.call(7.7), 0.17, 0.009)
		k.luz(Color(1, 1, 1), 2.5).ball(_sp(fsec, 16, fnn * 0.5) + Vector3(0, 0.0, 0.02), 0.03, Color.WHITE, 8)
		# Toma de aire lateral con labio y rejilla, toberas de maniobra y cañón láser.
		var ix := B * MeshKit.at(Vector3(0.98 * side, 0.2, -0.3), Vector3(0, 0, -18 * side))
		mt.rbox(ix, Vector3(0.16, 0.34, 0.95), 0.05, dark, 3)
		mt.rbox(B * MeshKit.at(Vector3(1.02 * side, 0.2, -0.72), Vector3(0, 0, -18 * side)), Vector3(0.1, 0.26, 0.06), 0.02, Color(0.05, 0.05, 0.07), 1)
		for j in 5:
			mt.rbox(ix * MeshKit.at(Vector3(0.04 * side, -0.1 + j * 0.05, -0.47)), Vector3(0.09, 0.012, 0.04), 0.004, Color(0.5, 0.52, 0.56), 1)
		for j in 6:
			mt.rbox(ix * MeshKit.at(Vector3(0.082 * side, 0, -0.15 + j * 0.11)), Vector3(0.012, 0.24, 0.035), 0.004, hull.darkened(0.2), 1)
		for zz: float in [-3.5, -3.3]:
			mt.tube(B * Vector3(0.36 * side, 0.12, zz), B * Vector3(0.5 * side, 0.2, zz), 0.035, dark, 10, 0.008)
			mt.tube(B * Vector3(0.49 * side, 0.195, zz), B * Vector3(0.505 * side, 0.203, zz), 0.024, Color(0.05, 0.05, 0.07), 8)
		mt.tube(B * Vector3(0.55 * side, -0.28, -3.9), B * Vector3(0.55 * side, -0.28, -2.4), 0.05, dark, 14, 0.015)
		for zz: float in [-3.75, -3.6, -3.45, -3.3]:
			mt.ring(B * MeshKit.at(Vector3(0.55 * side, -0.28, zz), Vector3(90, 0, 0)), 0.052, 0.01, BOLT, 14, 5)
		mt.rbox(B * MeshKit.at(Vector3(0.5 * side, -0.22, -2.9)), Vector3(0.14, 0.14, 0.5), 0.04, hull.darkened(0.15), 2)
		mt.tube(B * Vector3(0.55 * side, -0.28, -4.1), B * Vector3(0.55 * side, -0.28, -3.9), 0.032, Color(0.25, 0.26, 0.3), 10)
		k.luz(BaseModels.GLOW, 3.0).ball(B * Vector3(0.55 * side, -0.28, -4.1), 0.03, BaseModels.GLOW, 8)
		# Luz de aterrizaje con su carcasa.
		mt.lathe(B * MeshKit.along(Vector3(0.7 * side, -0.32, -1.6), Vector3(0.7 * side, -0.42, -1.62)), [Vector2(0.085, 0), Vector2(0.085, 0.05), Vector2(0.065, 0.06)], dark, 16)
		k.luz(Color(1, 0.96, 0.85), 3.0).ball(B * Vector3(0.7 * side, -0.38, -1.6), 0.06, Color.WHITE, 12, Vector3(1, 0.5, 1))

	# Lomo, antenas, sensores, tubo de pitot y baliza.
	mt.rbox(B * MeshKit.at(Vector3(0, 0.76, 1.5)), Vector3(0.26, 0.09, 3.0), 0.04, accent, 3)
	for j in 7:
		mt.rbox(B * MeshKit.at(Vector3(0, 0.808, 0.3 + j * 0.4)), Vector3(0.16, 0.014, 0.22), 0.005, accent.darkened(0.25), 1)
	if MeshKit.fine():
		for j in 16:
			for sx: float in [-0.1, 0.1]:
				_bolt(mt, B * Vector3(sx, 0.805, 0.1 + j * 0.187), UP, 0.009)
	mt.tube(B * Vector3(0, 0.8, 2.4), B * Vector3(0, 1.25, 2.6), 0.016, dark, 8)
	mt.lathe(B * MeshKit.at(Vector3(0, 0.79, 2.4)), [Vector2(0.05, 0), Vector2(0.04, 0.03), Vector2(0.02, 0.05)], dark, 12)
	mt.rbox(B * MeshKit.at(Vector3(0, 0.95, 0.6), Vector3(20, 0, 0)), Vector3(0.03, 0.34, 0.2), 0.012, dark, 2)
	mt.ball(B * Vector3(0, 0.79, 1.1), 0.11, hull.darkened(0.05), 16, Vector3(1, 0.45, 1.6))
	mt.tube(B * Vector3(0, 0.0, -5.35), B * Vector3(0, 0.0, -4.8), 0.014, dark, 8)
	mt.tube(B * Vector3(0, 0.0, -5.0), B * Vector3(0, 0.0, -4.8), 0.022, dark, 8, 0.006)
	for sx: float in [-1.0, 1.0]:
		mt.rbox(B * MeshKit.at(Vector3(0.2 * sx, 0.12, -4.25), Vector3(0, 0, -35 * sx)), Vector3(0.1, 0.012, 0.05), 0.004, dark, 1)
	k.luz(Color(1, 0.2, 0.15), 3.0).ball(B * Vector3(0, 0.85, 2.95), 0.04, Color(1, 0.2, 0.15), 10)
	mt.lathe(B * MeshKit.at(Vector3(0, 0.8, 2.95)), [Vector2(0.06, 0), Vector2(0.05, 0.03), Vector2(0.03, 0.04)], dark, 12)
	k.luz(Color(1, 0.2, 0.15), 3.0).ball(B * Vector3(0, -0.62, 0.4), 0.05, Color(1, 0.2, 0.15), 10, Vector3(1, 0.6, 1))
	# Compuerta ventral y placas de blindaje de la panza.
	_plate(mt, secs, _sz(secs, -0.2), _sz(secs, 1.9), 44.5, 51.5, 0.02, hull.darkened(0.38), 0.15)
	_plate(mt, secs, _sz(secs, -3.5), _sz(secs, -3.1), 42.0, 54.0, 0.02, hull.darkened(0.4), 0.14)
	# Cola: marco y rejilla del escape auxiliar.
	mt.ring(MeshKit.at(Vector3(0, lift + 0.03, 3.26), Vector3(90, 0, 0)), 0.3, 0.03, dark, 28, 8)
	mt.lathe(MeshKit.along(Vector3(0, lift + 0.03, 3.24), Vector3(0, lift + 0.03, 3.4)), [Vector2(0.3, 0), Vector2(0.27, 0.1), Vector2(0.22, 0.1), Vector2(0.2, 0.02), Vector2(0, 0.02)], Color(0.14, 0.14, 0.16), 28)
	for j in 5:
		mt.rbox(MeshKit.at(Vector3(0, lift - 0.13 + j * 0.08, 3.31)), Vector3(0.42 - absf(j - 2) * 0.09, 0.02, 0.05), 0.006, dark, 1)

	if landed:
		for p: Vector3 in [Vector3(-1.4, 0, 1.2), Vector3(1.4, 0, 1.2), Vector3(0, 0, -2.6)]:
			_ship_gear(k, p, hull, dark)
		# Faro del tren de morro.
		mt.tube(Vector3(0, 0.78, -2.69), Vector3(0, 0.78, -2.62), 0.05, dark, 12, 0.008)
		k.luz(Color(1, 0.96, 0.85), 3.0).ball(Vector3(0, 0.78, -2.7), 0.04, Color.WHITE, 10, Vector3(1, 1, 0.5))
		# Escalerilla de acceso a la cabina: largueros, peldaños, ganchos y tacos.
		var la := Vector3(-0.95, 0.02, 0)
		var lb := Vector3(-0.62, lift + 0.3, 0)
		for dz: float in [-1.75, -1.35]:
			mt.tube(la + Vector3(0, 0, dz), lb + Vector3(0, 0, dz), 0.022, dark, 8)
			mt.pipe([lb + Vector3(0, 0, dz), lb + Vector3(0.1, 0.1, dz), lb + Vector3(0.2, 0.06, dz)], 0.022, dark, 8)
			k.mate.rbox(MeshKit.at(la + Vector3(0, 0.01, dz)), Vector3(0.1, 0.05, 0.08), 0.015, RUBBER, 1)
		for i in 6:
			var t := (i + 0.6) / 6.5
			var q := la.lerp(lb, t)
			mt.rbox(MeshKit.at(q + Vector3(0, 0, -1.55)), Vector3(0.07, 0.022, 0.4), 0.008, Color(0.8, 0.82, 0.85), 1)
	var model := k.build("Modelo")
	root.add_child(model)
	return root


# ================================================================ VEHÍCULOS

## Caja de tablas con listones, travesaño diagonal y clavos. Origen en el centro de la base.
static func _crate(k: ModelKit, xf: Transform3D, size: Vector3, col: Color, diag := true) -> void:
	var m: MeshKit = k.mate
	var t := 0.025
	m.rbox(xf * MeshKit.at(Vector3(0, size.y * 0.5, 0)), size - Vector3(t, t, t) * 1.6, 0.004, col.darkened(0.5), 1)
	var rows := maxi(int(round(size.y / 0.13)), 2)
	var ph := size.y / rows
	for f in 4:
		var out: Vector3 = [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][f]
		var half := size.z * 0.5 if f % 2 == 0 else size.x * 0.5
		var length := size.x if f % 2 == 0 else size.z
		var wx := xf * ModelKit.wall_xf(out * (half - t * 0.5), out)
		for r in rows:
			m.rbox(wx * MeshKit.at(Vector3(0, (r + 0.5) * ph, 0)), Vector3(length - 0.012, ph - 0.012, t), 0.006, m.vary(col, 0.06), 1)
		for e: float in [-1.0, 1.0]:
			m.rbox(wx * MeshKit.at(Vector3(e * (length * 0.5 - 0.035), size.y * 0.5, t * 0.85)), Vector3(0.07, size.y, t), 0.006, m.vary(col.darkened(0.14), 0.04), 1)
			if MeshKit.fine():
				for r in rows:
					for dy: float in [-0.22, 0.22]:
						_bolt(m, wx * Vector3(e * (length * 0.5 - 0.035), (r + 0.5 + dy) * ph, t * 1.35), wx.basis.z, 0.007, Color(0.16, 0.14, 0.13), 5)
		for yy: float in [0.035, size.y - 0.035]:
			m.rbox(wx * MeshKit.at(Vector3(0, yy, t * 0.85)), Vector3(length - 0.14, 0.07, t), 0.006, m.vary(col.darkened(0.14), 0.04), 1)
		if diag:
			var dx := length - 0.16
			var dy2 := size.y - 0.16
			m.rbox(wx * MeshKit.at(Vector3(0, size.y * 0.5, t * 0.8), Vector3(0, 0, rad_to_deg(atan2(dy2, dx)) * (1.0 if f % 2 == 0 else -1.0))), Vector3(sqrt(dx * dx + dy2 * dy2), 0.06, t * 0.9), 0.006, m.vary(col.darkened(0.1), 0.04), 1)
	var cols := maxi(int(round(size.z / 0.13)), 2)
	for c in cols:
		m.rbox(xf * MeshKit.at(Vector3(0, size.y - t * 0.5, -size.z * 0.5 + (c + 0.5) * size.z / cols)), Vector3(size.x - 0.012, t, size.z / cols - 0.012), 0.006, m.vary(col, 0.06), 1)
	for e: float in [-1.0, 1.0]:
		m.rbox(xf * MeshKit.at(Vector3(e * (size.x * 0.5 - 0.04), size.y + t * 0.35, 0)), Vector3(0.07, t, size.z), 0.006, m.vary(col.darkened(0.14), 0.04), 1)


## Muelle helicoidal de a a b.
static func _spring(m: MeshKit, a: Vector3, b: Vector3, radius: float, wire: float, turns: float, col: Color) -> void:
	var xf := MeshKit.along(a, b)
	var l := a.distance_to(b)
	var steps := int(turns * MeshKit.pick(6, 8, 12))
	var prev := xf * Vector3(radius, 0, 0)
	for i in range(1, steps + 1):
		var t := float(i) / steps
		var ang := TAU * turns * t
		var q := xf * Vector3(cos(ang) * radius, t * l, sin(ang) * radius)
		m.tube(prev, q, wire, col, 6)
		prev = q


## Faro redondo mirando hacia "dir": aro, cuenco y lente luminosa.
static func _lamp(k: ModelKit, pos: Vector3, dir: Vector3, r: float, light: Color, energy := 3.0, housing := BOLT) -> void:
	var xf := MeshKit.along(pos, pos + dir)
	k.metal.lathe(xf, [Vector2(0, -r * 0.9), Vector2(r * 0.7, -r * 0.8), Vector2(r * 1.1, -r * 0.2), Vector2(r * 1.18, r * 0.25), Vector2(r * 1.05, r * 0.32), Vector2(r * 0.95, r * 0.12)], housing, 20)
	k.luz(light, energy).lathe(xf, [Vector2(r * 0.95, r * 0.1), Vector2(r * 0.7, r * 0.26), Vector2(r * 0.35, r * 0.34), Vector2(0, r * 0.36)], light, 18, true)


## Todoterreno de seis ruedas: chasis, guardabarros, suspensión, cabina acristalada, faros, baca y antena. Mira hacia -Z.
static func rover() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var body := BaseModels.HULL
	var dark := BaseModels.METAL_DARK
	var accent := BaseModels.ACCENT
	var black := Color(0.1, 0.1, 0.12)
	var chrome := Color(0.82, 0.84, 0.88)

	# Chasis: bañera, largueros, protector de bajos y transmisión.
	mt.rbox(MeshKit.at(Vector3(0, 0.6, 0)), Vector3(1.1, 0.3, 2.5), 0.06, dark.darkened(0.25), 2)
	for sx: float in [-1.0, 1.0]:
		mt.rbox(MeshKit.at(Vector3(0.5 * sx, 0.5, 0)), Vector3(0.1, 0.14, 2.56), 0.025, black, 2)
	mt.rbox(MeshKit.at(Vector3(0, 0.47, -1.12), Vector3(-28, 0, 0)), Vector3(1.0, 0.03, 0.42), 0.012, chrome.darkened(0.2), 1)
	mt.tube(Vector3(0, 0.44, -1.0), Vector3(0, 0.44, 1.0), 0.04, dark, 10)
	for z: float in [-0.95, 0.0, 0.95]:
		mt.ball(Vector3(0, 0.42, z), 0.13, dark.darkened(0.1), 14, Vector3(1.2, 0.9, 1))
		mt.tube(Vector3(-0.72, 0.38, z), Vector3(0.72, 0.38, z), 0.035, black, 10)

	# Carrocería: cuerpo, capó con franja roja, rejilla y paneles laterales con remaches.
	mt.rbox(MeshKit.at(Vector3(0, 0.99, 0)), Vector3(1.5, 0.42, 2.6), 0.09, body, 3)
	mt.rbox(MeshKit.at(Vector3(0, 0.95, -1.1)), Vector3(1.53, 0.14, 0.5), 0.045, accent, 3)
	mt.rbox(MeshKit.at(Vector3(0, 1.185, -1.16), Vector3(4, 0, 0)), Vector3(1.1, 0.05, 0.22), 0.02, body.darkened(0.1), 2)
	for j in 6:
		mt.rbox(MeshKit.at(Vector3(-0.375 + j * 0.15, 1.215, -1.16), Vector3(4, 0, 0)), Vector3(0.1, 0.014, 0.16), 0.005, black, 1)
	mt.rbox(MeshKit.at(Vector3(0, 1.07, -1.305)), Vector3(0.66, 0.2, 0.03), 0.012, black, 2)
	for j in 9:
		mt.rbox(MeshKit.at(Vector3(-0.28 + j * 0.07, 1.07, -1.322)), Vector3(0.022, 0.17, 0.02), 0.006, chrome, 1)
	for sx: float in [-1.0, 1.0]:
		var W := ModelKit.wall_xf(Vector3(0.75 * sx, 0.99, 0), Vector3(sx, 0, 0))
		# Franja, puerta de servicio, rejilla, asidero y remaches.
		mt.rbox(W * MeshKit.at(Vector3(0, -0.13, 0.004)), Vector3(2.3, 0.05, 0.012), 0.004, accent, 1)
		mt.rbox(W * MeshKit.at(Vector3(0.62 * sx, 0.04, 0.006)), Vector3(0.56, 0.24, 0.016), 0.006, body.darkened(0.07), 1)
		mt.rbox(W * MeshKit.at(Vector3(-0.72 * sx, 0.04, 0.006)), Vector3(0.4, 0.22, 0.016), 0.006, black, 1)
		for j in 6:
			mt.rbox(W * MeshKit.at(Vector3(-0.72 * sx, -0.045 + j * 0.035, 0.016), Vector3(-30, 0, 0)), Vector3(0.36, 0.008, 0.03), 0.003, dark, 1)
		mt.pipe([W * Vector3(0.44 * sx, 0.04, 0.0), W * Vector3(0.44 * sx, 0.04, 0.04), W * Vector3(0.6 * sx, 0.04, 0.04), W * Vector3(0.6 * sx, 0.04, 0.0)], 0.01, chrome, 6)
		mt.lathe(W * MeshKit.at(Vector3(0.1 * sx, 0.05, 0.0), Vector3(90, 0, 0)), [Vector2(0.06, 0), Vector2(0.06, 0.018), Vector2(0.045, 0.026), Vector2(0, 0.026)], accent.darkened(0.1), 14)
		if MeshKit.fine():
			for j in 22:
				_bolt(mt, W * Vector3(-1.15 + j * 0.1095, 0.16, 0.0), W.basis.z, 0.009)
				_bolt(mt, W * Vector3(-1.15 + j * 0.1095, -0.085, 0.0), W.basis.z, 0.009)
			for q: Vector2 in [Vector2(0.37, 0.13), Vector2(0.87, 0.13), Vector2(0.37, -0.05), Vector2(0.87, -0.05)]:
				_bolt(mt, W * Vector3(q.x * sx, q.y, 0.014), W.basis.z, 0.008)

	# Ruedas, guardabarros y suspensión.
	for sx: float in [-1.0, 1.0]:
		for z: float in [-0.95, 0.0, 0.95]:
			var hub := Vector3(0.85 * sx, 0.38, z)
			_wheel(k, MeshKit.at(hub, Vector3(0, 0, 90)), 0.38, 0.3, 16, chrome.darkened(0.12), 6)
			mt.tube(Vector3(0.6 * sx, 0.38, z), Vector3(0.72 * sx, 0.38, z), 0.1, dark, 14, 0.01)
			# Guardabarros en arco con faldilla.
			var segs := 9
			for j in segs:
				var a0 := deg_to_rad(lerpf(8.0, 172.0, float(j) / segs))
				var a1 := deg_to_rad(lerpf(8.0, 172.0, float(j + 1) / segs))
				var p0 := hub + Vector3(0, sin(a0), cos(a0)) * 0.475
				var p1 := hub + Vector3(0, sin(a1), cos(a1)) * 0.475
				var mid := (p0 + p1) * 0.5
				var yv := (p1 - p0).normalized()
				mt.rbox(Transform3D(Basis(Vector3(1, 0, 0), yv, Vector3(1, 0, 0).cross(yv)), mid + Vector3(-0.02 * sx, 0, 0)), Vector3(0.36, p0.distance_to(p1) + 0.02, 0.03), 0.012, body.darkened(0.05) if j % 8 != 0 else accent, 1)
			m.rbox(MeshKit.at(hub + Vector3(-0.02 * sx, -0.02, 0.487)), Vector3(0.3, 0.18, 0.015), 0.005, RUBBER, 1)
			# Trapecio, amortiguador y muelle.
			for dz: float in [-0.16, 0.16]:
				mt.tube(Vector3(0.5 * sx, 0.5, z + dz), Vector3(0.7 * sx, 0.3, z + dz * 0.3), 0.022, dark, 8)
			mt.tube(Vector3(0.5 * sx, 0.5, z - 0.17), Vector3(0.5 * sx, 0.5, z + 0.17), 0.028, BOLT, 8, 0.005)
			var sa := Vector3(0.6 * sx, 0.84, z + 0.1)
			var sb := Vector3(0.68 * sx, 0.36, z + 0.1)
			mt.tube(sa, sa.lerp(sb, 0.55), 0.034, accent, 10, 0.006)
			mt.tube(sa.lerp(sb, 0.5), sb, 0.02, chrome, 8)
			_spring(mt, sa.lerp(sb, 0.08), sa.lerp(sb, 0.92), 0.052, 0.011, 6.0, Color(0.9, 0.75, 0.2))
			mt.ball(sb, 0.035, BOLT, 8)

	# Cabina: cristal inclinado, armazón, techo con visera e interior.
	var glass := Color(0.35, 0.62, 0.72, 0.36)
	var cab_ring := func(y: float, hw: float, z0: float, z1: float) -> PackedVector3Array:
		var c := 0.05
		return PackedVector3Array([Vector3(-hw + c, y, z0), Vector3(hw - c, y, z0), Vector3(hw, y, z0 + c), Vector3(hw, y, z1 - c),
			Vector3(hw - c, y, z1), Vector3(-hw + c, y, z1), Vector3(-hw, y, z1 - c), Vector3(-hw, y, z0 + c)])
	var c0: PackedVector3Array = cab_ring.call(1.16, 0.69, -1.08, 0.2)
	var c1: PackedVector3Array = cab_ring.call(1.72, 0.63, -0.86, 0.14)
	k.cristal.loft(Transform3D.IDENTITY, [c0, c1], glass, false)
	mt.rbox(MeshKit.at(Vector3(0, 1.19, -0.44)), Vector3(1.46, 0.07, 1.36), 0.03, body, 2)
	for sx: float in [-1.0, 1.0]:
		_bar(mt, Vector3(0.69 * sx, 1.18, -1.07), Vector3(0.63 * sx, 1.72, -0.85), 0.075, 0.075, body, 0.02, 2)
		_bar(mt, Vector3(0.69 * sx, 1.18, 0.19), Vector3(0.63 * sx, 1.72, 0.13), 0.075, 0.075, body, 0.02, 2)
		_bar(mt, Vector3(0.695 * sx, 1.18, -0.42), Vector3(0.635 * sx, 1.72, -0.36), 0.06, 0.07, body, 0.02, 2)
		# Puerta: marco inferior, tirador y retrovisor.
		mt.rbox(MeshKit.at(Vector3(0.745 * sx, 1.0, -0.74)), Vector3(0.02, 0.36, 0.6), 0.008, body.lightened(0.03), 1)
		mt.rbox(MeshKit.at(Vector3(0.76 * sx, 1.1, -0.52)), Vector3(0.02, 0.025, 0.1), 0.008, black, 1)
		mt.tube(Vector3(0.7 * sx, 1.25, -1.04), Vector3(0.86 * sx, 1.32, -1.08), 0.012, black, 6)
		mt.rbox(MeshKit.at(Vector3(0.88 * sx, 1.36, -1.08)), Vector3(0.03, 0.14, 0.09), 0.012, black, 2)
		# Limpiaparabrisas.
		_bar(mt, Vector3(0.3 * sx, 1.2, -1.1), Vector3(0.05 * sx, 1.42, -1.012), 0.014, 0.014, black, 0.004)
	mt.rbox(MeshKit.at(Vector3(0, 1.765, -0.38)), Vector3(1.42, 0.09, 1.16), 0.04, body, 3)
	mt.rbox(MeshKit.at(Vector3(0, 1.75, -0.98), Vector3(14, 0, 0)), Vector3(1.34, 0.035, 0.2), 0.014, body.darkened(0.12), 2)
	mt.rbox(MeshKit.at(Vector3(0, 1.815, -0.36)), Vector3(0.6, 0.02, 0.5), 0.008, dark, 1)
	# Interior: salpicadero con pantallas, volante y dos asientos.
	var seat := Color(0.22, 0.24, 0.3)
	m.rbox(MeshKit.at(Vector3(0, 1.26, -0.9)), Vector3(1.26, 0.16, 0.22), 0.05, Color(0.13, 0.14, 0.17), 2)
	for j in 3:
		k.luz(BaseModels.GLOW, 2.0).rbox(MeshKit.at(Vector3(-0.1 + j * 0.24, 1.3, -0.785), Vector3(-20, 0, 0)), Vector3(0.18, 0.08, 0.01), 0.003, BaseModels.GLOW, 1)
	mt.ring(MeshKit.at(Vector3(-0.34, 1.36, -0.68), Vector3(65, 0, 0)), 0.13, 0.014, black, 20, 6)
	mt.tube(Vector3(-0.34, 1.36, -0.68), Vector3(-0.34, 1.26, -0.86), 0.018, black, 8)
	for j in 3:
		mt.tube(Vector3(-0.34, 1.36, -0.68), MeshKit.at(Vector3(-0.34, 1.36, -0.68), Vector3(65, 0, 0)) * Vector3(cos(TAU * j / 3.0) * 0.13, 0, sin(TAU * j / 3.0) * 0.13), 0.01, black, 6)
	for sx: float in [-1.0, 1.0]:
		m.rbox(MeshKit.at(Vector3(0.34 * sx, 1.27, -0.3)), Vector3(0.42, 0.1, 0.42), 0.04, seat, 2)
		m.rbox(MeshKit.at(Vector3(0.34 * sx, 1.47, -0.08), Vector3(8, 0, 0)), Vector3(0.4, 0.4, 0.09), 0.04, seat, 2)
		m.rbox(MeshKit.at(Vector3(0.34 * sx, 1.66, -0.06), Vector3(8, 0, 0)), Vector3(0.22, 0.1, 0.08), 0.035, accent.darkened(0.2), 2)

	# Morro: faros, intermitentes, defensa tubular y cabrestante.
	for sx: float in [-1.0, 1.0]:
		_lamp(k, Vector3(0.53 * sx, 1.06, -1.3), Vector3(0, 0, -1), 0.09, Color(1.0, 0.95, 0.8), 3.0)
		k.luz(Color(1.0, 0.6, 0.15), 2.0).rbox(MeshKit.at(Vector3(0.68 * sx, 0.9, -1.33)), Vector3(0.1, 0.05, 0.03), 0.012, Color(1.0, 0.6, 0.15), 1)
		mt.pipe([Vector3(0.42 * sx, 0.52, -1.22), Vector3(0.42 * sx, 0.56, -1.4), Vector3(0.42 * sx, 0.9, -1.42), Vector3(0.42 * sx, 0.95, -1.34)], 0.028, black, 10)
		mt.tube(Vector3(0.42 * sx, 0.6, -1.41), Vector3(0.74 * sx, 0.6, -1.36), 0.026, black, 10)
		mt.tube(Vector3(0.42 * sx, 0.86, -1.42), Vector3(0.74 * sx, 0.84, -1.36), 0.026, black, 10)
		mt.tube(Vector3(0.74 * sx, 0.58, -1.36), Vector3(0.74 * sx, 0.86, -1.36), 0.026, black, 10)
		mt.ball(Vector3(0.74 * sx, 0.6, -1.36), 0.028, black, 8)
		mt.ball(Vector3(0.74 * sx, 0.85, -1.36), 0.028, black, 8)
	for y: float in [0.6, 0.73, 0.86]:
		mt.tube(Vector3(-0.42, y, -1.415), Vector3(0.42, y, -1.415), 0.024, black, 10)
	mt.rbox(MeshKit.at(Vector3(0, 0.66, -1.32)), Vector3(0.36, 0.16, 0.14), 0.03, dark, 2)
	mt.tube(Vector3(-0.13, 0.66, -1.38), Vector3(0.13, 0.66, -1.38), 0.055, chrome.darkened(0.3), 14, 0.008)
	for j in 8:
		mt.ring(MeshKit.at(Vector3(-0.1 + j * 0.028, 0.66, -1.38), Vector3(0, 0, 90)), 0.056, 0.007, Color(0.45, 0.42, 0.38), 14, 4)
	k.luz(accent.lightened(0.2), 1.2).rbox(MeshKit.at(Vector3(0, 0.56, -1.4)), Vector3(0.05, 0.06, 0.03), 0.01, accent, 1)
	# Barra de focos del techo.
	mt.tube(Vector3(-0.58, 1.86, -0.86), Vector3(0.58, 1.86, -0.86), 0.02, black, 8)
	for x: float in [-0.48, -0.16, 0.16, 0.48]:
		_lamp(k, Vector3(x, 1.9, -0.88), Vector3(0, -0.08, -1), 0.065, Color(1.0, 0.95, 0.8), 2.5, black)
	for x: float in [-0.58, 0.58]:
		mt.tube(Vector3(x, 1.8, -0.86), Vector3(x, 1.87, -0.86), 0.016, black, 6)

	# Baca con barandilla, travesaños y equipaje atado.
	for sx: float in [-1.0, 1.0]:
		mt.pipe([Vector3(0.62 * sx, 1.8, -0.7), Vector3(0.62 * sx, 1.92, -0.66), Vector3(0.62 * sx, 1.92, 0.1), Vector3(0.62 * sx, 1.8, 0.14)], 0.018, black, 8)
		for z: float in [-0.4, -0.14]:
			mt.tube(Vector3(0.62 * sx, 1.8, z), Vector3(0.62 * sx, 1.92, z), 0.013, black, 6)
	for z: float in [-0.66, -0.38, -0.1, 0.1]:
		mt.tube(Vector3(-0.62, 1.92 if z > -0.6 and z < 0.05 else 1.92, z), Vector3(0.62, 1.92, z), 0.014, black, 6)
	for j in 7:
		m.rbox(MeshKit.at(Vector3(-0.54 + j * 0.18, 1.845, -0.28)), Vector3(0.15, 0.02, 0.72), 0.006, m.vary(BaseModels.WOOD_LIGHT.darkened(0.1), 0.05), 1)
	_crate(k, MeshKit.at(Vector3(-0.28, 1.855, -0.34), Vector3(0, 6, 0)), Vector3(0.52, 0.24, 0.4), BaseModels.WOOD_LIGHT.darkened(0.08), false)
	# Saco de dormir enrollado con correas y bidón.
	m.tube(Vector3(0.08, 1.95, -0.02), Vector3(0.54, 1.95, -0.02), 0.095, Color(0.3, 0.45, 0.32), 16, 0.03)
	for x: float in [0.18, 0.44]:
		m.ring(MeshKit.at(Vector3(x, 1.95, -0.02), Vector3(0, 0, 90)), 0.096, 0.008, Color(0.2, 0.16, 0.12), 16, 4)
	mt.rbox(MeshKit.at(Vector3(0.34, 1.99, -0.42)), Vector3(0.36, 0.27, 0.16), 0.04, accent.darkened(0.05), 3)
	mt.tube(Vector3(0.24, 2.125, -0.42), Vector3(0.24, 2.16, -0.42), 0.03, black, 10, 0.006)
	mt.pipe([Vector3(0.32, 2.12, -0.42), Vector3(0.32, 2.16, -0.42), Vector3(0.44, 2.16, -0.42), Vector3(0.44, 2.12, -0.42)], 0.012, accent.darkened(0.3), 6)
	mt.rbox(MeshKit.at(Vector3(0.34, 1.99, -0.338)), Vector3(0.22, 0.14, 0.01), 0.004, accent.darkened(0.25), 1)

	# Módulo trasero de equipo: armario con lamas, depósito, rueda de repuesto y escape.
	mt.rbox(MeshKit.at(Vector3(0, 1.3, 0.75)), Vector3(1.3, 0.35, 0.9), 0.05, dark, 3)
	for sx: float in [-1.0, 1.0]:
		mt.rbox(MeshKit.at(Vector3(0.655 * sx, 1.3, 0.75)), Vector3(0.016, 0.24, 0.6), 0.006, black, 1)
		for j in 6:
			mt.rbox(MeshKit.at(Vector3(0.665 * sx, 1.21 + j * 0.036, 0.75), Vector3(0, 0, 30 * sx)), Vector3(0.03, 0.008, 0.56), 0.003, dark.lightened(0.15), 1)
	mt.rbox(MeshKit.at(Vector3(0, 1.3, 1.205)), Vector3(1.0, 0.24, 0.016), 0.006, dark.lightened(0.1), 1)
	mt.rbox(MeshKit.at(Vector3(0.3, 1.3, 1.22)), Vector3(0.08, 0.03, 0.03), 0.01, chrome, 1)
	k.luz(BaseModels.GLOW, 2.0).rbox(MeshKit.at(Vector3(-0.3, 1.33, 1.216)), Vector3(0.16, 0.06, 0.01), 0.003, BaseModels.GLOW, 1)
	if MeshKit.fine():
		for j in 10:
			for y: float in [1.2, 1.4]:
				_bolt(mt, Vector3(-0.45 + j * 0.1, y, 1.213), Vector3(0, 0, 1), 0.008)
	_wheel(k, MeshKit.at(Vector3(-0.2, 1.585, 0.76)), 0.34, 0.2, 14, chrome.darkened(0.12), 6)
	mt.tube(Vector3(-0.2, 1.47, 0.76), Vector3(-0.2, 1.72, 0.76), 0.03, BOLT, 8, 0.006)
	mt.rbox(MeshKit.at(Vector3(-0.2, 1.715, 0.76)), Vector3(0.16, 0.02, 0.05), 0.008, black, 1)
	mt.tube(Vector3(0.42, 1.475, 0.5), Vector3(0.42, 1.475, 1.02), 0.13, accent.lightened(0.05), 20, 0.03)
	mt.tube(Vector3(0.42, 1.59, 0.76), Vector3(0.42, 1.635, 0.76), 0.04, chrome, 10, 0.006)
	for z: float in [0.6, 0.92]:
		mt.ring(MeshKit.at(Vector3(0.42, 1.475, z), Vector3(90, 0, 0)), 0.131, 0.01, black, 20, 4)
	mt.tube(Vector3(-0.6, 1.2, 0.34), Vector3(-0.6, 2.02, 0.34), 0.045, chrome.darkened(0.25), 12, 0.008)
	mt.tube(Vector3(-0.6, 1.45, 0.34), Vector3(-0.6, 1.9, 0.34), 0.058, black, 12, 0.008)
	mt.rbox(MeshKit.at(Vector3(-0.6, 2.05, 0.36), Vector3(-30, 0, 0)), Vector3(0.1, 0.012, 0.1), 0.004, black, 1)
	# Trasera: pilotos, parachoques, enganche y matrícula.
	mt.rbox(MeshKit.at(Vector3(0, 0.66, 1.34)), Vector3(1.4, 0.14, 0.1), 0.035, black, 3)
	for sx: float in [-1.0, 1.0]:
		k.luz(Color(1.0, 0.15, 0.1), 2.5).rbox(MeshKit.at(Vector3(0.58 * sx, 1.05, 1.305)), Vector3(0.14, 0.1, 0.03), 0.012, Color(1.0, 0.15, 0.1), 1)
		k.luz(Color(1.0, 0.6, 0.15), 2.0).rbox(MeshKit.at(Vector3(0.58 * sx, 0.94, 1.305)), Vector3(0.14, 0.05, 0.03), 0.012, Color(1.0, 0.6, 0.15), 1)
		mt.rbox(MeshKit.at(Vector3(0.58 * sx, 1.01, 1.3)), Vector3(0.18, 0.2, 0.02), 0.008, black, 1)
		mt.rbox(MeshKit.at(Vector3(0.45 * sx, 0.58, 1.3)), Vector3(0.08, 0.16, 0.16), 0.02, dark, 1)
	mt.rbox(MeshKit.at(Vector3(0, 0.56, 1.36)), Vector3(0.1, 0.06, 0.16), 0.015, dark, 1)
	mt.ball(Vector3(0, 0.62, 1.42), 0.04, chrome, 12)
	mt.rbox(MeshKit.at(Vector3(0, 0.95, 1.305)), Vector3(0.36, 0.14, 0.012), 0.005, BaseModels.PAINT, 1)
	# Antena con base de muelle y pequeña parabólica.
	mt.lathe(MeshKit.at(Vector3(0.56, 1.81, 0.02)), [Vector2(0.05, 0), Vector2(0.045, 0.03), Vector2(0.025, 0.05), Vector2(0.02, 0.06)], black, 12)
	_spring(mt, Vector3(0.56, 1.86, 0.02), Vector3(0.56, 1.98, 0.02), 0.018, 0.006, 5.0, chrome)
	mt.tube(Vector3(0.56, 1.96, 0.02), Vector3(0.6, 2.85, 0.1), 0.007, black, 6)
	k.luz(Color(1, 0.2, 0.15), 3.0).ball(Vector3(0.6, 2.86, 0.1), 0.022, Color(1, 0.2, 0.15), 8)
	mt.tube(Vector3(-0.5, 1.81, 0.0), Vector3(-0.5, 1.98, 0.0), 0.014, black, 6)
	var dish := MeshKit.at(Vector3(-0.5, 2.0, 0.0), Vector3(-50, 20, 0))
	mt.lathe(dish, [Vector2(0, 0), Vector2(0.07, 0.01), Vector2(0.13, 0.04), Vector2(0.17, 0.09), Vector2(0.175, 0.09), Vector2(0.135, 0.03), Vector2(0.07, -0.005), Vector2(0, -0.015)], body, 20)
	mt.tube(dish * Vector3(0, 0, 0), dish * Vector3(0, 0.15, 0), 0.006, black, 5)
	mt.ball(dish * Vector3(0, 0.15, 0), 0.016, black, 8)
	return k.build("Todoterreno")
