class_name FarmModels
extends RefCounted
## Modelos de alto detalle de la granja: granero, silo, molino, huerto, animales…

const UP := Vector3.UP


# ================================================================ GRANERO

const ROOF_PROFILE := [Vector2(-4.9, 3.95), Vector2(-3.6, 6.05), Vector2(0, 7.35), Vector2(3.6, 6.05), Vector2(4.9, 3.95)]
const GABLE_PROFILE := [Vector2(-4.5, 4.0), Vector2(-3.3, 5.7), Vector2(0, 6.9), Vector2(3.3, 5.7), Vector2(4.5, 4.0)]


static func _gable(x: float) -> float:
	for i in GABLE_PROFILE.size() - 1:
		var a: Vector2 = GABLE_PROFILE[i]
		var b: Vector2 = GABLE_PROFILE[i + 1]
		if x >= a.x and x <= b.x:
			return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
	return 4.0


## Pared de tablones verticales. "top" devuelve la altura del muro en cada punto.
static func _planks(m: MeshKit, center: Vector3, out: Vector3, length: float, y0: float, top: Callable, col: Color, pw := 0.3) -> void:
	var dir := UP.cross(out)
	var n := int(round(length / pw))
	pw = length / n
	for i in n:
		var x := -length * 0.5 + (i + 0.5) * pw
		var h: float = float(top.call(x)) - y0 - m.rand(0.0, 0.03)
		var pos := center + dir * x + UP * (y0 + h * 0.5) + out * m.rand(0.0, 0.02)
		m.rbox(Transform3D(Basis(dir, UP, out), pos), Vector3(pw - 0.022, h, 0.08), 0.02, m.vary(col, 0.07), 1)
		# Clavos arriba y abajo.
		for yy in [y0 + 0.25, y0 + h - 0.3]:
			m.rbox(Transform3D(Basis(dir, UP, out), center + dir * x + UP * yy + out * 0.045), Vector3(0.035, 0.035, 0.02), 0.01, Color(0.16, 0.14, 0.13), 1)


static func _window(k: ModelKit, xf: Transform3D, w: float, h: float, shutters := true) -> void:
	var trim := BaseModels.WOOD_LIGHT
	k.luz(BaseModels.WARM, 1.6).rbox(xf, Vector3(w, h, 0.04), 0.005, BaseModels.WARM, 1)
	var t := 0.11
	k.mate.rbox(xf * MeshKit.at(Vector3(0, h * 0.5 + t * 0.5, 0.03)), Vector3(w + t * 2.6, t * 1.3, 0.16), 0.025, trim)
	k.mate.rbox(xf * MeshKit.at(Vector3(0, -h * 0.5 - t * 0.5, 0.05)), Vector3(w + t * 3.4, t, 0.26), 0.025, trim)
	for s in [-1.0, 1.0]:
		k.mate.rbox(xf * MeshKit.at(Vector3(s * (w * 0.5 + t * 0.5), 0, 0.03)), Vector3(t, h, 0.14), 0.025, trim)
	# Cuarterones.
	k.mate.rbox(xf * MeshKit.at(Vector3(0, 0, 0.03)), Vector3(0.045, h, 0.05), 0.01, trim, 1)
	k.mate.rbox(xf * MeshKit.at(Vector3(0, 0, 0.03)), Vector3(w, 0.045, 0.05), 0.01, trim, 1)
	if shutters:
		for s in [-1.0, 1.0]:
			var cx: float = s * (w * 0.5 + t + w * 0.26)
			k.mate.rbox(xf * MeshKit.at(Vector3(cx, 0, 0.02)), Vector3(w * 0.5, h + 0.1, 0.05), 0.012, BaseModels.WOOD.darkened(0.25), 1)
			for i in 7:
				k.mate.rbox(xf * MeshKit.at(Vector3(cx, -h * 0.5 + 0.1 + i * (h - 0.1) / 7.0, 0.055), Vector3(-28, 0, 0)),
					Vector3(w * 0.42, 0.09, 0.025), 0.008, k.mate.vary(Color(0.36, 0.5, 0.42), 0.04), 1)


static func _barrel(k: ModelKit, pos: Vector3, s := 1.0) -> void:
	var prof := [Vector2(0, 0)]
	for i in 9:
		var t := i / 8.0
		prof.append(Vector2((0.36 + 0.09 * sin(t * PI)) * s, t * 1.05 * s))
	prof.append(Vector2(0.3 * s, 1.0 * s))
	prof.append(Vector2(0, 1.0 * s))
	k.mate.lathe(MeshKit.at(pos), prof, BaseModels.WOOD.lightened(0.08), 20, false)
	for y in [0.16, 0.52, 0.88]:
		k.metal.ring(MeshKit.at(pos + Vector3(0, y * s, 0)), (0.37 + 0.09 * sin(y / 1.05 * PI)) * s, 0.022 * s, BaseModels.METAL_DARK, 20, 6)


static func barn() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var dark := Color(0.17, 0.11, 0.08)
	m.rbox(MeshKit.at(Vector3(0, 2.0, 0)), Vector3(8.86, 4.0, 5.86), 0.02, dark, 1)
	var gable := PackedVector3Array()
	var gable2 := PackedVector3Array()
	for p: Vector2 in GABLE_PROFILE:
		gable.append(Vector3(p.x, p.y + 0.06, -3.02))
		gable2.append(Vector3(p.x, p.y + 0.06, 3.02))
	m.loft(Transform3D.IDENTITY, [gable, gable2], BaseModels.WOOD.darkened(0.12))

	# Zócalo de piedra.
	for side in [[Vector3(0, 0, 3.0), Vector3(0, 0, 1), 9.2], [Vector3(0, 0, -3.0), Vector3(0, 0, -1), 9.2],
			[Vector3(4.5, 0, 0), Vector3(1, 0, 0), 6.0], [Vector3(-4.5, 0, 0), Vector3(-1, 0, 0), 6.0]]:
		var out: Vector3 = side[1]
		var dir := UP.cross(out)
		for row in 2:
			var x: float = -side[2] * 0.5 - (0.2 if row == 1 else 0.0)
			while x < side[2] * 0.5:
				var w: float = m.rand(0.38, 0.7)
				m.rbox(Transform3D(Basis(dir, UP, out), side[0] + dir * (x + w * 0.5) + UP * (0.13 + row * 0.25) + out * 0.03),
					Vector3(w - 0.03, 0.24, 0.3 + m.rand(0.0, 0.06)), 0.07, m.vary(BaseModels.ROCK, 0.07), 2)
				x += w

	# Paredes de tablones y frontones.
	var flat_top := func(_x: float) -> float: return 4.0
	var gable_top := func(x: float) -> float: return _gable(x) - 0.05
	_planks(m, Vector3(0, 0, 3.0), Vector3(0, 0, 1), 9.0, 0.5, gable_top, BaseModels.WOOD)
	_planks(m, Vector3(0, 0, -3.0), Vector3(0, 0, -1), 9.0, 0.5, gable_top, BaseModels.WOOD)
	_planks(m, Vector3(4.5, 0, 0), Vector3(1, 0, 0), 6.0, 0.5, flat_top, BaseModels.WOOD)
	_planks(m, Vector3(-4.5, 0, 0), Vector3(-1, 0, 0), 6.0, 0.5, flat_top, BaseModels.WOOD)

	# Postes de esquina, cinta a media altura y rodapié.
	var trim := BaseModels.WOOD_LIGHT
	for x in [-4.5, 4.5]:
		for z in [-3.0, 3.0]:
			m.rbox(MeshKit.at(Vector3(x, 2.25, z)), Vector3(0.34, 3.6, 0.34), 0.05, m.vary(trim, 0.03))
	for z in [-3.08, 3.08]:
		m.rbox(MeshKit.at(Vector3(0, 4.0, z)), Vector3(9.4, 0.3, 0.14), 0.04, trim)
	for x in [-4.58, 4.58]:
		m.rbox(MeshKit.at(Vector3(x, 3.85, 0)), Vector3(0.14, 0.3, 6.2), 0.04, trim)

	# Tejado: tablero, tejas solapadas, cumbrera y aleros.
	var z_axis := Vector3(0, 0, 1)
	for i in ROOF_PROFILE.size() - 1:
		var a: Vector2 = ROOF_PROFILE[i]
		var b: Vector2 = ROOF_PROFILE[i + 1]
		var xdir := Vector3(b.x - a.x, b.y - a.y, 0).normalized()
		var ndir := z_axis.cross(xdir)
		var length := a.distance_to(b)
		var mid := Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0)
		m.rbox(Transform3D(Basis(xdir, ndir, z_axis), mid), Vector3(length + 0.1, 0.14, 6.7), 0.03, Color(0.24, 0.18, 0.15), 1)
		var sgn := 1.0 if xdir.y > 0.0 else -1.0
		var tilt := deg_to_rad(7.0) * sgn
		var sx := (xdir * cos(tilt) - ndir * sin(tilt)).normalized()
		var sy := z_axis.cross(sx)
		var rows := int(length / 0.27)
		for r in rows + 1:
			var s := (r + 0.5) * length / (rows + 1)
			var stagger := 0.17 if r % 2 == 0 else 0.0
			for c in 21:
				var zz := -3.4 + c * 0.34 + stagger
				if zz > 3.42:
					continue
				var col: Color = m.vary(BaseModels.ROOF, 0.05)
				if m.rand(0, 1) < 0.06:
					col = col.lerp(Color(0.36, 0.42, 0.3), 0.5)
				var pos := Vector3(a.x, a.y, 0) + xdir * s + ndir * 0.115 + z_axis * zz
				m.rbox(Transform3D(Basis(sx, sy, z_axis), pos), Vector3(0.4, 0.045, 0.315 + m.rand(-0.01, 0.01)), 0.014, col, 1)
		# Tablas de alero en los dos frentes.
		for z in [-3.36, 3.36]:
			m.rbox(Transform3D(Basis(xdir, ndir, z_axis), mid + Vector3(0, -0.02, z)), Vector3(length + 0.14, 0.3, 0.09), 0.025, trim)
	k.metal.tube(Vector3(0, 7.46, -3.45), Vector3(0, 7.46, 3.45), 0.13, BaseModels.METAL_DARK, 12, 0.03)
	for x in [-3.6, 3.6]:
		k.metal.tube(Vector3(x, 6.15, -3.42), Vector3(x, 6.15, 3.42), 0.06, BaseModels.METAL_DARK, 8)
	# Canalones y bajantes.
	for x in [-4.98, 4.98]:
		k.metal.tube(Vector3(x, 3.86, -3.4), Vector3(x, 3.86, 3.4), 0.09, BaseModels.METAL, 10, 0.02)
		var s := signf(x)
		k.metal.pipe([Vector3(x, 3.8, 3.2), Vector3(x - s * 0.3, 3.5, 3.2), Vector3(x - s * 0.3, 0.3, 3.2), Vector3(x - s * 0.1, 0.12, 3.35)], 0.06, BaseModels.METAL, 10)
		for y in [1.0, 2.2, 3.2]:
			k.metal.ring(MeshKit.at(Vector3(x - s * 0.3, y, 3.2)), 0.065, 0.018, BaseModels.METAL_DARK, 10, 5)

	# Portón corredero.
	var door := ModelKit.wall_xf(Vector3(1.6, 0, 3.12), Vector3(0, 0, 1))
	var door_col := BaseModels.WOOD.lightened(0.14)
	for i in 12:
		m.rbox(door * MeshKit.at(Vector3(-1.6 + (i + 0.5) * 3.2 / 12.0, 1.62, 0)), Vector3(3.2 / 12.0 - 0.02, 3.0, 0.07), 0.018, m.vary(door_col, 0.05), 1)
	for p in [[0.0, 3.08, 3.45, 0.24], [0.0, 0.2, 3.45, 0.24]]:
		m.rbox(door * MeshKit.at(Vector3(p[0], p[1], 0.06)), Vector3(p[2], p[3], 0.08), 0.025, trim)
	for x in [-1.6, 1.6]:
		m.rbox(door * MeshKit.at(Vector3(x, 1.62, 0.06)), Vector3(0.24, 3.1, 0.08), 0.025, trim)
	for a in [41.0, -41.0]:
		m.rbox(door * MeshKit.at(Vector3(0, 1.62, 0.07), Vector3(0, 0, a)), Vector3(4.15, 0.2, 0.07), 0.02, trim)
	k.metal.tube(Vector3(-0.6, 3.42, 3.2), Vector3(4.2, 3.42, 3.2), 0.05, BaseModels.METAL_DARK, 10, 0.01)
	for x in [0.5, 2.7]:
		k.metal.tube(Vector3(x, 3.42, 3.14), Vector3(x, 3.42, 3.26), 0.11, BaseModels.METAL_DARK, 14, 0.02)
		k.metal.rbox(MeshKit.at(Vector3(x, 3.25, 3.2)), Vector3(0.1, 0.3, 0.04), 0.01, BaseModels.METAL_DARK, 1)
	k.metal.pipe([Vector3(0.35, 1.3, 3.2), Vector3(0.35, 1.3, 3.3), Vector3(0.35, 1.9, 3.3), Vector3(0.35, 1.9, 3.2)], 0.03, BaseModels.METAL_DARK, 8)
	for y in [0.75, 2.5]:
		k.metal.rbox(MeshKit.at(Vector3(1.6, y, 3.22)), Vector3(3.0, 0.1, 0.02), 0.008, BaseModels.METAL_BAND, 1)
		for i in 9:
			k.metal.ball(Vector3(0.3 + i * 0.33, y, 3.235), 0.026, BaseModels.METAL_DARK, 6)

	# Ventanas.
	_window(k, ModelKit.wall_xf(Vector3(-2.9, 2.3, 3.07), Vector3(0, 0, 1)), 0.85, 1.05)
	_window(k, ModelKit.wall_xf(Vector3(-1.05, 2.3, 3.07), Vector3(0, 0, 1)), 0.85, 1.05)
	_window(k, ModelKit.wall_xf(Vector3(0, 5.35, 3.07), Vector3(0, 0, 1)), 1.0, 0.9, false)
	_window(k, ModelKit.wall_xf(Vector3(0, 5.35, -3.07), Vector3(0, 0, -1)), 1.0, 0.9, false)
	for z in [-1.5, 1.2]:
		_window(k, ModelKit.wall_xf(Vector3(-4.57, 2.3, z), Vector3(-1, 0, 0)), 0.85, 1.05)
		_window(k, ModelKit.wall_xf(Vector3(4.57, 2.3, z), Vector3(1, 0, 0)), 0.85, 1.05)
	# Polea y viga del altillo.
	m.rbox(MeshKit.at(Vector3(0, 6.45, 3.5)), Vector3(0.16, 0.16, 1.1), 0.03, trim)
	k.metal.tube(Vector3(0, 6.3, 3.95), Vector3(0, 5.9, 3.95), 0.015, BaseModels.METAL_DARK, 6)
	k.metal.ring(MeshKit.at(Vector3(0, 6.22, 3.95), Vector3(0, 0, 90)), 0.09, 0.03, BaseModels.METAL_DARK, 14, 6)

	# Farol sobre el portón.
	k.metal.pipe([Vector3(3.55, 3.3, 3.12), Vector3(3.55, 3.3, 3.5), Vector3(3.55, 3.12, 3.5)], 0.025, BaseModels.METAL_DARK, 8)
	k.metal.lathe(MeshKit.at(Vector3(3.55, 3.02, 3.5)), [Vector2(0.03, 0.12), Vector2(0.17, 0.0), Vector2(0.15, -0.02), Vector2(0, 0.08)], BaseModels.METAL_DARK, 12)
	k.luz(BaseModels.WARM, 3.5).ball(Vector3(3.55, 2.94, 3.5), 0.09, BaseModels.WARM, 10)

	# Paneles solares con sus células.
	var pa: Vector2 = ROOF_PROFILE[2]
	var pb: Vector2 = ROOF_PROFILE[3]
	var pdir := Vector3(pb.x - pa.x, pb.y - pa.y, 0).normalized()
	var pn := z_axis.cross(pdir)
	for i in 3:
		var pxf := Transform3D(Basis(pdir, pn, z_axis), Vector3(pa.x, pa.y, 0) + pdir * 2.0 + pn * 0.33 + z_axis * (-2.0 + i * 1.95))
		k.metal.rbox(pxf, Vector3(2.3, 0.06, 1.7), 0.02, BaseModels.METAL, 1)
		for cx in 5:
			for cz in 4:
				k.metal.rbox(pxf * MeshKit.at(Vector3(-0.9 + cx * 0.45, 0.04, -0.6 + cz * 0.4)), Vector3(0.41, 0.025, 0.36), 0.008,
					k.metal.vary(BaseModels.SOLAR, 0.025), 1)
		for cx in [-0.9, 0.9]:
			for cz in [-0.65, 0.65]:
				k.metal.tube(pxf * Vector3(cx, -0.03, cz), pxf * Vector3(cx, -0.24, cz), 0.03, BaseModels.METAL_DARK, 6)

	# Antena parabólica.
	k.metal.tube(Vector3(-2.5, 6.35, -1.5), Vector3(-2.5, 7.75, -1.5), 0.05, BaseModels.METAL_DARK, 10)
	var dish := MeshKit.at(Vector3(-2.5, 7.8, -1.5), Vector3(40, 0, 20))
	var dp := []
	for i in 9:
		var r := 0.78 * i / 8.0
		dp.append(Vector2(r, 0.36 * pow(r / 0.78, 2.0)))
	for i in 9:
		var r := 0.76 * (8 - i) / 8.0
		dp.append(Vector2(r, 0.36 * pow(r / 0.78, 2.0) + 0.025))
	k.metal.lathe(dish, dp, BaseModels.METAL, 28, true)
	k.metal.ring(dish * MeshKit.at(Vector3(0, 0.37, 0)), 0.78, 0.022, BaseModels.METAL_DARK, 28, 6)
	for a in 3:
		var ang := TAU * a / 3.0
		k.metal.tube(dish * Vector3(cos(ang) * 0.7, 0.3, sin(ang) * 0.7), dish * Vector3(0, 0.75, 0), 0.012, BaseModels.METAL_DARK, 5)
	k.metal.ball(dish * Vector3(0, 0.75, 0), 0.06, BaseModels.METAL_DARK, 8)

	# Linterna de ventilación en la cumbrera, con veleta.
	m.rbox(MeshKit.at(Vector3(0, 7.75, 1.2)), Vector3(1.0, 0.7, 1.0), 0.03, BaseModels.WOOD.lightened(0.05))
	for s in [-1.0, 1.0]:
		for i in 4:
			m.rbox(MeshKit.at(Vector3(s * 0.51, 7.55 + i * 0.14, 1.2), Vector3(0, 0, -30 * s)), Vector3(0.03, 0.12, 0.8), 0.008, BaseModels.WOOD_LIGHT, 1)
			m.rbox(MeshKit.at(Vector3(0, 7.55 + i * 0.14, 1.2 + s * 0.51), Vector3(30 * s, 0, 0)), Vector3(0.8, 0.12, 0.03), 0.008, BaseModels.WOOD_LIGHT, 1)
	m.lathe(MeshKit.at(Vector3(0, 8.1, 1.2), Vector3(0, 45, 0)), [Vector2(0.95, 0), Vector2(0, 0.7)], BaseModels.ROOF.darkened(0.1), 4)
	k.metal.tube(Vector3(0, 8.75, 1.2), Vector3(0, 9.6, 1.2), 0.02, BaseModels.METAL_DARK, 6)
	k.metal.rbox(MeshKit.at(Vector3(0, 9.4, 1.2), Vector3(0, 30, 0)), Vector3(0.9, 0.03, 0.03), 0.008, BaseModels.METAL_DARK, 1)
	k.metal.lathe(MeshKit.at(Vector3(0.39, 9.4, 0.975), Vector3(0, 30, -90)), [Vector2(0.09, 0), Vector2(0, 0.2)], BaseModels.ACCENT, 4)
	k.metal.ball(Vector3(0, 9.62, 1.2), 0.05, BaseModels.PAINT, 8)

	# Alrededores: barriles, balas de heno y escalera de mano.
	_barrel(k, Vector3(-3.6, 0, 3.75))
	_barrel(k, Vector3(-4.2, 0, 4.45), 0.85)
	for p in [[Vector3(4.0, 0.3, 3.9), 0.0], [Vector3(4.05, 0.9, 3.9), 8.0], [Vector3(2.9, 0.3, 4.3), 80.0]]:
		var hx := MeshKit.at(p[0], Vector3(0, p[1], 0))
		m.rbox(hx, Vector3(1.1, 0.58, 0.6), 0.09, m.vary(Color(0.82, 0.7, 0.36), 0.04), 3)
		for bx in [-0.3, 0.3]:
			m.rbox(hx * MeshKit.at(Vector3(bx, 0, 0)), Vector3(0.04, 0.6, 0.62), 0.015, Color(0.45, 0.33, 0.2), 1)
	var la := Vector3(5.2, 0, -1.3)
	var lb := Vector3(4.62, 3.7, -1.3)
	for dz in [-0.25, 0.25]:
		m.rbox(MeshKit.along(la + Vector3(0, 0, dz), lb + Vector3(0, 0, dz)) * MeshKit.at(Vector3(0, la.distance_to(lb) * 0.5, 0)), Vector3(0.07, la.distance_to(lb), 0.05), 0.015, trim, 1)
	for i in 10:
		var p: Vector3 = la.lerp(lb, (i + 0.7) / 11.0)
		m.tube(p + Vector3(0, 0, -0.25), p + Vector3(0, 0, 0.25), 0.022, trim, 6)
	return k.build("Granero")


# ================================================================ UTILIDADES

const BOLT := Color(0.2, 0.21, 0.24)
const CONCRETE := Color(0.63, 0.61, 0.58)


## Dirección horizontal a "deg" grados (0 = +X, 90 = +Z).
static func _dir(deg: float) -> Vector3:
	var a := deg_to_rad(deg)
	return Vector3(cos(a), 0, sin(a))


## Remache o cabeza de tornillo que sale de "pos" hacia "out".
static func _bolt(m: MeshKit, pos: Vector3, out: Vector3, r := 0.02, col := BOLT) -> void:
	m.tube(pos - out * r * 0.2, pos + out * r * 0.8, r, col, 6)


## Puntos de un arco (grados) en el plano (ax, ay).
static func _arc(center: Vector3, ax: Vector3, ay: Vector3, r: float, a0: float, a1: float, n: int) -> Array:
	var pts := []
	for i in n + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(i) / n))
		pts.append(center + ax * (cos(a) * r) + ay * (sin(a) * r))
	return pts


## Barra de sección rectangular de a a b; "face" orienta la cara de ancho "w".
static func _bar(m: MeshKit, a: Vector3, b: Vector3, w: float, d: float, col: Color, r := 0.01, k := 1, face := Vector3.ZERO) -> void:
	var l := a.distance_to(b)
	if l < 0.001:
		return
	var xf := MeshKit.along(a, b)
	if face != Vector3.ZERO:
		var y := (b - a) / l
		var x := y.cross(face)
		if x.length_squared() > 1e-6:
			x = x.normalized()
			xf = Transform3D(Basis(x, y, x.cross(y).normalized()), a)
	m.rbox(xf * MeshKit.at(Vector3(0, l * 0.5, 0)), Vector3(w, l, d), r, col, k)


## Anillo elíptico alrededor de "c" en el plano (ax, ay); "sq" > 2 lo cuadra.
static func _oval(c: Vector3, ax: Vector3, ay: Vector3, rx: float, ry: float, n: int, sq := 2.0) -> PackedVector3Array:
	var ring := PackedVector3Array()
	var e := 2.0 / sq
	for i in n:
		var a := TAU * i / n
		var ca := cos(a)
		var sa := sin(a)
		ring.append(c + ax * (signf(ca) * pow(absf(ca), e) * rx) + ay * (signf(sa) * pow(absf(sa), e) * ry))
	return ring


## Hoja de doble cara: nace en "base", crece hacia "dir" y se arquea "droop" grados hacia abajo.
## "shape" < 1 la ensancha cerca de la base, > 1 cerca de la punta; "fold" levanta los bordes.
static func _leaf(m: MeshKit, base: Vector3, dir: Vector3, length: float, width: float, col: Color, droop := 40.0, fold := 0.25, segs := 6, shape := 0.8) -> Vector3:
	var n: int = MeshKit.pick(maxi(segs / 2, 2), maxi(segs * 2 / 3, 2), segs)
	var d := dir.normalized()
	var side := d.cross(UP)
	if side.length_squared() < 1e-4:
		side = Vector3.RIGHT
	side = side.normalized()
	var under := col.darkened(0.22)
	var p := base
	var step := length / n
	var pc := p
	var pl := p
	var pr := p
	var pn := side.cross(d).normalized()
	for i in n + 1:
		var t := float(i) / n
		var dd := d.rotated(side, -deg_to_rad(droop) * t)
		var nrm := side.cross(dd).normalized()
		var w := width * 0.5 * sin(PI * pow(t, shape))
		var l := p - side * w + nrm * (w * fold)
		var r := p + side * w + nrm * (w * fold)
		if i > 0:
			var nl0 := (pn + side * fold).normalized()
			var nl1 := (nrm + side * fold).normalized()
			var nr0 := (pn - side * fold).normalized()
			var nr1 := (nrm - side * fold).normalized()
			var c := col.lightened(0.1 * t)
			m.quad(pc, pl, l, p, nl0, nl0, nl1, nl1, c)
			m.quad(pc, pr, r, p, nr0, nr0, nr1, nr1, c)
			m.quad(pc, pl, l, p, -nl0, -nl0, -nl1, -nl1, under)
			m.quad(pc, pr, r, p, -nr0, -nr0, -nr1, -nr1, under)
		pc = p
		pl = l
		pr = r
		pn = nrm
		p += dd * step
	return pc


# ================================================================ SILO

## Punto (radio, altura) de la cúpula del silo a "deg" grados sobre el alero.
static func _silo_dome(deg: float) -> Vector2:
	return Vector2(1.4 * cos(deg_to_rad(deg)), 5.68 + 1.2 * sin(deg_to_rad(deg)))


static func silo() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var fine := MeshKit.fine()

	# Base de hormigón con anclajes.
	m.lathe(Transform3D.IDENTITY, [Vector2(1.92, 0), Vector2(1.92, 0.13), Vector2(1.86, 0.19), Vector2(1.56, 0.19), Vector2(1.56, 0.29),
		Vector2(1.51, 0.34), Vector2(0, 0.34)], CONCRETE, 40)
	for i in 12:
		var d := _dir(i * 30.0 + 15.0)
		var xf := ModelKit.wall_xf(d * 1.47 + UP * 0.34, d)
		mt.rbox(xf * MeshKit.at(Vector3(0, 0.015, 0)), Vector3(0.22, 0.03, 0.16), 0.008, BaseModels.METAL_DARK, 1)
		mt.rbox(xf * MeshKit.at(Vector3(0, 0.12, -0.03), Vector3(-20, 0, 0)), Vector3(0.03, 0.22, 0.12), 0.008, BaseModels.METAL_DARK, 1)
		if fine:
			for s in [-0.07, 0.07]:
				_bolt(mt, xf * Vector3(s, 0.03, 0.03), UP, 0.022)
		# Juntas del hormigón.
		m.rbox(ModelKit.wall_xf(_dir(i * 30.0) * 1.74 + UP * 0.19, _dir(i * 30.0)), Vector3(0.025, 0.012, 0.36), 0.004, CONCRETE.darkened(0.3), 1)

	# Cuerpo: virolas de chapa ondulada con costuras verticales alternadas.
	var courses := 7
	var y0 := 0.34
	var ch := (5.6 - y0) / courses
	for c in courses:
		var prof := []
		for j in 13:
			prof.append(Vector2(1.4 + (0.014 if j % 2 == 1 else 0.0), y0 + ch * (c + j / 12.0)))
		mt.lathe(Transform3D.IDENTITY, prof, mt.vary(BaseModels.METAL, 0.035), 48)
		for s in 10:
			var d := _dir(s * 36.0 + (18.0 if c % 2 == 0 else 0.0) + 7.0)
			var xf := ModelKit.wall_xf(d * 1.418 + UP * (y0 + ch * (c + 0.5)), d)
			mt.rbox(xf, Vector3(0.075, ch - 0.05, 0.022), 0.008, mt.vary(BaseModels.METAL.darkened(0.08), 0.02), 1)
			if fine:
				for j in 5:
					_bolt(mt, xf * Vector3(0, (j - 2) * ch * 0.2, 0.011), d, 0.016)
	for c in range(1, courses):
		var y := y0 + ch * c
		mt.ring(MeshKit.at(Vector3(0, y, 0)), 1.412, 0.02, BaseModels.METAL_DARK, 48, 6)
		if fine:
			for s in 40:
				var d := _dir(s * 9.0 + c * 4.0)
				_bolt(mt, d * 1.42 + UP * (y + 0.05), d, 0.014)

	# Zunchos oscuros.
	for y in [0.48, 2.8, 5.3]:
		mt.lathe(Transform3D.IDENTITY, [Vector2(1.425, y - 0.12), Vector2(1.47, y - 0.09), Vector2(1.47, y + 0.09), Vector2(1.425, y + 0.12)],
			BaseModels.METAL_BAND, 48)
		if fine:
			for s in 24:
				var d := _dir(s * 15.0 + 3.0)
				_bolt(mt, d * 1.47 + UP * y, d, 0.024, BaseModels.METAL_DARK)
		# Tensor del zuncho.
		var td := _dir(250.0)
		mt.rbox(ModelKit.wall_xf(td * 1.5 + UP * y, td), Vector3(0.3, 0.12, 0.07), 0.015, BaseModels.METAL_DARK, 1)
		mt.tube(td * 1.53 + UP * y - UP.cross(td) * 0.22, td * 1.53 + UP * y + UP.cross(td) * 0.22, 0.018, BOLT, 6)

	# Franjas luminosas (indicadores de nivel) con su marco.
	for a in [35.0, 145.0]:
		var d := _dir(a)
		var xf := ModelKit.wall_xf(d * 1.485 + UP * 2.6, d)
		k.luz(BaseModels.GLOW, 2.2).rbox(xf, Vector3(0.26, 3.56, 0.05), 0.01, BaseModels.GLOW, 1)
		for s in [-1.0, 1.0]:
			mt.rbox(xf * MeshKit.at(Vector3(s * 0.165, 0, 0)), Vector3(0.07, 3.74, 0.09), 0.015, BaseModels.METAL_BAND, 1)
			mt.rbox(xf * MeshKit.at(Vector3(0, s * 1.83, 0)), Vector3(0.4, 0.09, 0.09), 0.015, BaseModels.METAL_BAND, 1)
		for i in 7:
			mt.rbox(xf * MeshKit.at(Vector3(0, -1.5 + i * 0.5, 0.02)), Vector3(0.3, 0.035, 0.035), 0.008, BaseModels.METAL_BAND, 1)
			if fine:
				for s in [-0.165, 0.165]:
					_bolt(mt, xf * Vector3(s, -1.75 + i * 0.5, 0.045), d, 0.016)

	# Cúpula de gajos con nervios, alero y tapa.
	var dome := [Vector2(1.5, 5.56), Vector2(1.52, 5.62), Vector2(1.4, 5.68)]
	for i in range(1, 9):
		dome.append(_silo_dome(i * 9.75))
	var top: Vector2 = _silo_dome(78.0)
	mt.lathe(Transform3D.IDENTITY, dome, BaseModels.METAL.lightened(0.04), 48)
	for i in 16:
		var d := _dir(i * 22.5 + 11.25)
		for j in 4:
			var p0: Vector2 = _silo_dome(j * 19.5)
			var p1: Vector2 = _silo_dome((j + 1) * 19.5)
			var a := d * (p0.x + 0.012) + UP * (p0.y + 0.012)
			var b := d * (p1.x + 0.012) + UP * (p1.y + 0.012)
			_bar(mt, a, b, 0.05, 0.06, BaseModels.METAL.darkened(0.12), 0.012, 1, d + UP)
			if fine:
				_bolt(mt, a.lerp(b, 0.5) + (d + UP).normalized() * 0.03, (d + UP).normalized(), 0.014)
	mt.lathe(Transform3D.IDENTITY, [Vector2(top.x + 0.06, top.y - 0.05), Vector2(top.x + 0.06, top.y + 0.1), Vector2(top.x + 0.11, top.y + 0.1),
		Vector2(top.x + 0.11, top.y + 0.17), Vector2(top.x - 0.02, top.y + 0.25), Vector2(0.1, top.y + 0.3), Vector2(0, top.y + 0.3)], BaseModels.METAL_DARK, 24)
	mt.pipe([Vector3(-0.12, top.y + 0.28, 0), Vector3(-0.12, top.y + 0.38, 0), Vector3(0.12, top.y + 0.38, 0), Vector3(0.12, top.y + 0.28, 0)], 0.018, BOLT, 6)
	mt.rbox(MeshKit.at(Vector3(0, top.y + 0.13, -top.x - 0.1)), Vector3(0.2, 0.05, 0.1), 0.01, BOLT, 1)
	if fine:
		for i in 10:
			_bolt(mt, _dir(i * 36.0) * (top.x + 0.085) + UP * (top.y + 0.17), UP, 0.016)
	# Respiradero.
	var vd := _dir(215.0)
	var vp: Vector2 = _silo_dome(40.0)
	mt.tube(vd * vp.x + UP * (vp.y - 0.05), vd * vp.x + UP * (vp.y + 0.3), 0.09, BaseModels.METAL_DARK, 12, 0.01)
	mt.lathe(MeshKit.at(vd * vp.x + UP * (vp.y + 0.28)), [Vector2(0.17, 0), Vector2(0.15, 0.05), Vector2(0, 0.12)], BaseModels.METAL_BAND, 12)

	# Pasarela de coronación con barandilla (abierta frente a la escalera).
	var deck_y := 6.74
	m.lathe(Transform3D.IDENTITY, [Vector2(0.62, deck_y - 0.05), Vector2(1.22, deck_y - 0.05), Vector2(1.24, deck_y - 0.03), Vector2(1.24, deck_y + 0.01),
		Vector2(1.22, deck_y + 0.03), Vector2(0.62, deck_y + 0.03), Vector2(0.62, deck_y - 0.05)], BaseModels.METAL_BAND.lightened(0.08), 36)
	for i in 18:
		var d := _dir(i * 20.0)
		mt.rbox(ModelKit.wall_xf(d * 0.93 + UP * (deck_y + 0.032), d), Vector3(0.02, 0.012, 0.56), 0.004, BaseModels.METAL_DARK, 1)
	mt.ring(MeshKit.at(Vector3(0, deck_y + 0.035, 0)), 0.93, 0.012, BaseModels.METAL_DARK, 36, 4)
	for i in 10:
		var a := 126.0 + i * 32.0
		var d := _dir(a)
		mt.tube(d * 1.19 + UP * deck_y, d * 1.19 + UP * (deck_y + 0.86), 0.022, BaseModels.METAL_DARK, 8)
		mt.ball(d * 1.19 + UP * (deck_y + 0.86), 0.032, BaseModels.METAL_DARK, 8)
		# Cartela a la cúpula.
		var rp: Vector2 = _silo_dome(33.0)
		mt.tube(d * 1.15 + UP * (deck_y - 0.04), d * rp.x + UP * rp.y, 0.018, BaseModels.METAL_DARK, 6)
	var rail_n: int = MeshKit.pick(10, 16, 24)
	for h in [0.3, 0.58, 0.86]:
		mt.pipe(_arc(Vector3(0, deck_y + h, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), 1.19, 126.0, 414.0, rail_n), 0.018 if h < 0.8 else 0.026,
			BaseModels.METAL_DARK if h < 0.8 else BaseModels.PAINT, 6)
	m.rbox(MeshKit.at(Vector3(0, deck_y - 0.01, 1.4)), Vector3(0.62, 0.07, 0.5), 0.012, BaseModels.METAL_BAND.lightened(0.08), 1)

	# Escalera con aros de seguridad.
	var lz := 1.66
	for s in [-1.0, 1.0]:
		mt.pipe([Vector3(s * 0.23, 0.34, lz), Vector3(s * 0.23, deck_y + 0.9, lz), Vector3(s * 0.23, deck_y + 0.9, lz - 0.3), Vector3(s * 0.23, deck_y, lz - 0.3)],
			0.028, BaseModels.PAINT.darkened(0.05), 8)
		for y in [0.9, 2.1, 3.3, 4.5, 5.45]:
			_bar(mt, Vector3(s * 0.23, y, 1.4), Vector3(s * 0.23, y, lz), 0.035, 0.035, BaseModels.METAL_DARK, 0.008, 1)
		var bp: Vector2 = _silo_dome(27.0)
		_bar(mt, Vector3(s * 0.23, bp.y, bp.x - 0.03), Vector3(s * 0.23, bp.y, lz), 0.035, 0.035, BaseModels.METAL_DARK, 0.008, 1)
	var y_r := 0.62
	while y_r < deck_y:
		mt.tube(Vector3(-0.23, y_r, lz), Vector3(0.23, y_r, lz), 0.018, BaseModels.METAL, 6)
		y_r += 0.29
	var hoop_n: int = MeshKit.pick(4, 6, 8)
	for i in 7:
		var y := 2.35 + i * 0.7
		var pts := [Vector3(-0.23, y, lz)]
		pts.append_array(_arc(Vector3(0, y, lz + 0.1), Vector3(1, 0, 0), Vector3(0, 0, 1), 0.38, 170.0, 10.0, hoop_n))
		pts.append(Vector3(0.23, y, lz))
		mt.pipe(pts, 0.016, BaseModels.METAL_DARK, 6)
	for a in [25.0, 57.0, 90.0, 123.0, 155.0]:
		var p := Vector3(cos(deg_to_rad(a)) * 0.395, 0, lz + 0.1 + sin(deg_to_rad(a)) * 0.395)
		_bar(mt, p + UP * 2.3, p + UP * 6.6, 0.035, 0.012, BaseModels.METAL_DARK, 0.004, 1, Vector3(p.x, 0, p.z - lz - 0.1))

	# Registro de inspección.
	var hd := _dir(118.0)
	var hx := ModelKit.wall_xf(hd * 1.43 + UP * 1.35, hd)
	mt.rbox(hx, Vector3(0.52, 0.72, 0.07), 0.03, BaseModels.METAL_DARK, 2)
	mt.rbox(hx * MeshKit.at(Vector3(0, 0, 0.03)), Vector3(0.42, 0.62, 0.05), 0.03, BaseModels.METAL.darkened(0.05), 2)
	mt.ring(hx * MeshKit.at(Vector3(0, 0, 0.1), Vector3(90, 0, 0)), 0.11, 0.016, BaseModels.ACCENT, 16, 6)
	mt.tube(hx * Vector3(0, 0, 0.05), hx * Vector3(0, 0, 0.11), 0.025, BOLT, 8)
	for a in [0.0, 60.0, 120.0]:
		var sp := Vector3(cos(deg_to_rad(a)), sin(deg_to_rad(a)), 0) * 0.11
		mt.tube(hx * (Vector3(0, 0, 0.1) - sp), hx * (Vector3(0, 0, 0.1) + sp), 0.009, BaseModels.ACCENT, 5)
	for s in [-0.2, 0.2]:
		mt.tube(hx * Vector3(-0.27, s - 0.06, 0.03), hx * Vector3(-0.27, s + 0.06, 0.03), 0.022, BOLT, 6)
	if fine:
		for i in 12:
			var a := TAU * i / 12.0
			_bolt(mt, hx * Vector3(cos(a) * 0.235, sin(a) * 0.335, 0.035), hd, 0.014)

	# Tubo de descarga con compuerta y volante.
	var od := _dir(0.0)
	var ox := ModelKit.wall_xf(od * 1.42 + UP * 1.0, od)
	mt.rbox(ox * MeshKit.at(Vector3(0, 0, 0.08)), Vector3(0.5, 0.5, 0.2), 0.03, BaseModels.METAL_DARK, 2)
	mt.rbox(ox * MeshKit.at(Vector3(0, 0.33, 0.1)), Vector3(0.4, 0.2, 0.04), 0.01, BaseModels.METAL, 1)
	mt.tube(ox * Vector3(0, 0.4, 0.1), ox * Vector3(0, 0.62, 0.1), 0.016, BOLT, 6)
	mt.ring(ox * MeshKit.at(Vector3(0, 0.62, 0.1)), 0.1, 0.014, BaseModels.ACCENT, 14, 6)
	for a in [0.0, 90.0]:
		mt.tube(ox * (Vector3(0, 0.62, 0.1) - _dir(a) * 0.1), ox * (Vector3(0, 0.62, 0.1) + _dir(a) * 0.1), 0.008, BaseModels.ACCENT, 5)
	var c0: Vector3 = ox * Vector3(0, -0.02, 0.12)
	var c1: Vector3 = ox * Vector3(0, -0.5, 0.78)
	mt.tube(c0, c1, 0.17, BaseModels.METAL, 16, 0.01)
	for t in [0.22, 0.6, 0.97]:
		mt.ring(MeshKit.along(c0, c1) * MeshKit.at(Vector3(0, c0.distance_to(c1) * t, 0)), 0.175, 0.022, BaseModels.METAL_DARK, 16, 6)
	mt.tube(c1 - (c1 - c0).normalized() * 0.02, c1 + (c1 - c0).normalized() * 0.004, 0.14, Color(0.08, 0.08, 0.09), 14)
	m.rbox(MeshKit.at(Vector3(2.25, 0.05, 0)), Vector3(0.7, 0.1, 0.9), 0.02, CONCRETE.darkened(0.06), 1)

	# Tubo de carga: soplante en el suelo y subida hasta la cúpula.
	var fp: Vector2 = _silo_dome(36.0)
	var fpts := [Vector3(-2.05, 0.75, 0.0), Vector3(-1.72, 0.75, 0.0), Vector3(-1.72, 6.05, 0.0), Vector3(-fp.x + 0.05, fp.y - 0.02, 0.0)]
	mt.pipe(fpts, 0.11, BaseModels.METAL.darkened(0.04), 14)
	for y in [1.4, 2.8, 4.2, 5.45]:
		mt.ring(MeshKit.at(Vector3(-1.72, y, 0)), 0.115, 0.022, BaseModels.METAL_DARK, 14, 6)
		_bar(mt, Vector3(-1.4, y, 0), Vector3(-1.62, y, 0), 0.05, 0.12, BaseModels.METAL_DARK, 0.01, 1)
	mt.ring(MeshKit.along(fpts[2], fpts[3]) * MeshKit.at(Vector3(0, (fpts[2] as Vector3).distance_to(fpts[3]) - 0.06, 0)), 0.12, 0.03, BaseModels.METAL_DARK, 14, 6)
	m.rbox(MeshKit.at(Vector3(-2.2, 0.06, 0)), Vector3(1.0, 0.12, 0.9), 0.02, CONCRETE.darkened(0.06), 1)
	mt.rbox(MeshKit.at(Vector3(-2.25, 0.5, 0)), Vector3(0.6, 0.76, 0.6), 0.05, BaseModels.ACCENT, 2)
	mt.rbox(MeshKit.at(Vector3(-2.25, 0.5, 0.31)), Vector3(0.42, 0.5, 0.03), 0.01, BaseModels.METAL_BAND, 1)
	for i in 5:
		mt.rbox(MeshKit.at(Vector3(-2.25, 0.32 + i * 0.09, 0.33), Vector3(-30, 0, 0)), Vector3(0.36, 0.05, 0.015), 0.004, BaseModels.METAL_DARK, 1)
	mt.lathe(MeshKit.at(Vector3(-2.3, 0.88, 0)), [Vector2(0.12, 0), Vector2(0.14, 0.1), Vector2(0.34, 0.36), Vector2(0.34, 0.4), Vector2(0.31, 0.4), Vector2(0.11, 0.12), Vector2(0, 0.12)],
		BaseModels.METAL, 16)
	k.luz(BaseModels.GLOW, 2.2).rbox(MeshKit.at(Vector3(-2.25, 0.78, 0.31)), Vector3(0.1, 0.05, 0.02), 0.005, BaseModels.GLOW, 1)
	return k.build("Silo")


# ================================================================ MOLINO

## Punto de la pata (sx, sz = ±1) de la torre del molino a la altura "y".
static func _wm_leg(sx: float, sz: float, y: float) -> Vector3:
	var s := 0.9 * (1.0 - y / 7.5 * 0.85)
	return Vector3(sx * s, y, sz * s)


static func windmill() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var fine := MeshKit.fine()
	var steel := BaseModels.METAL_DARK
	var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]

	# Zapatas de hormigón, placas de anclaje y patas.
	for c: Vector2 in corners:
		var foot := _wm_leg(c.x, c.y, 0.0)
		m.rbox(MeshKit.at(foot + Vector3(0, 0.1, 0)), Vector3(0.62, 0.2, 0.62), 0.04, m.vary(CONCRETE, 0.02), 2)
		m.rbox(MeshKit.at(foot + Vector3(0, 0.24, 0)), Vector3(0.44, 0.1, 0.44), 0.03, m.vary(CONCRETE, 0.02), 2)
		mt.rbox(MeshKit.at(foot + Vector3(0, 0.3, 0)), Vector3(0.3, 0.025, 0.3), 0.008, BaseModels.METAL_BAND, 1)
		if fine:
			for bx in [-0.11, 0.11]:
				for bz in [-0.11, 0.11]:
					_bolt(mt, foot + Vector3(bx, 0.31, bz), UP, 0.022)
		_bar(mt, _wm_leg(c.x, c.y, 0.28), _wm_leg(c.x, c.y, 7.5), 0.11, 0.11, mt.vary(steel, 0.02), 0.02, 2, Vector3(c.x, 0, c.y))

	# Celosía: travesaños, cruces de San Andrés, cartelas y pernos.
	var levels := [0.55, 1.6, 2.6, 3.45, 4.2, 4.95, 5.65, 6.3, 6.9, 7.4]
	for f in 4:
		var c0: Vector2 = corners[f]
		var c1: Vector2 = corners[(f + 1) % 4]
		var out := Vector3(c0.x + c1.x, 0.25, c0.y + c1.y).normalized()
		for li in levels.size():
			var y: float = levels[li]
			var a := _wm_leg(c0.x, c0.y, y) + out * 0.045
			var b := _wm_leg(c1.x, c1.y, y) + out * 0.045
			_bar(mt, a, b, 0.07, 0.03, mt.vary(steel, 0.03), 0.008, 1, out)
			# Cartelas en los nudos.
			var gs := clampf(a.distance_to(b) * 0.2, 0.09, 0.22)
			for e in [[a, b], [b, a]]:
				var p: Vector3 = (e[0] as Vector3).move_toward(e[1], gs * 0.45) + out * 0.012
				mt.rbox(Transform3D(Basis(((e[1] as Vector3) - (e[0] as Vector3)).normalized(), out.cross(((e[1] as Vector3) - (e[0] as Vector3)).normalized()).normalized(), out), p),
					Vector3(gs * 1.5, gs * 1.5, 0.014), 0.005, BaseModels.METAL_BAND, 1)
				if fine:
					for q in [Vector2(-0.3, 0.0), Vector2(0.35, 0.0), Vector2(-0.3, 0.45), Vector2(-0.3, -0.45)]:
						var dirx := ((e[1] as Vector3) - (e[0] as Vector3)).normalized()
						_bolt(mt, p + dirx * (q.x * gs) + out.cross(dirx).normalized() * (q.y * gs) + out * 0.008, out, 0.013 + gs * 0.03)
			if li < levels.size() - 1:
				var y2: float = levels[li + 1]
				var a2 := _wm_leg(c0.x, c0.y, y2) + out * 0.02
				var b2 := _wm_leg(c1.x, c1.y, y2) + out * 0.02
				_bar(mt, a - out * 0.025, b2, 0.045, 0.014, mt.vary(steel.lightened(0.06), 0.03), 0.004, 1, out)
				_bar(mt, b - out * 0.04, a2 - out * 0.015, 0.045, 0.014, mt.vary(steel.lightened(0.06), 0.03), 0.004, 1, out)
				if fine:
					_bolt(mt, (a + b2) * 0.5 + out * 0.0, out, 0.016)

	# Bomba de agua: varilla central, cabezal y caño.
	m.rbox(MeshKit.at(Vector3(0, 0.07, 0)), Vector3(1.15, 0.14, 1.15), 0.03, CONCRETE.darkened(0.05), 2)
	mt.tube(Vector3(0, 0.6, 0), Vector3(0, 7.5, 0), 0.022, BaseModels.METAL, 6)
	mt.lathe(MeshKit.at(Vector3(0, 0.14, 0)), [Vector2(0.2, 0), Vector2(0.2, 0.05), Vector2(0.12, 0.08), Vector2(0.12, 0.5), Vector2(0.15, 0.53), Vector2(0.15, 0.62),
		Vector2(0.06, 0.7), Vector2(0.06, 0.78), Vector2(0, 0.78)], BaseModels.ACCENT, 16)
	mt.pipe([Vector3(0, 0.6, 0), Vector3(0, 0.6, 0.42), Vector3(0, 0.42, 0.5)], 0.045, BaseModels.METAL, 10)
	mt.ring(MeshKit.at(Vector3(0, 0.6, 0.2), Vector3(90, 0, 0)), 0.05, 0.014, BOLT, 10, 5)
	if fine:
		for i in 6:
			_bolt(mt, _dir(i * 60.0) * 0.17 + UP * 0.19, UP, 0.016)

	# Plataforma de mantenimiento con barandilla y escalera.
	var py := 4.2
	var ph := 0.95
	for s in [-1.0, 1.0]:
		_bar(mt, Vector3(s * 0.5, py - 0.05, -ph), Vector3(s * 0.5, py - 0.05, ph), 0.06, 0.09, steel, 0.01, 1, UP)
		_bar(mt, Vector3(-ph, py - 0.06, s * 0.82), Vector3(ph, py - 0.06, s * 0.82), 0.05, 0.07, steel, 0.01, 1, UP)
	for i in 11:
		var z := -ph + (i + 0.5) * ph * 2.0 / 11.0
		m.rbox(MeshKit.at(Vector3(0, py + 0.02, z)), Vector3(ph * 2.0, 0.045, ph * 2.0 / 11.0 - 0.016), 0.01, m.vary(BaseModels.WOOD_LIGHT.darkened(0.1), 0.05), 1)
		if fine:
			for x in [-0.5, 0.5]:
				_bolt(m, Vector3(x, py + 0.04, z), UP, 0.012, BOLT)
	for c: Vector2 in corners:
		# Jabalcones desde las patas.
		mt.tube(_wm_leg(c.x, c.y, 3.5), Vector3(c.x * (ph - 0.06), py - 0.08, c.y * (ph - 0.06)), 0.025, steel, 8)
	var posts := [Vector2(-ph, -ph), Vector2(0, ph), Vector2(ph, -ph), Vector2(ph, 0), Vector2(ph, ph), Vector2(-ph, ph), Vector2(-ph, 0), Vector2(-0.32, -ph), Vector2(0.32, -ph)]
	for p: Vector2 in posts:
		mt.tube(Vector3(p.x, py, p.y), Vector3(p.x, py + 0.86, p.y), 0.022, steel, 8)
		mt.rbox(MeshKit.at(Vector3(p.x, py + 0.05, p.y)), Vector3(0.09, 0.02, 0.09), 0.005, BaseModels.METAL_BAND, 1)
	for h in [0.3, 0.58, 0.86]:
		mt.pipe([Vector3(0.32, py + h, -ph), Vector3(ph, py + h, -ph), Vector3(ph, py + h, ph), Vector3(-ph, py + h, ph), Vector3(-ph, py + h, -ph), Vector3(-0.32, py + h, -ph)],
			0.018 if h < 0.8 else 0.026, steel if h < 0.8 else BaseModels.PAINT, 8)
	for side in [[Vector3(0, 0, ph), Vector3(0, 0, 1), 1.9], [Vector3(ph, 0, 0), Vector3(1, 0, 0), 1.9], [Vector3(-ph, 0, 0), Vector3(-1, 0, 0), 1.9]]:
		mt.rbox(ModelKit.wall_xf((side[0] as Vector3) + UP * (py + 0.1), side[1]), Vector3(side[2], 0.11, 0.012), 0.004, BaseModels.METAL_BAND, 1)
	var la := Vector3(0, 0.0, -1.16)
	var lb := Vector3(0, py + 0.9, -1.0)
	for s in [-1.0, 1.0]:
		mt.tube(la + Vector3(s * 0.21, 0, 0), lb + Vector3(s * 0.21, 0, 0), 0.024, BaseModels.PAINT.darkened(0.05), 8)
		for t in [0.3, 0.62]:
			var lp := la.lerp(lb, t) + Vector3(s * 0.21, 0, 0)
			mt.tube(lp, _wm_leg(s * 0.3, -1.0, lp.y), 0.014, steel, 6)
	var ry := 0.3
	while ry < py + 0.05:
		var rp := la.lerp(lb, ry / lb.y)
		mt.tube(rp + Vector3(-0.21, 0, 0), rp + Vector3(0.21, 0, 0), 0.016, BaseModels.METAL, 6)
		ry += 0.3

	# Cabeza: placa, corona de giro y caja de engranajes.
	var top := Vector3(0, 7.5, 0)
	mt.rbox(MeshKit.at(top + Vector3(0, 0.02, 0)), Vector3(0.42, 0.05, 0.42), 0.012, BaseModels.METAL_BAND, 1)
	mt.lathe(MeshKit.at(top + Vector3(0, 0.045, 0)), [Vector2(0.2, 0), Vector2(0.2, 0.04), Vector2(0.15, 0.06), Vector2(0.15, 0.12), Vector2(0, 0.12)], steel, 16)
	if fine:
		for i in 8:
			_bolt(mt, top + _dir(i * 45.0) * 0.175 + UP * 0.085, UP, 0.014)
	mt.rbox(MeshKit.at(top + Vector3(0, 0.33, -0.02)), Vector3(0.36, 0.38, 0.66), 0.06, BaseModels.ACCENT, 3)
	mt.rbox(MeshKit.at(top + Vector3(0, 0.53, -0.02)), Vector3(0.24, 0.03, 0.4), 0.01, BaseModels.METAL_BAND, 1)
	for s in [-1.0, 1.0]:
		mt.rbox(MeshKit.at(top + Vector3(s * 0.18, 0.33, -0.02)), Vector3(0.02, 0.24, 0.42), 0.008, BaseModels.ACCENT.darkened(0.2), 1)
		if fine:
			for q in [Vector2(-0.1, -0.18), Vector2(0.1, -0.18), Vector2(-0.1, 0.18), Vector2(0.1, 0.18)]:
				_bolt(mt, top + Vector3(s * 0.19, 0.33 + q.x, -0.02 + q.y), Vector3(s, 0, 0), 0.014)
	mt.lathe(MeshKit.at(top + Vector3(0, 0.3, 0.3), Vector3(90, 0, 0)), [Vector2(0.14, 0), Vector2(0.14, 0.05), Vector2(0.08, 0.07), Vector2(0.08, 0.16)], steel, 14)

	# Veleta trasera: tirantes y pala de tablas.
	var hub := top + Vector3(0, 0.3, 0)
	mt.tube(hub + Vector3(0, 0.12, -0.3), hub + Vector3(0, 0.3, -1.68), 0.022, steel, 8)
	mt.tube(hub + Vector3(0, -0.12, -0.3), hub + Vector3(0, -0.3, -1.68), 0.022, steel, 8)
	mt.tube(hub + Vector3(0, 0, -0.3), hub + Vector3(0, 0, -0.62), 0.03, steel, 8)
	for i in 6:
		var z := -0.62 - i * 0.2
		var h := lerpf(0.42, 0.92, i / 5.0)
		var col: Color = m.vary(BaseModels.WOOD_LIGHT, 0.05)
		if i == 5:
			col = BaseModels.ACCENT
		m.rbox(MeshKit.at(hub + Vector3(0, 0, z - 0.1)), Vector3(0.035, h, 0.185), 0.01, col, 1)
	for s in [-1.0, 1.0]:
		for yy in [-0.13, 0.13]:
			_bar(mt, hub + Vector3(s * 0.024, yy, -0.6), hub + Vector3(s * 0.024, yy * 2.3, -1.8), 0.05, 0.012, BaseModels.METAL_BAND, 0.004, 1, Vector3(s, 0, 0))
			if fine:
				for i in 6:
					var t := (i + 0.5) / 6.0
					_bolt(mt, hub + Vector3(s * 0.03, lerpf(yy, yy * 2.3, t), lerpf(-0.6, -1.8, t)), Vector3(s, 0, 0), 0.013)
	var n := k.build("Molino")

	# Rotor (nodo "Aspas"): gira sobre su eje Z local.
	var rk := ModelKit.new()
	var rm: MeshKit = rk.mate
	var rt: MeshKit = rk.metal
	var zx := MeshKit.at(Vector3.ZERO, Vector3(90, 0, 0))
	rt.lathe(zx, [Vector2(0.07, -0.26), Vector2(0.16, -0.22), Vector2(0.23, -0.12), Vector2(0.25, -0.04), Vector2(0.25, 0.16), Vector2(0.21, 0.22)], steel, 24, true)
	rt.lathe(zx, [Vector2(0.21, 0.22), Vector2(0.17, 0.3), Vector2(0.1, 0.37), Vector2(0, 0.4)], BaseModels.ACCENT, 24, true)
	rt.ring(zx * MeshKit.at(Vector3(0, 0.06, 0)), 0.255, 0.02, BaseModels.METAL_BAND, 24, 6)
	for i in 6:
		var bx := MeshKit.at(Vector3.ZERO, Vector3(0, 0, i * 60.0 + 12.0))
		rt.tube(bx * Vector3(0, 0.2, 0.1), bx * Vector3(0, 2.62, 0.1), 0.032, steel, 8, 0.008)
		rt.ball(bx * Vector3(0, 2.62, 0.1), 0.04, BaseModels.ACCENT, 8)
		for j in 10:
			var r := 0.62 + j * 0.212
			var w := lerpf(0.26, 0.6, j / 9.0)
			rm.rbox(bx * MeshKit.at(Vector3(0, r, 0.1), Vector3(0, 14, 0)), Vector3(w, 0.196, 0.028), 0.008,
				rm.vary(BaseModels.WOOD_LIGHT if j < 9 else BaseModels.ACCENT, 0.05), 1)
			if fine:
				_bolt(rt, bx * (Vector3(0, r, 0.1) + Vector3(0, 0, 0.03)), Vector3(0, 0, 1), 0.014)
		for s in [-1.0, 1.0]:
			var e0 := Vector3(s * 0.125, 0.52, 0.1 - s * 0.031)
			var e1 := Vector3(s * 0.3, 2.63, 0.1 - s * 0.075)
			_bar(rt, bx * e0, bx * e1, 0.035, 0.035, BaseModels.METAL_BAND, 0.008, 1)
		# Tirante desde el morro.
		rt.tube(Vector3(0, 0, 0.34), bx * Vector3(0, 1.75, 0.13), 0.009, BaseModels.METAL, 5)
		# Radios hasta el aro interior.
		var sx := MeshKit.at(Vector3.ZERO, Vector3(0, 0, i * 60.0 + 42.0))
		rt.tube(sx * Vector3(0, 0.2, 0.0), sx * Vector3(0, 0.92, 0.0), 0.016, steel, 6)
	rt.ring(zx * MeshKit.at(Vector3(0, 0.0, 0)), 0.92, 0.022, steel, 48, 6)
	rt.ring(zx * MeshKit.at(Vector3(0, -0.01, 0)), 1.95, 0.02, steel, 64, 6)
	var rotor := rk.build("Aspas")
	rotor.position = top + Vector3(0, 0.3, 0.45)
	n.add_child(rotor)
	return n


# ================================================================ PORCHE

static func porch(width := 4.5, depth := 4.0) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var fine := MeshKit.fine()
	var wood := BaseModels.WOOD_LIGHT.darkened(0.15)
	var hw := width * 0.5
	var hd := depth * 0.5
	var slope := tan(deg_to_rad(7.0))
	var roof_y := 2.92

	# Suelo: bastidor, rodapié y tablones atornillados.
	var floor_col := BaseModels.WOOD.lightened(0.1)
	m.rbox(MeshKit.at(Vector3(0, 0.03, 0)), Vector3(width - 0.08, 0.06, depth - 0.08), 0.01, BaseModels.WOOD.darkened(0.45), 1)
	for s in [-1.0, 1.0]:
		m.rbox(MeshKit.at(Vector3(0, 0.05, s * (hd - 0.02))), Vector3(width, 0.1, 0.04), 0.012, m.vary(floor_col.darkened(0.2), 0.03), 1)
		m.rbox(MeshKit.at(Vector3(s * (hw - 0.02), 0.05, 0)), Vector3(0.04, 0.1, depth - 0.08), 0.012, m.vary(floor_col.darkened(0.2), 0.03), 1)
	var np := maxi(int(round((depth - 0.08) / 0.2)), 1)
	var pw := (depth - 0.08) / np
	for i in np:
		var z := -hd + 0.04 + (i + 0.5) * pw
		var cut := m.rand(-hw * 0.5, hw * 0.5)
		var x0 := -hw + 0.04
		var x1 := hw - 0.04
		for seg in [[x0, cut - 0.004], [cut + 0.004, x1]]:
			var sa: float = seg[0]
			var sb: float = seg[1]
			m.rbox(MeshKit.at(Vector3((sa + sb) * 0.5, 0.08 + m.rand(0.0, 0.006), z)), Vector3(sb - sa, 0.045, pw - 0.012), 0.01, m.vary(floor_col, 0.06), 1)
			if fine:
				_bolt(m, Vector3(sa + 0.07, 0.106, z), UP, 0.011, BOLT)
				_bolt(m, Vector3(sb - 0.07, 0.106, z), UP, 0.011, BOLT)

	# Postes torneados sobre zapatas.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var p := Vector3(sx * (hw - 0.2), 0, sz * (hd - 0.2))
			var yt := roof_y + slope * p.z - 0.33
			var pc: Color = m.vary(wood, 0.03)
			m.rbox(MeshKit.at(p + Vector3(0, 0.19, 0)), Vector3(0.4, 0.18, 0.4), 0.04, m.vary(CONCRETE, 0.02), 2)
			mt.rbox(MeshKit.at(p + Vector3(0, 0.33, 0)), Vector3(0.27, 0.11, 0.27), 0.015, BaseModels.METAL_BAND, 1)
			if fine:
				for a in 4:
					var d := _dir(a * 90.0)
					for t in [-0.07, 0.07]:
						_bolt(mt, p + Vector3(0, 0.33, 0) + d * 0.135 + UP.cross(d) * t, d, 0.016)
			m.rbox(MeshKit.at(p + Vector3(0, 0.65, 0)), Vector3(0.22, 0.56, 0.22), 0.025, pc, 2)
			var y0 := 0.93
			var l := yt - 0.42 - y0
			var prof := [Vector2(0.095, 0.0), Vector2(0.115, 0.02), Vector2(0.115, 0.05), Vector2(0.08, 0.07), Vector2(0.075, 0.1), Vector2(0.1, 0.13), Vector2(0.1, 0.16), Vector2(0.068, 0.19)]
			for j in range(1, 9):
				prof.append(Vector2(0.066 + 0.036 * sin(PI * pow(j / 9.0, 0.6)), 0.19 + 0.62 * j / 9.0))
			prof.append_array([Vector2(0.066, 0.81), Vector2(0.1, 0.84), Vector2(0.1, 0.87), Vector2(0.075, 0.9), Vector2(0.08, 0.93), Vector2(0.115, 0.95), Vector2(0.115, 0.98), Vector2(0.095, 1.0)])
			for j in prof.size():
				prof[j] = Vector2((prof[j] as Vector2).x, (prof[j] as Vector2).y * l)
			m.lathe(MeshKit.at(p + Vector3(0, y0, 0)), prof, pc, 24)
			m.rbox(MeshKit.at(p + Vector3(0, yt - 0.22, 0)), Vector3(0.22, 0.42, 0.22), 0.025, pc, 2)
			m.rbox(MeshKit.at(p + Vector3(0, yt - 0.025, 0)), Vector3(0.3, 0.05, 0.3), 0.015, m.vary(wood.lightened(0.08), 0.02), 1)
			# Jabalcones hacia las vigas.
			for d: Vector3 in [Vector3(-sx, 0, 0), Vector3(0, 0, -sz)]:
				var e := p + d * 0.55
				_bar(m, p + d * 0.08 + UP * (yt - 0.6), e + UP * (roof_y + slope * e.z - 0.3), 0.07, 0.07, m.vary(wood.darkened(0.08), 0.03), 0.012, 1, d.cross(UP))

	# Vigas, cabios y tablero del tejadillo.
	for s in [-1.0, 1.0]:
		var z: float = s * (hd - 0.2)
		m.rbox(MeshKit.at(Vector3(0, roof_y + slope * z - 0.24, z)), Vector3(width + 0.3, 0.18, 0.16), 0.025, m.vary(wood, 0.03), 2)
		var x: float = s * (hw - 0.2)
		_bar(m, Vector3(x, roof_y - slope * (hd + 0.15) - 0.24, -hd - 0.15), Vector3(x, roof_y + slope * (hd + 0.15) - 0.24, hd + 0.15), 0.16, 0.18, m.vary(wood, 0.03), 0.025, 2, UP)
	var nraf := maxi(int(round(width / 0.75)) / 2 * 2 + 1, 3)
	for i in nraf:
		var x := lerpf(-hw - 0.1, hw + 0.1, float(i) / (nraf - 1))
		_bar(m, Vector3(x, roof_y - slope * (hd + 0.27) - 0.1, -hd - 0.27), Vector3(x, roof_y + slope * (hd + 0.27) - 0.1, hd + 0.27), 0.07, 0.11, m.vary(wood.lightened(0.05), 0.03), 0.012, 1, UP)
	var rx := MeshKit.at(Vector3(0, roof_y, 0), Vector3(-7, 0, 0))
	var rw := width + 0.6
	var rd := depth + 0.6
	var nb := maxi(int(round(rd / 0.24)), 1)
	for i in nb:
		m.rbox(rx * MeshKit.at(Vector3(0, -0.035, -rd * 0.5 + (i + 0.5) * rd / nb)), Vector3(rw - 0.04, 0.03, rd / nb - 0.01), 0.008, m.vary(BaseModels.WOOD_LIGHT.darkened(0.05), 0.05), 1)
	# Tejas solapadas.
	var rows := maxi(int(ceil(rd / 0.36)), 1)
	var pitch := rd / rows
	var cols := maxi(int(round(rw / 0.5)), 1)
	var cw := rw / cols
	for r in rows:
		var z := -rd * 0.5 + (r + 0.5) * pitch
		var odd := r % 2 == 1
		for c in (cols + 1 if odd else cols):
			var xa := -rw * 0.5 + (c - 0.5 if odd else float(c)) * cw
			var xb := xa + cw
			xa = maxf(xa, -rw * 0.5)
			xb = minf(xb, rw * 0.5)
			var col: Color = m.vary(BaseModels.ROOF, 0.05)
			if m.rand(0, 1) < 0.07:
				col = col.lerp(Color(0.36, 0.42, 0.3), 0.5)
			m.rbox(rx * MeshKit.at(Vector3((xa + xb) * 0.5, 0.014, z), Vector3(5, 0, 0)), Vector3(xb - xa - 0.014, 0.036, pitch * 1.2 + m.rand(-0.01, 0.01)), 0.012, col, 1)
	# Tablas de alero, remate y canalón.
	for s in [-1.0, 1.0]:
		m.rbox(rx * MeshKit.at(Vector3(0, -0.04, s * (rd * 0.5 + 0.01))), Vector3(rw + 0.06, 0.15, 0.04), 0.012, m.vary(wood.lightened(0.1), 0.02), 1)
		m.rbox(rx * MeshKit.at(Vector3(s * (rw * 0.5 + 0.01), -0.04, 0)), Vector3(0.04, 0.15, rd), 0.012, m.vary(wood.lightened(0.1), 0.02), 1)
	mt.rbox(rx * MeshKit.at(Vector3(0, 0.05, rd * 0.5 - 0.06)), Vector3(rw + 0.04, 0.025, 0.2), 0.008, BaseModels.METAL_DARK, 1)
	var gz := -rd * 0.5 - 0.1
	mt.tube(rx * Vector3(-rw * 0.5 - 0.03, -0.12, gz), rx * Vector3(rw * 0.5 + 0.03, -0.12, gz), 0.07, BaseModels.METAL, 10, 0.015)
	var gx := -hw + 0.2
	var g0: Vector3 = rx * Vector3(gx, -0.14, gz)
	mt.pipe([g0, Vector3(gx, g0.y - 0.25, -hd + 0.02), Vector3(gx, 0.25, -hd + 0.02), Vector3(gx, 0.12, -hd - 0.15)], 0.04, BaseModels.METAL, 8)
	for y in [0.8, 1.7]:
		mt.ring(MeshKit.at(Vector3(gx, y, -hd + 0.02)), 0.043, 0.012, BaseModels.METAL_DARK, 8, 5)

	# Farol colgado del cabio central.
	var ly := 2.34
	mt.tube(Vector3(0, ly + 0.3, 0), Vector3(0, roof_y - 0.15, 0), 0.008, BOLT, 6)
	mt.ring(MeshKit.at(Vector3(0, ly + 0.32, 0), Vector3(90, 0, 0)), 0.025, 0.006, BOLT, 8, 4)
	mt.lathe(MeshKit.at(Vector3(0, ly + 0.2, 0)), [Vector2(0.14, -0.01), Vector2(0.15, 0.0), Vector2(0.15, 0.015), Vector2(0.06, 0.07), Vector2(0.03, 0.08), Vector2(0.025, 0.11), Vector2(0, 0.11)], BaseModels.METAL_DARK, 14)
	mt.lathe(MeshKit.at(Vector3(0, ly, 0)), [Vector2(0, -0.03), Vector2(0.05, -0.03), Vector2(0.1, 0), Vector2(0.1, 0.025), Vector2(0, 0.025)], BaseModels.METAL_DARK, 14)
	k.cristal.lathe(MeshKit.at(Vector3(0, ly + 0.025, 0)), [Vector2(0.085, 0), Vector2(0.12, 0.17)], BaseModels.GLASS, 14)
	for i in 4:
		var d := _dir(i * 90.0 + 45.0)
		mt.tube(d * 0.09 + UP * (ly + 0.02), d * 0.125 + UP * (ly + 0.2), 0.008, BaseModels.METAL_DARK, 5)
	k.luz(BaseModels.WARM, 3.0).ball(Vector3(0, ly + 0.11, 0), 0.06, BaseModels.WARM, 12)
	return k.build("Porche")


# ================================================================ VALLA

static func fence(a: Vector3, b: Vector3) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var fine := MeshKit.fine()
	var col := BaseModels.METAL.darkened(0.08)
	var count := maxi(roundi(a.distance_to(b) / 1.5), 1)
	var flat_dir := Vector3(b.x - a.x, 0, b.z - a.z)
	var dir := flat_dir.normalized() if flat_dir.length_squared() > 1e-6 else Vector3.RIGHT
	var side := dir.cross(UP)
	var basis := Basis(dir, UP, -side)
	for i in count + 1:
		var p := a.lerp(b, float(i) / count)
		var pc: Color = m.vary(col, 0.04)
		# Poste con zócalo, capitel y bola.
		m.rbox(Transform3D(basis, p + UP * 0.46), Vector3(0.16, 0.92, 0.16), 0.022, pc, 2)
		m.rbox(Transform3D(basis, p + UP * 0.05), Vector3(0.21, 0.1, 0.21), 0.025, m.vary(col.darkened(0.12), 0.03), 1)
		m.rbox(Transform3D(basis, p + UP * 0.935), Vector3(0.21, 0.04, 0.21), 0.014, m.vary(col.lightened(0.06), 0.03), 1)
		m.rbox(Transform3D(basis, p + UP * 0.975), Vector3(0.12, 0.05, 0.12), 0.014, pc, 1)
		m.ball(p + UP * 1.04, 0.062, m.vary(col.lightened(0.06), 0.03), 12)
		if fine:
			for y in [0.4, 0.8]:
				for s in [-1.0, 1.0]:
					_bolt(k.metal, p + UP * y + side * (s * 0.08), side * s, 0.016, BaseModels.METAL_DARK)
		if i == count:
			break
		var q := a.lerp(b, float(i + 1) / count)
		var rise := (q - p).normalized()
		# Travesaños.
		for y in [0.4, 0.8]:
			var sag := UP * m.rand(-0.012, 0.012)
			_bar(m, p + UP * y + rise * 0.07, q + UP * y - rise * 0.07 + sag, 0.1, 0.05, m.vary(col, 0.05), 0.014, 2, side)
		# Estacas intermedias con punta.
		for t in [0.3333, 0.6667]:
			var c := p.lerp(q, t) + side * 0.045
			var h := 0.84 + m.rand(-0.03, 0.03)
			var sc: Color = m.vary(col, 0.05)
			m.rbox(Transform3D(basis, c + UP * (0.12 + (h - 0.12) * 0.5)), Vector3(0.1, h - 0.12, 0.035), 0.01, sc, 1)
			m.rbox(Transform3D(basis * Basis.from_euler(Vector3(0, 0, PI * 0.25)), c + UP * h), Vector3(0.0707, 0.0707, 0.035), 0.008, sc, 1)
			if fine:
				for y in [0.4, 0.8]:
					_bolt(k.metal, c + UP * y + side * 0.018, side, 0.012, BaseModels.METAL_DARK)
	return k.build("Valla")


# ================================================================ CAJAS

## Caja de tablas de lado "s" apoyada en el origen de "xf".
static func _crate(k: ModelKit, xf: Transform3D, s: float, col: Color) -> void:
	var m: MeshKit = k.mate
	var fine := MeshKit.fine()
	var h := s * 0.5
	var c := xf * MeshKit.at(Vector3(0, h, 0))
	var bat := col.darkened(0.14)
	m.rbox(c, Vector3(s - 0.07, s - 0.07, s - 0.07), 0.01, col.darkened(0.6), 1)
	var faces := [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]
	var bw := s * 0.105
	for out: Vector3 in faces:
		var fx := c * ModelKit.wall_xf(out * (h - 0.025), out)
		for i in 3:
			m.rbox(fx * MeshKit.at(Vector3(0, (i - 1) * (s - 0.03) / 3.0, 0)), Vector3(s - 0.05, (s - 0.03) / 3.0 - 0.012, 0.03), 0.008, m.vary(col, 0.06), 1)
		for sg in [-1.0, 1.0]:
			m.rbox(fx * MeshKit.at(Vector3(0, sg * (h - bw * 0.5), 0.022)), Vector3(s - bw * 2.0, bw, 0.03), 0.008, m.vary(bat, 0.04), 1)
			if fine:
				for t in [-0.3, 0.0, 0.3]:
					_bolt(m, fx * Vector3(t * s, sg * (h - bw * 0.5), 0.037), c.basis * out, 0.011, BOLT)
		var dg := (s - bw * 2.0) * 0.5
		_bar(m, fx * Vector3(-dg + 0.02, -dg + 0.02, 0.02), fx * Vector3(dg - 0.02, dg - 0.02, 0.02), bw * 0.9, 0.026, m.vary(bat, 0.04), 0.008, 1, c.basis * out)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			m.rbox(c * MeshKit.at(Vector3(sx * (h - bw * 0.5 + 0.006), 0, sz * (h - bw * 0.5 + 0.006))), Vector3(bw, s, bw), 0.012, m.vary(bat, 0.04), 1)
			# Cantoneras metálicas.
			for sy in [-1.0, 1.0]:
				var cs := 0.115 * s / 0.8
				var co := h + 0.014 - cs * 0.5
				k.metal.rbox(c * MeshKit.at(Vector3(sx * co, sy * co, sz * co)), Vector3(cs, cs, cs), 0.012, BaseModels.METAL_DARK, 1)
	# Tapa.
	for i in 4:
		m.rbox(c * MeshKit.at(Vector3((i - 1.5) * (s - 0.03) / 4.0, h - 0.018, 0)), Vector3((s - 0.03) / 4.0 - 0.012, 0.03, s - 0.04), 0.008, m.vary(col, 0.06), 1)
	for sg in [-1.0, 1.0]:
		m.rbox(c * MeshKit.at(Vector3(0, h + 0.004, sg * (h - bw * 0.5 - 0.02))), Vector3(s - bw * 1.6, 0.03, bw), 0.008, m.vary(bat, 0.04), 1)
		if fine:
			for i in 4:
				_bolt(m, c * Vector3((i - 1.5) * (s - 0.03) / 4.0, h + 0.02, sg * (h - bw * 0.5 - 0.02)), UP, 0.011, BOLT)


static func crates(seed_value := 0) -> Node3D:
	var k := ModelKit.new()
	k.mate._rng.seed = seed_value + 11
	var light := BaseModels.WOOD_LIGHT.darkened(0.1)
	_crate(k, MeshKit.at(Vector3.ZERO, Vector3(0, seed_value * 17.0, 0)), 0.8, light)
	_crate(k, MeshKit.at(Vector3(0.9, 0, 0.2), Vector3(0, seed_value * 9.0, 0)), 0.7, BaseModels.WOOD.lightened(0.1))
	_crate(k, MeshKit.at(Vector3(0.3, 0.805, 0.1), Vector3(0, 25, 0)), 0.6, light)
	return k.build("Cajas")


# ================================================================ PARCELA

## Marco de madera de una parcela de 2,3 × 2,3 m; el centro (2,1 × 2,1) queda libre para la tierra.
static func plot_frame() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var fine := MeshKit.fine()
	var col := BaseModels.WOOD.darkened(0.15)
	for f in 4:
		var out := _dir(f * 90.0)
		var fx := ModelKit.wall_xf(out * 1.11, out)
		for c in 2:
			var cut := m.rand(-0.5, 0.5)
			for seg in [[-1.03, cut - 0.004], [cut + 0.004, 1.03]]:
				var sa: float = seg[0]
				var sb: float = seg[1]
				m.rbox(fx * MeshKit.at(Vector3((sa + sb) * 0.5, 0.07 + c * 0.14, m.rand(-0.006, 0.006))), Vector3(sb - sa, 0.132, 0.075), 0.014, m.vary(col, 0.06), 1)
				if fine:
					for x in [sa + 0.07, sb - 0.07]:
						_bolt(k.metal, fx * Vector3(x, 0.07 + c * 0.14, 0.04), out, 0.012)
			# Estaca que cubre la junta.
			if c == 0:
				m.rbox(fx * MeshKit.at(Vector3(cut, 0.12, 0.055)), Vector3(0.1, 0.3, 0.04), 0.012, m.vary(col.darkened(0.12), 0.04), 1)
		# Tabla de remate.
		m.rbox(fx * MeshKit.at(Vector3(0, 0.297, 0.005)), Vector3(2.06, 0.034, 0.13), 0.012, m.vary(col.lightened(0.1), 0.04), 1)
		if fine:
			for i in 5:
				_bolt(k.metal, fx * Vector3(-0.9 + i * 0.45, 0.314, 0.01), UP, 0.012)
		# Poste de esquina con remate.
		var cx := fx * MeshKit.at(Vector3(1.105, 0, -0.005))
		m.rbox(cx * MeshKit.at(Vector3(0, 0.17, 0)), Vector3(0.17, 0.36, 0.17), 0.022, m.vary(col.darkened(0.08), 0.04), 1)
		m.rbox(cx * MeshKit.at(Vector3(0, 0.365, 0)), Vector3(0.21, 0.035, 0.21), 0.012, m.vary(col.lightened(0.12), 0.04), 1)
		m.rbox(cx * MeshKit.at(Vector3(0, 0.4, 0)), Vector3(0.11, 0.04, 0.11), 0.014, m.vary(col, 0.04), 1)
		k.metal.rbox(cx * MeshKit.at(Vector3(0, 0.06, 0)), Vector3(0.185, 0.05, 0.185), 0.008, BaseModels.METAL_BAND, 1)
	return k.build("Marco")


## Montón de escombros que cubre una parcela bloqueada.
static func rubble() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var grey := Color(0.36, 0.34, 0.33)
	var big := [[-0.4, 0.3, 0.46], [0.45, -0.35, 0.42], [0.1, 0.1, 0.5], [-0.55, -0.5, 0.36], [0.6, 0.45, 0.38], [-0.05, -0.65, 0.3], [-0.7, 0.72, 0.3],
		[0.75, -0.05, 0.28], [0.1, 0.72, 0.32], [-0.78, -0.02, 0.27], [0.72, -0.75, 0.26]]
	var si := 0
	for b in big:
		var r: float = b[2]
		var sq := rng.randf_range(0.62, 0.9)
		var basis := Basis.from_euler(Vector3(rng.randf_range(-0.35, 0.35), rng.randf() * TAU, rng.randf_range(-0.35, 0.35))) * Basis.from_scale(Vector3(1.0, sq, rng.randf_range(0.8, 1.1)))
		var col := grey.lerp(BaseModels.CLIFF, 0.25) if si % 4 == 1 else (grey.darkened(0.15) if si % 3 == 0 else grey)
		var top_bonus: float = 0.25 if si == 2 else 0.0
		m.rock(Transform3D(basis, Vector3(b[0], 0.2 + r * sq * 0.45 + top_bonus, b[1])), r, 0.38, 31 + si * 7, col, 2, 0.05)
		si += 1
	for i in 26:
		var p := Vector3(rng.randf_range(-1.05, 1.05), 0.0, rng.randf_range(-1.05, 1.05))
		var r := rng.randf_range(0.06, 0.13)
		p.y = 0.27 + r * 0.3 + maxf(0.0, 0.3 - p.length() * 0.3)
		m.rock(Transform3D(Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 6.0, 0)), p), r, 0.4, 200 + i, grey.lightened(rng.randf_range(0.0, 0.2)), 1, 0.05)
	# Tablas rotas y chatarra.
	var wood := BaseModels.WOOD.darkened(0.1)
	for pl in [[Vector3(-0.2, 0.55, 0.62), Vector3(18, 35, 12), 1.3], [Vector3(0.55, 0.5, 0.05), Vector3(-24, 110, 8), 1.1], [Vector3(-0.6, 0.42, -0.25), Vector3(10, 80, -30), 0.9]]:
		var xf := MeshKit.at(pl[0], pl[1])
		var l: float = pl[2]
		m.rbox(xf, Vector3(l, 0.045, 0.17), 0.012, m.vary(wood, 0.05), 1)
		m.rbox(xf * MeshKit.at(Vector3(l * 0.5 + 0.03, 0, 0.03), Vector3(0, 28, 0)), Vector3(0.12, 0.04, 0.07), 0.008, m.vary(wood.lightened(0.15), 0.04), 1)
		if MeshKit.fine():
			for x in [-l * 0.4, l * 0.38]:
				_bolt(k.metal, xf * Vector3(x, 0.025, 0.03), xf.basis.y, 0.014)
	k.metal.pipe([Vector3(0.2, 0.3, -0.95), Vector3(0.3, 0.62, -0.5), Vector3(0.75, 0.7, -0.4), Vector3(0.95, 0.4, -0.2)], 0.04, BaseModels.METAL_DARK, 8)
	k.metal.rbox(MeshKit.at(Vector3(-0.15, 0.78, -0.2), Vector3(25, 40, -18)), Vector3(0.6, 0.02, 0.42), 0.006, BaseModels.METAL.darkened(0.3), 1)
	k.metal.rbox(MeshKit.at(Vector3(-0.42, 0.74, -0.07), Vector3(25, 40, 30)), Vector3(0.3, 0.02, 0.42), 0.006, BaseModels.METAL.darkened(0.38), 1)
	return k.build("Escombros")


# ================================================================ CAMA

## Superficie suave a partir de una rejilla de puntos; se ve desde el lado opuesto a "inside".
static func _sheet(m: MeshKit, rows: Array, inside: Vector3, colfn: Callable) -> void:
	var nr := rows.size()
	var nc: int = (rows[0] as PackedVector3Array).size()
	var nrm := []
	for i in nr:
		var r: PackedVector3Array = rows[i]
		var r0: PackedVector3Array = rows[maxi(i - 1, 0)]
		var r1: PackedVector3Array = rows[mini(i + 1, nr - 1)]
		var nn := PackedVector3Array()
		for j in nc:
			var n := (r1[j] - r0[j]).cross(r[mini(j + 1, nc - 1)] - r[maxi(j - 1, 0)]).normalized()
			if n.dot(r[j] - inside) < 0.0:
				n = -n
			nn.append(n)
		nrm.append(nn)
	for i in nr - 1:
		var a: PackedVector3Array = rows[i]
		var b: PackedVector3Array = rows[i + 1]
		var na: PackedVector3Array = nrm[i]
		var nb: PackedVector3Array = nrm[i + 1]
		for j in nc - 1:
			var c: Color = colfn.call(i, j)
			m.quad(a[j], a[j + 1], b[j + 1], b[j], na[j], na[j + 1], nb[j + 1], nb[j], c)


## Perfil de una tela que cubre un colchón: "s" es la distancia sobre la tela desde el centro.
static func _drape(s: float, top: float, half: float, rc: float) -> Vector2:
	var a := absf(s)
	var sg := signf(s)
	if a <= half:
		return Vector2(s, top)
	var arc := rc * PI * 0.5
	if a <= half + arc:
		var t := (a - half) / rc
		return Vector2(sg * (half + rc * sin(t)), top - rc * (1.0 - cos(t)))
	return Vector2(sg * (half + rc), top - rc - (a - half - arc))


## Cama individual de 1 × 2 m; cabecero hacia -Z, colchón a 0,6 m.
static func bed() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var fine := MeshKit.fine()
	var wood := BaseModels.WOOD.lightened(0.05)
	var dark := BaseModels.WOOD.darkened(0.2)

	# Estructura: patas torneadas, largueros y somier.
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var p := Vector3(sx * 0.48, 0, sz * 0.96)
			var h: float = 1.12 if sz < 0.0 else 0.72
			m.rbox(MeshKit.at(p + Vector3(0, 0.045, 0)), Vector3(0.075, 0.09, 0.075), 0.015, dark, 1)
			m.rbox(MeshKit.at(p + Vector3(0, h * 0.5 + 0.04, 0)), Vector3(0.095, h - 0.08, 0.095), 0.018, m.vary(wood, 0.03), 2)
			m.lathe(MeshKit.at(p + Vector3(0, h, 0)), [Vector2(0.05, 0), Vector2(0.062, 0.012), Vector2(0.062, 0.03), Vector2(0.03, 0.045), Vector2(0.028, 0.06)], dark, 14)
			m.ball(p + Vector3(0, h + 0.1, 0), 0.052, m.vary(wood.lightened(0.08), 0.02), 14)
		m.rbox(MeshKit.at(Vector3(sx * 0.47, 0.31, 0)), Vector3(0.045, 0.19, 1.84), 0.012, m.vary(wood, 0.03), 2)
		if fine:
			for z in [-0.84, 0.84]:
				for y in [0.26, 0.34]:
					_bolt(k.metal, Vector3(sx * 0.49, y, z), Vector3(sx, 0, 0), 0.013)
	m.rbox(MeshKit.at(Vector3(0, 0.355, 0)), Vector3(0.93, 0.05, 1.88), 0.008, dark.darkened(0.2), 1)

	# Cabecero y piecero de tablas.
	for e in [[-0.96, 0.24, 1.0], [0.96, 0.24, 0.62]]:
		var z: float = e[0]
		var y0: float = e[1]
		var y1: float = e[2]
		for i in 5:
			var arch := 0.06 * cos((i - 2) / 2.0 * PI * 0.5) if z < 0.0 else 0.0
			m.rbox(MeshKit.at(Vector3((i - 2) * 0.173, (y0 + y1 + arch) * 0.5, z)), Vector3(0.165, y1 + arch - y0, 0.035), 0.012, m.vary(wood, 0.05), 1)
		m.rbox(MeshKit.at(Vector3(0, y0 + 0.07, z)), Vector3(0.88, 0.12, 0.06), 0.015, m.vary(dark, 0.03), 1)
		m.rbox(MeshKit.at(Vector3(0, y1 - 0.06, z)), Vector3(0.88, 0.08, 0.06), 0.015, m.vary(dark, 0.03), 1)
		if fine:
			for i in 5:
				for y in [y0 + 0.07, y1 - 0.06]:
					_bolt(k.metal, Vector3((i - 2) * 0.173, y, z + signf(z) * 0.03), Vector3(0, 0, signf(z)), 0.009, BaseModels.METAL_DARK)

	# Colchón con ribete.
	var linen := Color(0.92, 0.9, 0.84)
	m.rbox(MeshKit.at(Vector3(0, 0.475, 0)), Vector3(0.9, 0.2, 1.84), 0.06, linen, 3)
	for y in [0.42, 0.53]:
		m.rbox(MeshKit.at(Vector3(0, y, 0)), Vector3(0.906, 0.014, 1.846), 0.006, linen.darkened(0.12), 1)

	# Almohada mullida.
	var pil := []
	var pn: int = MeshKit.pick(10, 16, 24)
	for i in 12:
		var t := -1.0 + 2.0 * i / 11.0
		var f := pow(maxf(1.0 - pow(absf(t), 3.2), 0.0), 0.45)
		var pinch := 1.0 + 0.12 * pow(absf(t), 6.0)
		pil.append(_oval(Vector3(t * 0.34, 0.645 + 0.01 * (1.0 - f), -0.68), Vector3(0, 0, 1), UP, (0.05 + 0.15 * f) * pinch, 0.012 + 0.065 * f, pn, 2.5))
	m.loft(MeshKit.at(Vector3.ZERO, Vector3(0, 4, 0)), MeshKit.resample(pil, MeshKit.pick(1, 2, 3)), Color(0.97, 0.96, 0.93))

	# Manta con pliegues y embozo de sábana.
	var nu: int = MeshKit.pick(20, 36, 56)
	var nv: int = MeshKit.pick(24, 44, 72)
	var z0 := -0.4
	var z1 := 0.935
	var smax := 0.42 + 0.08 * PI * 0.5 + 0.2
	var rows := []
	for j in nv + 1:
		var tz := float(j) / nv
		var z := lerpf(z0, z1, tz)
		var row := PackedVector3Array()
		for i in nu + 1:
			var s := lerpf(-smax, smax, float(i) / nu)
			var hem := 1.0 + 0.1 * sin(z * 7.0 + signf(s) * 1.3) * clampf((absf(s) - 0.5) * 5.0, 0.0, 1.0)
			var pr := _drape(s * hem if absf(s) > 0.5 else s, 0.6, 0.42, 0.08)
			var hang := clampf((absf(s) - 0.42) * 4.0, 0.0, 1.0)
			var wr := 0.007 * sin(z * 9.0 + s * 4.0) + 0.006 * sin(z * 4.3 - s * 8.0 + 1.3) + 0.012 * hang * sin(z * 15.0 + s * 2.0)
			# Bulto suave de la sábana doblada y caída al pie.
			var fold := 0.014 * smoothstep(0.2, 0.12, tz) * (1.0 - hang)
			var foot := 0.03 * smoothstep(0.93, 1.0, tz)
			row.append(Vector3(pr.x + signf(s) * hang * (0.008 + wr), pr.y + (1.0 - hang) * wr + fold - foot, z))
		rows.append(row)
	var blanket := BaseModels.ACCENT.lerp(Color(0.75, 0.3, 0.28), 0.5)
	var stripe := BaseModels.WOOD_LIGHT.lightened(0.25)
	_sheet(m, rows, Vector3(0, 0.3, 0.2), func(j: int, _i: int) -> Color:
		var tz := float(j) / nv
		if tz < 0.15:
			return Color(0.96, 0.95, 0.91)
		if (tz > 0.62 and tz < 0.66) or (tz > 0.7 and tz < 0.78) or (tz > 0.82 and tz < 0.86):
			return stripe
		return blanket if (j / 3) % 2 == 0 else blanket.darkened(0.035))
	# Rollo del embozo.
	var roll := []
	var rn: int = MeshKit.pick(12, 24, 40)
	for i in rn + 1:
		var s := lerpf(-smax + 0.01, smax - 0.01, float(i) / rn)
		var pr := _drape(s, 0.612, 0.42, 0.08)
		var hang := clampf((absf(s) - 0.42) * 4.0, 0.0, 1.0)
		var up := Vector3(signf(s) * hang, 1.0 - hang, 0).normalized()
		roll.append(_oval(Vector3(pr.x, pr.y, z0) + up * 0.004, Vector3(0, 0, 1), up, 0.035, 0.02, 8))
	m.loft(Transform3D.IDENTITY, roll, Color(0.96, 0.95, 0.91))
	# Manta doblada a los pies.
	m.rbox(MeshKit.at(Vector3(0.02, 0.635, 0.66), Vector3(0, 3, 0)), Vector3(0.78, 0.05, 0.3), 0.024, Color(0.33, 0.47, 0.5), 3)
	m.rbox(MeshKit.at(Vector3(0.02, 0.68, 0.655), Vector3(0, 3, 0)), Vector3(0.76, 0.045, 0.28), 0.022, Color(0.36, 0.5, 0.53), 3)
	return k.build("Cama")


# ================================================================ CULTIVOS

## Fronda: raquis arqueado con pares de folíolos (ms: raquis, ml: folíolos).
static func _frond(ms: MeshKit, ml: MeshKit, base: Vector3, dir: Vector3, length: float, droop: float, pairs: int, leaf_len: float, leaf_w: float,
		spine_col: Color, leaf_col: Color, col_var := 0.0) -> void:
	var n: int = MeshKit.pick(maxi(pairs / 2, 3), maxi(pairs * 2 / 3, 3), pairs)
	var d := dir.normalized()
	var side := d.cross(UP)
	if side.length_squared() < 1e-4:
		side = Vector3.RIGHT
	side = side.normalized()
	var p := base
	var step := length / n
	for i in n:
		var t := (i + 0.5) / n
		var dd := d.rotated(side, -deg_to_rad(droop) * t)
		var q := p + dd * step
		ms.tube(p, q, lerpf(0.013, 0.004, t) * clampf(length, 0.4, 1.0), spine_col, 4)
		var ll := leaf_len * (0.2 + 0.8 * sin(PI * pow(t, 0.6)))
		var c: Color = ml.vary(leaf_col, col_var) if col_var > 0.0 else leaf_col
		var lift := side.cross(dd).normalized()
		for s: float in [-1.0, 1.0]:
			var ld: Vector3 = (side * s + dd * 0.6 + lift * 0.2).normalized()
			_leaf(ml, q, ld, ll, leaf_w, c, 25.0, 0.2, 2, 0.9)
		p = q
	_leaf(ml, p, d.rotated(side, -deg_to_rad(droop)), leaf_len * 0.5, leaf_w, leaf_col, 10.0, 0.2, 2, 0.9)


## Dirección con azimut y elevación en grados.
static func _aim(az: float, elev: float) -> Vector3:
	var e := deg_to_rad(elev)
	return _dir(az) * cos(e) + UP * sin(e)


static func _crop_pumpkin(k: ModelKit, rng: RandomNumberGenerator, col: Color) -> void:
	var m: MeshKit = k.mate
	var n: int = MeshKit.pick(20, 30, 40)
	var ns := 11
	var secs := []
	for j in ns:
		var phi := deg_to_rad(lerpf(-82.0, 82.0, float(j) / (ns - 1)))
		var rad := 0.34 * cos(phi)
		var y := 0.238 * sin(phi) - 0.02 * maxi(j - (ns - 3), 0)
		var ring := PackedVector3Array()
		for i in n:
			var a := TAU * i / n
			var r := rad * (0.89 + 0.11 * absf(cos(a * 5.0)))
			ring.append(Vector3(cos(a) * r, y, sin(a) * r))
		secs.append(ring)
	var xf := Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.12, 0.12), rng.randf() * TAU, rng.randf_range(-0.12, 0.12))), Vector3(0, 0.235, 0))
	var c2 := col.darkened(0.12)
	var c3 := col.lightened(0.08)
	m.loft(xf, secs, col, true, func(j: int, i: int) -> Color:
		var groove := absf(cos((i + 0.5) * TAU / n * 5.0)) < 0.5
		return c2 if groove else (c3 if j >= ns / 2 else col))
	# Rabillo curvado.
	var stem := []
	for j in 6:
		var t := j / 5.0
		stem.append(_oval(Vector3(0.07 * t * t, 0.19 + 0.17 * t, 0.02 * t), Vector3(1, 0, 0), Vector3(0, 0, 1), lerpf(0.06, 0.028, sqrt(t)), lerpf(0.06, 0.028, sqrt(t)), 8))
	m.loft(xf, stem, BaseModels.LEAF.darkened(0.25))
	# Hojas, guías y zarcillo.
	var a0 := rng.randf() * 360.0
	for i in 5:
		var az: float = a0 + [20.0, 200.0, 105.0, 290.0, 330.0][i]
		var big := i < 2
		var d := _dir(az)
		var base := d * (0.36 if big else 0.3) + UP * (0.1 if big else 0.06)
		m.tube(d * 0.1 + UP * 0.02, base, 0.012, BaseModels.LEAF.darkened(0.15), 5)
		_leaf(m, base, _aim(az, 28.0), 0.36 if big else 0.22, 0.36 if big else 0.22, m.vary(BaseModels.LEAF, 0.05), 65.0, 0.18, 6, 0.7)
	var td := _dir(a0 + 150.0)
	var tp := td * 0.3 + UP * 0.03
	var tside := UP.cross(td)
	var prev := td * 0.1 + UP * 0.02
	for i in 14:
		var q := tp + td * (i * 0.012) + (tside * cos(i * 0.9) + UP * (1.0 + sin(i * 0.9))) * 0.03
		m.tube(prev, q, 0.006, BaseModels.LEAF_LIGHT, 4)
		prev = q


static func _crop_bush(k: ModelKit, rng: RandomNumberGenerator, col: Color, seed_value: int) -> void:
	var m: MeshKit = k.mate
	var c := Vector3(0, 0.32, 0)
	for a in 3:
		m.tube(_dir(a * 120.0 + 20.0) * 0.05, c + _dir(a * 120.0 + 20.0) * 0.12, 0.022, BaseModels.WOOD.darkened(0.2), 5)
	m.rock(Transform3D(Basis.from_scale(Vector3(1, 0.85, 1)), c), 0.3, 0.25, seed_value, BaseModels.LEAF, 2, 0.05)
	for i in 7:
		var d := _aim(i * 60.0 + rng.randf_range(-15.0, 15.0), rng.randf_range(-10.0, 30.0)) if i < 6 else UP
		m.rock(MeshKit.at(c + d * 0.2 * Vector3(1, 0.85, 1), Vector3(rng.randf() * 90.0, rng.randf() * 90.0, 0)), rng.randf_range(0.14, 0.19), 0.3, seed_value + i * 5 + 1,
			BaseModels.LEAF.lerp(BaseModels.LEAF_LIGHT, rng.randf_range(0.1, 0.7)), 1, 0.05)
	for i in 16:
		var d := _aim(rng.randf() * 360.0, rng.randf_range(-5.0, 75.0))
		_leaf(m, c + d * 0.3 * Vector3(1, 0.85, 1), d, 0.17, 0.1, m.vary(BaseModels.LEAF_LIGHT, 0.07), 35.0, 0.25, 3, 0.8)
	var lz := k.luz(col, 0.5)
	var a0 := float(seed_value)
	for i in 7:
		var d := Vector3(cos(TAU * i / 7.0 + a0), -0.1 + (i % 3) * 0.4, sin(TAU * i / 7.0 + a0)).normalized()
		var p := c + d * 0.35 * Vector3(1, 0.85, 1)
		lz.ball(p, 0.062, col, 10)
		m.ball(p + d * 0.056, 0.013, col.darkened(0.55), 6)
		m.tube(p - d * 0.12, p - d * 0.04, 0.008, BaseModels.LEAF.darkened(0.2), 4)


static func _crop_flower(k: ModelKit, rng: RandomNumberGenerator, col: Color) -> void:
	var m: MeshKit = k.mate
	var lz := k.luz(col, 0.5)
	var stem_col := BaseModels.LEAF.darkened(0.08)
	var top := Vector3(rng.randf_range(-0.05, 0.05), 0.72, rng.randf_range(-0.05, 0.05))
	var mid := Vector3(top.x * 0.9 + 0.02, 0.38, top.z * 0.9)
	m.pipe([Vector3.ZERO, mid, top], 0.021, stem_col, 6)
	var a0 := rng.randf() * 360.0
	for i in 3:
		var p := Vector3.ZERO.lerp(mid, 0.3 + i * 0.3)
		_leaf(m, p, _aim(a0 + i * 137.0, 40.0), 0.27, 0.09, m.vary(BaseModels.LEAF, 0.05), 70.0, 0.3, 6, 0.7)
	var hb := Basis.from_euler(Vector3(rng.randf_range(-0.25, 0.25), 0, rng.randf_range(-0.25, 0.25)))
	for i in 5:
		_leaf(m, top - UP * 0.015, hb * _aim(i * 72.0 + 20.0, -5.0), 0.1, 0.055, BaseModels.LEAF, 25.0, 0.2, 2, 0.8)
	for i in 8:
		_leaf(lz, top, hb * _aim(i * 45.0, 24.0), 0.27, 0.15, col, 38.0, 0.22, 6, 1.25)
	for i in 6:
		_leaf(lz, top + UP * 0.01, hb * _aim(i * 60.0 + 30.0, 52.0), 0.18, 0.11, col, 30.0, 0.25, 5, 1.2)
	var gold := Color(1.0, 0.9, 0.5)
	var gz := k.luz(gold, 1.0)
	gz.ball(top + hb * Vector3(0, 0.03, 0), 0.065, gold, 12, Vector3(1, 0.62, 1))
	for i in 7:
		gz.ball(top + hb * (_aim(i * 51.4, 55.0) * 0.065 + Vector3(0, 0.02, 0)), 0.014, gold, 6)
	# Capullo en una ramita.
	var bd := _aim(a0 + 70.0, 55.0)
	var bp := mid + bd * 0.2
	m.tube(mid, bp, 0.012, stem_col, 5)
	lz.ball(bp + bd * 0.03, 0.042, col, 8, Vector3(0.8, 1.1, 0.8))
	for i in 3:
		_leaf(m, bp, (bd + _dir(i * 120.0) * 0.5).normalized(), 0.08, 0.045, BaseModels.LEAF, -20.0, 0.3, 2, 0.8)


static func _crop_fern(k: ModelKit, rng: RandomNumberGenerator, col: Color) -> void:
	var m: MeshKit = k.mate
	var lz := k.luz(col, 0.25)
	var spine := col.darkened(0.45)
	for i in 6:
		var az := i * 60.0 + rng.randf_range(-12.0, 12.0)
		_frond(m, lz, _dir(az) * 0.02, _aim(az, rng.randf_range(64.0, 74.0)), 0.85 * rng.randf_range(0.9, 1.05), 62.0, 8, 0.17, 0.065, spine, col)
	for i in 2:
		var az := i * 180.0 + 30.0 + rng.randf_range(-20.0, 20.0)
		_frond(m, lz, Vector3.ZERO, _aim(az, 78.0), 0.42, 55.0, 5, 0.1, 0.045, spine, col.lightened(0.15))
	# Brote enrollado.
	var prev := Vector3.ZERO
	for i in 12:
		var a := i * 0.55
		var r := 0.045 * (1.0 - i / 14.0)
		var q := Vector3(0.02 + r * sin(a) - 0.0, 0.2 + i * 0.004 + r * (1.0 - cos(a)) - 0.0, 0.03)
		if i < 3:
			q = Vector3(0.02, 0.08 * i, 0.03)
		m.tube(prev, q, 0.009, spine.lightened(0.2), 4)
		prev = q


static func _crop_cabbage(k: ModelKit, rng: RandomNumberGenerator) -> void:
	var m: MeshKit = k.mate
	var heart := BaseModels.LEAF_LIGHT.lightened(0.2)
	m.ball(Vector3(0, 0.2, 0), 0.19, heart, 14, Vector3(1, 0.92, 1))
	var a0 := rng.randf() * 360.0
	# Hojas del cogollo, medias y exteriores.
	for layer in 3:
		var count: int = [5, 6, 7][layer]
		var elev: float = [50.0, 30.0, 10.0][layer]
		var length: float = [0.3, 0.36, 0.42][layer]
		var width: float = [0.26, 0.32, 0.36][layer]
		var curl: float = [-95.0, -70.0, -28.0][layer]
		var col: Color = [BaseModels.LEAF_LIGHT.lightened(0.08), BaseModels.LEAF_LIGHT, BaseModels.LEAF][layer]
		for i in count:
			var az := a0 + layer * 31.0 + i * 360.0 / count + rng.randf_range(-8.0, 8.0)
			var base := _dir(az) * (0.03 + layer * 0.02) + UP * (0.06 - layer * 0.015)
			var d := _aim(az, elev + rng.randf_range(-5.0, 5.0))
			var lc: Color = m.vary(col, 0.05)
			_leaf(m, base, d, length, width, lc, curl, 0.35, 6, 0.95)
			# Nervio central.
			_leaf(m, base + UP * 0.004, d, length * 0.8, 0.035, lc.lightened(0.3), curl * 0.8, 0.0, 3, 0.5)


static func _crop_carrot(k: ModelKit, rng: RandomNumberGenerator, col: Color) -> void:
	var m: MeshKit = k.mate
	var prof := [Vector2(0.0, -0.07), Vector2(0.02, -0.07), Vector2(0.05, -0.01), Vector2(0.066, 0.04), Vector2(0.06, 0.05), Vector2(0.085, 0.1), Vector2(0.08, 0.11),
		Vector2(0.105, 0.17), Vector2(0.11, 0.2), Vector2(0.095, 0.225), Vector2(0.045, 0.24), Vector2(0.0, 0.235)]
	var cols := []
	for i in prof.size() - 1:
		cols.append(col.darkened(0.12) if i == 4 or i == 6 else (col.lightened(0.06) if i > 7 else col))
	m.lathe(Transform3D.IDENTITY, prof, col, 14, false, cols)
	m.lathe(MeshKit.at(Vector3(0, 0.232, 0)), [Vector2(0.04, 0), Vector2(0.03, 0.025), Vector2(0, 0.03)], BaseModels.LEAF.darkened(0.1), 8)
	var a0 := rng.randf() * 360.0
	for i in 6:
		var az := a0 + i * 60.0 + rng.randf_range(-15.0, 15.0)
		var inner := i % 2 == 1
		_frond(m, m, Vector3(0, 0.24, 0) + _dir(az) * 0.015, _aim(az, 80.0 if inner else 64.0), rng.randf_range(0.4, 0.5), 30.0 if inner else 62.0, 5, 0.12, 0.05,
			BaseModels.LEAF.darkened(0.1), BaseModels.LEAF_LIGHT if inner else BaseModels.LEAF, 0.05)


static func _crop_corn(k: ModelKit, rng: RandomNumberGenerator, tint: Color) -> void:
	var m: MeshKit = k.mate
	var has_tint := tint.a > 0.0
	var lean := Vector3(rng.randf_range(-0.04, 0.04), 0, rng.randf_range(-0.04, 0.04))
	var sx := Transform3D(Basis(Vector3.RIGHT, (UP + lean).normalized(), Vector3.BACK).orthonormalized(), Vector3.ZERO)
	m.lathe(sx, [Vector2(0.05, 0), Vector2(0.044, 0.27), Vector2(0.052, 0.28), Vector2(0.044, 0.3), Vector2(0.038, 0.55), Vector2(0.046, 0.56), Vector2(0.038, 0.58),
		Vector2(0.03, 0.82), Vector2(0.037, 0.83), Vector2(0.03, 0.85), Vector2(0.022, 1.1), Vector2(0, 1.1)], BaseModels.LEAF, 8)
	var a0 := rng.randf() * 360.0
	for i in 7:
		var az := a0 + i * 137.5
		var y := 0.14 + i * 0.135
		_leaf(m, sx * (Vector3(0, y, 0) + _dir(az) * 0.03), sx.basis * _aim(az, 58.0), lerpf(0.66, 0.48, i / 6.0), 0.11, m.vary(BaseModels.LEAF_LIGHT, 0.05), 105.0, 0.3, 8, 0.45)
	if has_tint:
		# Espiga del color del cultivo (trigo solar).
		var lz := k.luz(tint, 0.3)
		var e0: Vector3 = sx * Vector3(0, 1.02, 0)
		var eb := sx.basis
		lz.tube(e0, e0 + eb.y * 0.4, 0.014, tint, 5)
		for j in 9:
			var t := j / 8.0
			var rad := 0.02 + 0.022 * sin(PI * pow(t, 0.6))
			for q in 4:
				var d := eb * _dir(q * 90.0 + j * 45.0)
				var gp := e0 + eb.y * (0.03 + t * 0.34) + d * rad
				lz.ball(gp, 0.033 * (1.0 - 0.3 * t), tint, 6, Vector3(1, 1.25, 1))
				if j % 2 == 1:
					lz.tube(gp, gp + (eb.y * 1.4 + d * 0.5).normalized() * 0.13, 0.004, tint, 3)
	else:
		# Mazorcas con farfolla y penacho.
		for i in 2:
			var az := a0 + 60.0 + i * 170.0
			var cb: Vector3 = sx * (Vector3(0, 0.46 + i * 0.2, 0) + _dir(az) * 0.035)
			var cd: Vector3 = sx.basis * _aim(az, 62.0)
			m.lathe(MeshKit.along(cb, cb + cd), [Vector2(0.02, 0), Vector2(0.046, 0.03), Vector2(0.052, 0.09), Vector2(0.046, 0.16), Vector2(0.03, 0.21), Vector2(0, 0.235)],
				Color(0.96, 0.8, 0.25), 8, true)
			for h in 3:
				_leaf(m, cb, (cd + sx.basis * _dir(az + 90.0 + h * 120.0) * 0.32).normalized(), 0.2, 0.1, m.vary(BaseModels.LEAF_LIGHT.lightened(0.12), 0.04), -18.0, 0.5, 4, 0.6)
			for h in 4:
				m.tube(cb + cd * 0.225, cb + cd * 0.25 + _aim(az + h * 80.0, -10.0) * 0.05, 0.004, Color(0.75, 0.55, 0.3), 3)
		var tp: Vector3 = sx * Vector3(0, 1.09, 0)
		for i in 6:
			var d := sx.basis * _aim(i * 60.0 + a0, 55.0 if i > 0 else 90.0)
			m.tube(tp, tp + d * 0.2, 0.007, Color(0.86, 0.76, 0.42), 4)
			m.ball(tp + d * 0.2, 0.012, Color(0.9, 0.8, 0.45), 5)


static func _crop_flask(k: ModelKit, rng: RandomNumberGenerator, seed_value: int) -> void:
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	mt.lathe(Transform3D.IDENTITY, [Vector2(0.27, 0), Vector2(0.285, 0.02), Vector2(0.285, 0.05), Vector2(0.265, 0.06), Vector2(0.265, 0.1), Vector2(0.275, 0.11), Vector2(0.275, 0.135),
		Vector2(0.24, 0.14), Vector2(0, 0.14)], BaseModels.METAL_DARK, 18)
	if MeshKit.fine():
		for i in 6:
			_bolt(mt, _dir(i * 60.0 + 30.0) * 0.283 + UP * 0.035, _dir(i * 60.0 + 30.0), 0.014)
	var glow := k.luz(BaseModels.GLOW, 1.2)
	glow.lathe(Transform3D.IDENTITY, [Vector2(0.238, 0.14), Vector2(0.232, 0.34), Vector2(0, 0.34)], BaseModels.GLOW, 18)
	glow.rbox(ModelKit.wall_xf(Vector3(0, 0.08, 0.268), Vector3(0, 0, 1)), Vector3(0.08, 0.025, 0.012), 0.004, BaseModels.GLOW, 1)
	k.cristal.lathe(Transform3D.IDENTITY, [Vector2(0.258, 0.135), Vector2(0.25, 0.32), Vector2(0.205, 0.68), Vector2(0.15, 0.75)], BaseModels.GLASS, 18, true)
	mt.lathe(Transform3D.IDENTITY, [Vector2(0.16, 0.735), Vector2(0.165, 0.75), Vector2(0.165, 0.78), Vector2(0.12, 0.8), Vector2(0.05, 0.81), Vector2(0.05, 0.84), Vector2(0, 0.84)],
		BaseModels.METAL_DARK, 18)
	mt.pipe([Vector3(-0.27, 0.07, 0), Vector3(-0.31, 0.07, 0), Vector3(-0.31, 0.72, 0), Vector3(-0.15, 0.775, 0)], 0.014, BaseModels.METAL, 6)
	mt.ring(MeshKit.at(Vector3(0, 0.33, 0)), 0.252, 0.01, BaseModels.METAL_BAND, 18, 4)
	# Plantita dentro del líquido.
	m.tube(Vector3(0, 0.3, 0), Vector3(0.01, 0.5, 0), 0.014, BaseModels.LEAF, 5)
	m.rock(MeshKit.at(Vector3(0.01, 0.5, 0)), 0.085, 0.3, seed_value, BaseModels.LEAF_LIGHT, 1, 0.05)
	var a0 := rng.randf() * 360.0
	for i in 6:
		_leaf(m, Vector3(0.01, 0.47 + (i % 2) * 0.05, 0), _aim(a0 + i * 60.0, 35.0 + (i % 2) * 25.0), 0.15, 0.085, m.vary(BaseModels.LEAF_LIGHT, 0.06), 45.0, 0.3, 4, 0.8)
	for i in 4:
		var rp := _dir(a0 + i * 90.0) * 0.06
		m.tube(Vector3(0, 0.34, 0), rp + UP * 0.2, 0.005, Color(0.85, 0.9, 0.8), 3)


static func _crop_sprout(k: ModelKit, rng: RandomNumberGenerator) -> void:
	var m: MeshKit = k.mate
	m.rock(Transform3D(Basis.from_scale(Vector3(1, 0.4, 1)), Vector3.ZERO), 0.1, 0.3, rng.randi() % 100, BaseModels.SOIL.lightened(0.08), 1, 0.04)
	var a0 := rng.randf() * 360.0
	var top := Vector3(rng.randf_range(-0.02, 0.02), 0.16, rng.randf_range(-0.02, 0.02))
	m.pipe([Vector3.ZERO, Vector3(top.x * 1.6, 0.08, top.z * 1.6), top], 0.013, BaseModels.LEAF_LIGHT.lightened(0.15), 6)
	for i in 2:
		_leaf(m, Vector3(top.x, 0.07, top.z), _aim(a0 + i * 180.0 + 90.0, 25.0), 0.11, 0.09, m.vary(BaseModels.LEAF_LIGHT.lightened(0.1), 0.04), 30.0, 0.15, 5, 1.1)
	for i in 3:
		_leaf(m, top, _aim(a0 + i * 120.0, 62.0), 0.24, 0.1, m.vary(BaseModels.LEAF_LIGHT, 0.05), 50.0, 0.3, 8, 0.75)
	_leaf(m, top, _aim(a0 + 60.0, 82.0), 0.13, 0.05, BaseModels.LEAF_LIGHT.lightened(0.15), 15.0, 0.45, 5, 0.8)
	for i in 2:
		var sp := _dir(a0 + 40.0 + i * 150.0) * 0.12
		m.tube(sp, sp + UP * 0.06, 0.008, BaseModels.LEAF_LIGHT.lightened(0.15), 4)
		for j in 2:
			_leaf(m, sp + UP * 0.06, _aim(a0 + j * 180.0 + i * 70.0, 40.0), 0.07, 0.05, BaseModels.LEAF_LIGHT.lightened(0.08), 25.0, 0.2, 3, 1.0)


static func _crop_build(kind: String, seed_value: int, tint: Color) -> Node3D:
	var k := ModelKit.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 977 + 13
	k.mate._rng.seed = seed_value * 31 + 5
	var has_tint := tint.a > 0.0
	match kind:
		"calabaza":
			_crop_pumpkin(k, rng, tint if has_tint else Color(0.9, 0.5, 0.15))
		"arbusto":
			_crop_bush(k, rng, tint if has_tint else Color(0.5, 0.8, 1.0), seed_value)
		"flor":
			_crop_flower(k, rng, tint if has_tint else Color(0.75, 0.4, 1.0))
		"helecho":
			_crop_fern(k, rng, tint if has_tint else BaseModels.LEAF_LIGHT)
		"col":
			_crop_cabbage(k, rng)
		"zanahoria":
			_crop_carrot(k, rng, tint if has_tint else Color(0.95, 0.5, 0.12))
		"maiz":
			_crop_corn(k, rng, tint)
		"frasco":
			_crop_flask(k, rng, seed_value)
		_:
			_crop_sprout(k, rng)
	return k.build("Planta")


## Planta de cultivo. "tint" (si tiene alfa) colorea el fruto o la flor.
## Hay unas pocas variantes por tipo; las copias comparten malla.
static func crop(kind: String, seed_value := 0, tint := Color(0, 0, 0, 0)) -> Node3D:
	var variant := posmod(seed_value, 6)
	return ModelKit.cached("cultivo|%s|%d|%s" % [kind, variant, tint.to_html()], func() -> Node3D: return _crop_build(kind, variant, tint))


# ================================================================ ASPERSOR Y BANCAL

static func sprinkler() -> Node3D:
	var k := ModelKit.new()
	var mt: MeshKit = k.metal
	# Pie con trípode, tubo con racores y llave de paso.
	mt.lathe(Transform3D.IDENTITY, [Vector2(0.15, 0), Vector2(0.16, 0.015), Vector2(0.16, 0.035), Vector2(0.1, 0.05), Vector2(0.075, 0.1), Vector2(0.07, 0.12)], BaseModels.METAL_DARK, 16)
	mt.lathe(Transform3D.IDENTITY, [Vector2(0.07, 0.1), Vector2(0.06, 0.3), Vector2(0.072, 0.31), Vector2(0.072, 0.36), Vector2(0.058, 0.37), Vector2(0.05, 0.78), Vector2(0.066, 0.79),
		Vector2(0.066, 0.84), Vector2(0.05, 0.85), Vector2(0.045, 0.9)], BaseModels.METAL, 14)
	for i in 3:
		var d := _dir(i * 120.0 + 30.0)
		mt.tube(UP * 0.33 + d * 0.06, d * 0.36 + UP * 0.02, 0.018, BaseModels.METAL_DARK, 6)
		mt.rbox(ModelKit.wall_xf(d * 0.37 + UP * 0.012, d), Vector3(0.09, 0.024, 0.12), 0.008, BaseModels.METAL_BAND, 1)
		if MeshKit.fine():
			_bolt(mt, _dir(i * 120.0 + 90.0) * 0.125 + UP * 0.035, UP, 0.016)
	mt.tube(Vector3(0, 0.5, 0), Vector3(0, 0.5, 0.13), 0.022, BaseModels.METAL_DARK, 8)
	mt.rbox(MeshKit.at(Vector3(0, 0.5, 0.14), Vector3(0, 0, 25)), Vector3(0.16, 0.03, 0.025), 0.01, BaseModels.ACCENT, 2)
	# Toma de manguera.
	mt.tube(Vector3(0, 0.2, 0), Vector3(-0.14, 0.2, 0), 0.03, BaseModels.METAL_DARK, 8)
	mt.ring(MeshKit.at(Vector3(-0.13, 0.2, 0), Vector3(0, 0, 90)), 0.034, 0.012, BaseModels.PAINT, 10, 5)
	k.mate.pipe([Vector3(-0.14, 0.2, 0), Vector3(-0.26, 0.17, 0.0), Vector3(-0.36, 0.03, 0.05), Vector3(-0.6, 0.025, 0.2)], 0.024, Color(0.2, 0.36, 0.25), 8)
	# Cabezal giratorio con dos brazos y boquillas.
	mt.lathe(MeshKit.at(Vector3(0, 0.88, 0)), [Vector2(0.05, 0), Vector2(0.1, 0.03), Vector2(0.115, 0.07), Vector2(0.1, 0.12), Vector2(0.05, 0.15), Vector2(0.03, 0.19), Vector2(0, 0.19)], BaseModels.METAL_DARK, 16, true)
	mt.ring(MeshKit.at(Vector3(0, 0.95, 0)), 0.116, 0.012, BaseModels.PAINT, 16, 5)
	for s: float in [-1.0, 1.0]:
		var d := _dir(20.0) * s
		var tip := d * 0.3 + UP * (1.0 + 0.06)
		mt.tube(UP * 0.96 + d * 0.08, tip, 0.02, BaseModels.METAL, 8)
		mt.lathe(MeshKit.along(tip - (tip - UP * 0.96).normalized() * 0.01, tip + (tip - UP * 0.96).normalized()), [Vector2(0.028, 0), Vector2(0.03, 0.03), Vector2(0.014, 0.06), Vector2(0, 0.06)], BaseModels.ACCENT, 8)
	# Abanico de gotas.
	var water := Color(0.6, 0.92, 1.0)
	var wz := k.luz(water, 1.2)
	for i in 8:
		var d := _dir(i * 45.0 + 20.0)
		var reach := 0.5 + (i % 3) * 0.3
		for j in 5:
			var t := (j + 1) / 5.0
			var x := 0.2 + (reach - 0.2) * t
			var y := 0.98 + 0.45 * t * reach - 0.8 * t * t * reach
			wz.ball(d * x + UP * y + UP.cross(d) * sin(j * 2.3 + i) * 0.03, lerpf(0.022, 0.045, t), water, 8)
	return k.build("Aspersor")


static func crop_bed(kind: String, cols := 5, rows := 4, seed_value := 0, metal_frame := false) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var fine := MeshKit.fine()
	m._rng.seed = seed_value + 77
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 1
	var w := cols * 0.95 + 0.5
	var d := rows * 0.95 + 0.5
	var wood := BaseModels.WOOD.darkened(0.15)
	var sides := [[Vector3(0, 0, 1), w + 0.3, d * 0.5 + 0.09], [Vector3(0, 0, -1), w + 0.3, d * 0.5 + 0.09], [Vector3(1, 0, 0), d + 0.06, w * 0.5 + 0.09], [Vector3(-1, 0, 0), d + 0.06, w * 0.5 + 0.09]]
	for sd in sides:
		var out: Vector3 = sd[0]
		var length: float = sd[1]
		var fx := ModelKit.wall_xf(out * (sd[2] as float), out)
		var nseg := maxi(int(ceil(length / 2.0)), 1)
		if metal_frame:
			# Chapa con nervios, remaches y perfil superior.
			mt.rbox(fx * MeshKit.at(Vector3(0, 0.18, 0)), Vector3(length, 0.35, 0.1), 0.02, mt.vary(BaseModels.METAL, 0.02), 1)
			mt.rbox(fx * MeshKit.at(Vector3(0, 0.355, 0.0)), Vector3(length, 0.035, 0.16), 0.012, BaseModels.METAL_DARK, 1)
			mt.rbox(fx * MeshKit.at(Vector3(0, 0.035, 0.012)), Vector3(length, 0.07, 0.12), 0.012, BaseModels.METAL_BAND, 1)
			var nrib := maxi(int(round(length / 0.6)), 2)
			for i in nrib + 1:
				var x := lerpf(-length * 0.5 + 0.12, length * 0.5 - 0.12, float(i) / nrib)
				mt.rbox(fx * MeshKit.at(Vector3(x, 0.2, 0.055)), Vector3(0.06, 0.26, 0.025), 0.01, BaseModels.METAL.darkened(0.12), 1)
				if fine:
					for y in [0.11, 0.29]:
						_bolt(mt, fx * Vector3(x, y, 0.068), out, 0.014)
		else:
			# Dos hiladas de tablones, estacas en las juntas y tabla de remate.
			for c in 2:
				for sgi in nseg:
					var xa := -length * 0.5 + sgi * length / nseg + 0.004
					var xb := -length * 0.5 + (sgi + 1) * length / nseg - 0.004
					m.rbox(fx * MeshKit.at(Vector3((xa + xb) * 0.5, 0.09 + c * 0.172, m.rand(-0.006, 0.006))), Vector3(xb - xa, 0.165, 0.1), 0.016, m.vary(wood, 0.06), 1)
					if fine:
						for x in [xa + 0.08, xb - 0.08]:
							_bolt(mt, fx * Vector3(x, 0.09 + c * 0.172, 0.052), out, 0.013)
			for sgi in range(1, nseg):
				m.rbox(fx * MeshKit.at(Vector3(-length * 0.5 + sgi * length / nseg, 0.17, 0.07)), Vector3(0.11, 0.38, 0.045), 0.012, m.vary(wood.darkened(0.12), 0.04), 1)
			m.rbox(fx * MeshKit.at(Vector3(0, 0.365, 0.0)), Vector3(length - 0.1, 0.035, 0.16), 0.012, m.vary(wood.lightened(0.1), 0.04), 1)
	# Esquinas.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := Vector3(sx * (w * 0.5 + 0.08), 0, sz * (d * 0.5 + 0.08))
			if metal_frame:
				mt.rbox(MeshKit.at(p + UP * 0.2), Vector3(0.2, 0.4, 0.2), 0.03, BaseModels.METAL_DARK, 2)
				mt.rbox(MeshKit.at(p + UP * 0.41), Vector3(0.23, 0.03, 0.23), 0.012, BaseModels.METAL_BAND, 1)
			else:
				m.rbox(MeshKit.at(p + UP * 0.21), Vector3(0.2, 0.42, 0.2), 0.025, m.vary(wood.darkened(0.08), 0.04), 2)
				m.rbox(MeshKit.at(p + UP * 0.435), Vector3(0.24, 0.035, 0.24), 0.012, m.vary(wood.lightened(0.12), 0.04), 1)
				m.rbox(MeshKit.at(p + UP * 0.47), Vector3(0.13, 0.04, 0.13), 0.015, m.vary(wood, 0.04), 1)

	if kind == "frasco":
		# Bandeja hidropónica: rejilla, zócalos y conductos luminosos.
		mt.rbox(MeshKit.at(Vector3(0, 0.36, 0)), Vector3(w + 0.06, 0.12, d + 0.06), 0.015, BaseModels.METAL_DARK, 1)
		for c in cols:
			for r in rows:
				mt.ring(MeshKit.at(Vector3((c - (cols - 1) * 0.5) * 0.95, 0.42, (r - (rows - 1) * 0.5) * 0.95)), 0.34, 0.022, BaseModels.METAL_BAND, 20, 6)
		for r in rows + 1:
			var z := (r - rows * 0.5) * 0.95
			k.luz(BaseModels.GLOW, 1.2).rbox(MeshKit.at(Vector3(0, 0.422, z)), Vector3(w - 0.3, 0.012, 0.04), 0.004, BaseModels.GLOW, 1)
			mt.rbox(MeshKit.at(Vector3(0, 0.42, z)), Vector3(w - 0.2, 0.012, 0.1), 0.004, BaseModels.METAL_BAND, 1)
	else:
		# Tierra con caballones y terrones.
		m.rbox(MeshKit.at(Vector3(0, 0.33, 0)), Vector3(w + 0.06, 0.1, d + 0.06), 0.02, BaseModels.SOIL.darkened(0.12), 1)
		var steps := maxi(int(round(w / 0.3)), 2)
		for r in rows:
			var z := (r - (rows - 1) * 0.5) * 0.95
			var secs := []
			for sgi in steps + 1:
				var x := lerpf(-w * 0.5 + 0.02, w * 0.5 - 0.02, float(sgi) / steps)
				var hh := 0.065 + rng.randf_range(-0.012, 0.012)
				var end := 0.25 if sgi == 0 or sgi == steps else 1.0
				var ring := PackedVector3Array()
				for q in 9:
					var a := PI * q / 8.0
					ring.append(Vector3(x, 0.37 + sin(a) * hh * end, z + rng.randf_range(-0.015, 0.015) + cos(a) * 0.36))
				ring.append(Vector3(x, 0.35, z))
				secs.append(ring)
			var soil: Color = m.vary(BaseModels.SOIL, 0.02)
			m.loft(Transform3D.IDENTITY, secs, soil, true, func(_j: int, i: int) -> Color: return soil.lightened(0.07) if i >= 3 and i <= 4 else soil)
		for i in cols * rows * 2:
			var p := Vector3(rng.randf_range(-w * 0.5 + 0.1, w * 0.5 - 0.1), 0.0, rng.randf_range(-d * 0.5 + 0.1, d * 0.5 - 0.1))
			var zr := absf(fposmod(p.z - (rows - 1) * 0.5 * 0.95 + 0.475, 0.95) - 0.475)
			p.y = 0.375 + 0.06 * cos(zr / 0.36 * PI * 0.5) * (1.0 if zr < 0.36 else 0.0)
			m.rock(MeshKit.at(p, Vector3(rng.randf() * 90.0, rng.randf() * 90.0, 0)), rng.randf_range(0.025, 0.055), 0.4, i, BaseModels.SOIL.lightened(rng.randf_range(0.03, 0.16)), 0, 0.03)

	var n := k.build("Bancal")
	for c in cols:
		for r in rows:
			var plant := crop(kind, seed_value * 31 + c * 7 + r)
			plant.position = Vector3((c - (cols - 1) * 0.5) * 0.95 + rng.randf_range(-0.06, 0.06), 0.42,
				(r - (rows - 1) * 0.5) * 0.95 + rng.randf_range(-0.06, 0.06))
			plant.rotation.y = rng.randf() * TAU
			plant.scale = Vector3.ONE * rng.randf_range(0.85, 1.15)
			n.add_child(plant)
	return n


# ================================================================ VACA

## Trozo de un polígono donde "vals * sgn" es positivo (corte liso por interpolación).
static func _clip_poly(m: MeshKit, pts: Array, nrm: Array, vals: Array, sgn: float, col: Color) -> void:
	var op := []
	var on := []
	var cnt := pts.size()
	for q in cnt:
		var b := (q + 1) % cnt
		var va: float = (vals[q] as float) * sgn
		var vb: float = (vals[b] as float) * sgn
		if va > 0.0:
			op.append(pts[q])
			on.append(nrm[q])
		if (va > 0.0) != (vb > 0.0):
			var t := va / (va - vb)
			op.append((pts[q] as Vector3).lerp(pts[b], t))
			on.append((nrm[q] as Vector3).lerp(nrm[b], t).normalized())
	for q in range(1, op.size() - 1):
		m.tri(op[0], op[q], op[q + 1], on[0], on[q], on[q + 1], col)


## Piel suave de dos colores entre secciones: donde "valfn"(punto) > 0 va "col_a" y el resto "col_b";
## la frontera se recorta lisa. "forced"(centro) puede imponer un color (alfa > 0) a un tramo.
static func _skin(m: MeshKit, secs: Array, valfn: Callable, col_a: Color, col_b: Color, forced := Callable()) -> void:
	var ns := secs.size()
	var n: int = (secs[0] as PackedVector3Array).size()
	var nrm := []
	var val := []
	var centers := []
	for k in ns:
		var s: PackedVector3Array = secs[k]
		var prev: PackedVector3Array = secs[maxi(k - 1, 0)]
		var next: PackedVector3Array = secs[mini(k + 1, ns - 1)]
		var c := Vector3.ZERO
		for p in s:
			c += p
		c /= n
		centers.append(c)
		var rn := PackedVector3Array()
		var rv := PackedFloat32Array()
		for i in n:
			var nn := (s[(i + 1) % n] - s[(i - 1 + n) % n]).cross(next[i] - prev[i])
			if nn.length_squared() < 1e-12:
				nn = s[i] - c
			nn = nn.normalized()
			if nn.dot(s[i] - c) < 0.0:
				nn = -nn
			rn.append(nn)
			var v: float = valfn.call(s[i])
			rv.append(v)
		nrm.append(rn)
		val.append(rv)
	for k in ns - 1:
		var s0: PackedVector3Array = secs[k]
		var s1: PackedVector3Array = secs[k + 1]
		var n0: PackedVector3Array = nrm[k]
		var n1: PackedVector3Array = nrm[k + 1]
		var v0: PackedFloat32Array = val[k]
		var v1: PackedFloat32Array = val[k + 1]
		for i in n:
			var j := (i + 1) % n
			if forced.is_valid():
				var fc: Color = forced.call((s0[i] + s0[j] + s1[j] + s1[i]) * 0.25)
				if fc.a > 0.0:
					m.quad(s0[i], s0[j], s1[j], s1[i], n0[i], n0[j], n1[j], n1[i], fc)
					continue
			var pos := int(v0[i] > 0.0) + int(v0[j] > 0.0) + int(v1[j] > 0.0) + int(v1[i] > 0.0)
			if pos == 4 or pos == 0:
				m.quad(s0[i], s0[j], s1[j], s1[i], n0[i], n0[j], n1[j], n1[i], col_a if pos == 4 else col_b)
				continue
			var pts := [s0[i], s0[j], s1[j], s1[i]]
			var nr := [n0[i], n0[j], n1[j], n1[i]]
			var vs := [v0[i], v0[j], v1[j], v1[i]]
			_clip_poly(m, pts, nr, vs, 1.0, col_a)
			_clip_poly(m, pts, nr, vs, -1.0, col_b)
	for k in [0, ns - 1]:
		var s: PackedVector3Array = secs[k]
		var c: Vector3 = centers[k]
		var other: Vector3 = centers[1] if k == 0 else centers[ns - 2]
		var nn := (c - other).normalized()
		var cv: float = valfn.call(c)
		var cc := col_a if cv > 0.0 else col_b
		if forced.is_valid():
			var fc: Color = forced.call(c)
			if fc.a > 0.0:
				cc = fc
		for i in n:
			m.tri(c, s[i], s[(i + 1) % n], nn, nn, nn, cc)


## Piel a lo largo de una lista de [centro, rx, ry]; anillos en el plano (ax, ay). Colores como en _skin.
static func _blob(m: MeshKit, path: Array, ax: Vector3, ay: Vector3, n: int, steps: int, valfn: Callable, col_a: Color, col_b: Color, sq := 2.0, forced := Callable()) -> void:
	var secs := []
	for s in path:
		secs.append(_oval(s[0], ax, ay, s[1], s[2], n, sq))
	_skin(m, MeshKit.resample(secs, steps), valfn, col_a, col_b, forced)


static func cow(seed_value := 0) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var white := Color(0.93, 0.92, 0.88)
	var patch := Color(0.3, 0.2, 0.15) if seed_value % 2 == 0 else Color(0.15, 0.14, 0.14)
	var pink := Color(0.95, 0.7, 0.68)
	var hoof := Color(0.2, 0.17, 0.16)
	var noise := FastNoiseLite.new()
	noise.seed = seed_value * 13 + 5
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	noise.frequency = 1.25
	var spots := func(p: Vector3) -> float:
		return noise.get_noise_3d(p.x, p.y * 0.9, p.z * 0.85) - 0.08
	var all_a := func(_p: Vector3) -> float: return 1.0
	var n_body: int = MeshKit.pick(28, 56, 96)
	var st: int = MeshKit.pick(2, 4, 7)
	var x_axis := Vector3.RIGHT
	var z_axis := Vector3.BACK

	# Cuerpo y cuello: de la grupa (+Z) al pecho (-Z).
	var body := [[Vector3(0, 1.04, 0.93), 0.04, 0.05], [Vector3(0, 1.02, 0.9), 0.17, 0.2], [Vector3(0, 1.0, 0.82), 0.3, 0.33], [Vector3(0, 0.98, 0.66), 0.39, 0.4],
		[Vector3(0, 0.96, 0.4), 0.42, 0.41], [Vector3(0, 0.93, 0.1), 0.45, 0.43], [Vector3(0, 0.95, -0.2), 0.43, 0.41], [Vector3(0, 0.98, -0.48), 0.39, 0.39],
		[Vector3(0, 1.03, -0.68), 0.31, 0.33], [Vector3(0, 1.1, -0.82), 0.23, 0.26], [Vector3(0, 1.16, -0.94), 0.17, 0.2]]
	_blob(m, body, x_axis, UP, n_body, st, spots, patch, white, 2.25)

	# Cabeza: del cráneo al morro rosado, con la cara blanca.
	var head := [[Vector3(0, 1.22, -0.76), 0.07, 0.08], [Vector3(0, 1.22, -0.8), 0.17, 0.19], [Vector3(0, 1.21, -0.88), 0.235, 0.245], [Vector3(0, 1.2, -0.98), 0.245, 0.25],
		[Vector3(0, 1.165, -1.1), 0.215, 0.215], [Vector3(0, 1.11, -1.21), 0.185, 0.175], [Vector3(0, 1.075, -1.3), 0.19, 0.165], [Vector3(0, 1.06, -1.38), 0.185, 0.155],
		[Vector3(0, 1.06, -1.425), 0.14, 0.115], [Vector3(0, 1.06, -1.44), 0.06, 0.05]]
	var face := func(p: Vector3) -> float:
		var blaze := maxf(absf(p.x) - 0.075 - (p.z + 1.25) * -0.07, (1.12 - p.y) * 0.5)
		return minf(minf(noise.get_noise_3d(p.x * 1.2 + 3.0, p.y, p.z) + 0.16, (p.z + 1.19) * 2.0), blaze * 3.0)
	_blob(m, head, x_axis, UP, MeshKit.pick(20, 40, 64), st, face, patch, white, 2.3, func(c: Vector3) -> Color:
		return pink if c.z < -1.245 else Color(0, 0, 0, 0))
	# Ollares, sonrisa y ojos con brillo.
	for s: float in [-1.0, 1.0]:
		m.ball(Vector3(s * 0.068, 1.095, -1.432), 0.026, Color(0.55, 0.32, 0.34), 10, Vector3(1.0, 0.75, 0.5))
		k.metal.ball(Vector3(s * 0.168, 1.25, -1.1), 0.056, Color(0.05, 0.04, 0.05), 18)
		m.ball(Vector3(s * 0.176 + 0.016, 1.275, -1.143), 0.017, Color.WHITE, 8)
		m.ball(Vector3(s * 0.19 - 0.012, 1.235, -1.146), 0.008, Color.WHITE, 6)
	m.pipe([Vector3(-0.125, 1.005, -1.39), Vector3(-0.065, 0.972, -1.418), Vector3(0, 0.962, -1.428), Vector3(0.065, 0.972, -1.418), Vector3(0.125, 1.005, -1.39)], 0.009, Color(0.6, 0.36, 0.38), 6)

	# Orejas (por fuera del color de las manchas, rosadas por dentro) y cuernos.
	var n_small: int = MeshKit.pick(10, 16, 24)
	for s: float in [-1.0, 1.0]:
		var ear := []
		var inner := []
		var edir := Vector3(s, 0.12, 0.12).normalized()
		var eup := Vector3(-s * 0.12, 1, 0).normalized()
		for i in 7:
			var t := i / 6.0
			var w := sin(PI * pow(lerpf(0.08, 0.97, t), 0.62))
			var c := Vector3(s * 0.19, 1.37, -0.89) + edir * (0.27 * t) - UP * (0.06 * t * t)
			ear.append([c, 0.085 * w, 0.03 * w])
			inner.append([c + Vector3(0, -0.004, -0.02), 0.058 * w, 0.022 * w])
		_blob(m, ear, z_axis, eup, n_small, 3, all_a, patch, patch)
		_blob(m, inner.slice(1, 7), z_axis, eup, n_small, 3, all_a, pink, pink)
		var horn := []
		for i in 7:
			var t := i / 6.0
			var hc := Vector3(s * (0.115 + 0.1 * sin(t * 1.45)), 1.4 + 0.02 * t + 0.14 * t * t, -0.92 - 0.02 * t)
			var tang := Vector3(s * 0.145 * cos(t * 1.45), 0.02 + 0.28 * t, -0.02).normalized()
			var hr := 0.04 * (1.0 - 0.82 * t)
			horn.append(_oval(hc, z_axis, z_axis.cross(tang).normalized(), hr, hr, n_small))
		var hcol := BaseModels.WOOD_LIGHT.lightened(0.25)
		m.loft(Transform3D.IDENTITY, MeshKit.resample(horn, 2), hcol, true, func(j: int, _i: int) -> Color: return hcol.darkened(0.25) if j >= 9 else hcol)
	# Flequillo.
	for q in [[Vector3(0, 1.45, -0.93), 0.075], [Vector3(-0.05, 1.44, -0.99), 0.055], [Vector3(0.05, 1.435, -1.0), 0.055], [Vector3(0.0, 1.42, -1.04), 0.045]]:
		m.ball(q[0], q[1], patch.lightened(0.06), 10, Vector3(1.0, 0.7, 1.0))

	# Patas con rodilla, menudillo y pezuña hendida.
	var n_leg: int = MeshKit.pick(12, 20, 32)
	var leg_val := func(p: Vector3) -> float:
		return minf(noise.get_noise_3d(p.x, p.y * 0.9, p.z * 0.85) - 0.08, (p.y - 0.36) * 2.0)
	for s: float in [-1.0, 1.0]:
		for front: bool in [true, false]:
			var lx: float = s * 0.245
			var lz: float = -0.5 if front else 0.55
			var leg := []
			if front:
				leg = [[Vector3(lx, 0.9, lz), 0.115, 0.15], [Vector3(lx, 0.66, lz), 0.102, 0.125], [Vector3(lx, 0.44, lz), 0.078, 0.085], [Vector3(lx, 0.38, lz - 0.008), 0.084, 0.09],
					[Vector3(lx, 0.3, lz), 0.066, 0.07], [Vector3(lx, 0.18, lz), 0.062, 0.066], [Vector3(lx, 0.12, lz - 0.005), 0.074, 0.08], [Vector3(lx, 0.09, lz - 0.005), 0.07, 0.076]]
			else:
				leg = [[Vector3(lx, 0.94, lz - 0.03), 0.125, 0.22], [Vector3(lx, 0.7, lz - 0.01), 0.118, 0.17], [Vector3(lx, 0.5, lz + 0.05), 0.082, 0.1], [Vector3(lx, 0.42, lz + 0.075), 0.076, 0.09],
					[Vector3(lx, 0.3, lz + 0.04), 0.064, 0.07], [Vector3(lx, 0.18, lz + 0.015), 0.062, 0.066], [Vector3(lx, 0.12, lz + 0.005), 0.074, 0.08], [Vector3(lx, 0.09, lz + 0.005), 0.07, 0.076]]
			_blob(m, leg, x_axis, z_axis, n_leg, MeshKit.pick(1, 2, 3), leg_val, patch, white)
			var hz: float = lz - 0.012
			var hsec := []
			for hp in [[0.105, 0.068, 0.0], [0.1, 0.078, 0.0], [0.05, 0.09, 0.3], [0.0, 0.096, 0.34], [0.0, 0.03, 0.2]]:
				var ring := PackedVector3Array()
				for i in n_leg:
					var a := TAU * i / n_leg
					var da := wrapf(a - PI * 1.5, -PI, PI)
					var rr: float = (hp[1] as float) * (1.0 - (hp[2] as float) * exp(-da * da / 0.05))
					ring.append(Vector3(lx + cos(a) * rr, hp[0], hz + sin(a) * rr * 1.12))
				hsec.append(ring)
			m.loft(Transform3D.IDENTITY, hsec, hoof, false)

	# Ubre con pezones.
	m.ball(Vector3(0, 0.6, 0.36), 0.17, pink, 20, Vector3(1.0, 0.8, 1.15))
	for s: float in [-1.0, 1.0]:
		for tz: float in [0.29, 0.44]:
			m.lathe(MeshKit.at(Vector3(s * 0.07, 0.43, tz)), [Vector2(0.0, 0.0), Vector2(0.018, 0.004), Vector2(0.024, 0.03), Vector2(0.03, 0.08)], pink.darkened(0.12), 8, true)

	# Cola con borla.
	var tail := [[Vector3(0, 1.24, 0.84), 0.04, 0.04], [Vector3(0, 1.25, 0.93), 0.034, 0.034], [Vector3(0, 1.16, 1.0), 0.028, 0.028], [Vector3(0.01, 0.95, 1.02), 0.022, 0.022],
		[Vector3(0.03, 0.74, 0.99), 0.019, 0.019], [Vector3(0.05, 0.6, 1.0), 0.03, 0.03], [Vector3(0.055, 0.5, 1.01), 0.058, 0.058], [Vector3(0.05, 0.4, 1.0), 0.042, 0.042], [Vector3(0.045, 0.34, 0.99), 0.008, 0.008]]
	_blob(m, tail, x_axis, z_axis, n_small, 3, func(p: Vector3) -> float: return 0.64 - p.y, patch, white)

	# Collar holgado con cencerro.
	var nc := Vector3(0, 1.075, -0.765)
	var nv := Vector3(0, 0.966, 0.259)
	var loop := _oval(Vector3.ZERO, x_axis, UP, 1.0, 1.0, MeshKit.pick(16, 28, 44), 2.25)
	for i in loop.size():
		# Más estrecho y corto por abajo, donde el cuello se afina.
		var lp := loop[i]
		loop[i] = nc + x_axis * (lp.x * lerpf(0.236, 0.282, (lp.y + 1.0) * 0.5)) + nv * (lp.y * (0.314 if lp.y > 0.0 else 0.268))
	var collar := []
	for i in loop.size() + 1:
		var p := loop[i % loop.size()]
		var tang := (loop[(i + 1) % loop.size()] - loop[(i - 1 + loop.size()) % loop.size()]).normalized()
		var rad := (p - nc).normalized()
		collar.append(_oval(p, rad, tang.cross(rad).normalized(), 0.02, 0.042, 8, 3.0))
	m.loft(Transform3D.IDENTITY, collar, BaseModels.ACCENT, false)
	var bell := Vector3(0, 0.7, -0.835)
	k.metal.lathe(MeshKit.at(bell), [Vector2(0.075, -0.07), Vector2(0.08, -0.06), Vector2(0.066, 0.0), Vector2(0.05, 0.04), Vector2(0.022, 0.06), Vector2(0.018, 0.085), Vector2(0, 0.085)], BaseModels.PAINT, 16)
	k.metal.lathe(MeshKit.at(bell), [Vector2(0.0, 0.03), Vector2(0.045, 0.03), Vector2(0.066, -0.07)], BaseModels.PAINT.darkened(0.45), 16)
	k.metal.ball(bell + Vector3(0, -0.075, 0), 0.022, BaseModels.METAL_DARK, 8)
	k.metal.ring(MeshKit.at(bell + Vector3(0, 0.095, 0), Vector3(0, 0, 90)), 0.022, 0.007, BaseModels.METAL_DARK, 10, 5)
	return k.build("Vaca")
