extends RefCounted
## PRUEBA de alto detalle: granero, nave e isla rehechos con muchísimas más piezas.
## No lo usa el juego todavía; sirve para comparar con los modelos actuales.

const M := preload("res://pruebas_estilo/detalle/malla.gd")
const C := preload("res://scripts/visual/base_models.gd")
const UP := Vector3.UP


## Juego de constructores: una malla por tipo de material.
class Kit:
	var mate: M = M.new()
	var metal: M = M.new()
	var cristal: M = M.new()
	var luces := {}

	func luz(col: Color, energy := 2.0) -> M:
		var key := "%s|%.1f" % [col.to_html(), energy]
		if not luces.has(key):
			luces[key] = [M.new(), col, energy]
		return luces[key][0]

	func build(node_name: String) -> Node3D:
		var n := Node3D.new()
		n.name = node_name
		mate.commit(n, "mate")
		metal.commit(n, "metal")
		cristal.commit(n, "cristal")
		for key in luces:
			var l: Array = luces[key]
			l[0].commit(n, "luz", l[1], l[2])
		return n


## Orientación de una pieza pegada a una pared: X a lo largo, Y arriba, Z hacia fuera.
static func wall_xf(pos: Vector3, out: Vector3) -> Transform3D:
	return Transform3D(Basis(UP.cross(out), UP, out), pos)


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
static func _planks(m: M, center: Vector3, out: Vector3, length: float, y0: float, top: Callable, col: Color, pw := 0.3) -> void:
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


static func _window(k: Kit, xf: Transform3D, w: float, h: float, shutters := true) -> void:
	var trim := C.WOOD_LIGHT
	k.luz(C.WARM, 1.6).rbox(xf, Vector3(w, h, 0.04), 0.005, C.WARM, 1)
	var t := 0.11
	k.mate.rbox(xf * M.at(Vector3(0, h * 0.5 + t * 0.5, 0.03)), Vector3(w + t * 2.6, t * 1.3, 0.16), 0.025, trim)
	k.mate.rbox(xf * M.at(Vector3(0, -h * 0.5 - t * 0.5, 0.05)), Vector3(w + t * 3.4, t, 0.26), 0.025, trim)
	for s in [-1.0, 1.0]:
		k.mate.rbox(xf * M.at(Vector3(s * (w * 0.5 + t * 0.5), 0, 0.03)), Vector3(t, h, 0.14), 0.025, trim)
	# Cuarterones.
	k.mate.rbox(xf * M.at(Vector3(0, 0, 0.03)), Vector3(0.045, h, 0.05), 0.01, trim, 1)
	k.mate.rbox(xf * M.at(Vector3(0, 0, 0.03)), Vector3(w, 0.045, 0.05), 0.01, trim, 1)
	if shutters:
		for s in [-1.0, 1.0]:
			var cx: float = s * (w * 0.5 + t + w * 0.26)
			k.mate.rbox(xf * M.at(Vector3(cx, 0, 0.02)), Vector3(w * 0.5, h + 0.1, 0.05), 0.012, C.WOOD.darkened(0.25), 1)
			for i in 7:
				k.mate.rbox(xf * M.at(Vector3(cx, -h * 0.5 + 0.1 + i * (h - 0.1) / 7.0, 0.055), Vector3(-28, 0, 0)),
					Vector3(w * 0.42, 0.09, 0.025), 0.008, k.mate.vary(Color(0.36, 0.5, 0.42), 0.04), 1)


static func _barrel(k: Kit, pos: Vector3, s := 1.0) -> void:
	var prof := [Vector2(0, 0)]
	for i in 9:
		var t := i / 8.0
		prof.append(Vector2((0.36 + 0.09 * sin(t * PI)) * s, t * 1.05 * s))
	prof.append(Vector2(0.3 * s, 1.0 * s))
	prof.append(Vector2(0, 1.0 * s))
	k.mate.lathe(M.at(pos), prof, C.WOOD.lightened(0.08), 20, false)
	for y in [0.16, 0.52, 0.88]:
		k.metal.ring(M.at(pos + Vector3(0, y * s, 0)), (0.37 + 0.09 * sin(y / 1.05 * PI)) * s, 0.022 * s, C.METAL_DARK, 20, 6)


static func barn() -> Node3D:
	var k := Kit.new()
	var m: M = k.mate
	var dark := Color(0.17, 0.11, 0.08)
	m.rbox(M.at(Vector3(0, 2.0, 0)), Vector3(8.86, 4.0, 5.86), 0.02, dark, 1)
	var gable := PackedVector3Array()
	var gable2 := PackedVector3Array()
	for p: Vector2 in GABLE_PROFILE:
		gable.append(Vector3(p.x, p.y + 0.06, -3.02))
		gable2.append(Vector3(p.x, p.y + 0.06, 3.02))
	m.loft(Transform3D.IDENTITY, [gable, gable2], C.WOOD.darkened(0.12))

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
					Vector3(w - 0.03, 0.24, 0.3 + m.rand(0.0, 0.06)), 0.07, m.vary(C.ROCK, 0.07), 2)
				x += w

	# Paredes de tablones y frontones.
	var flat_top := func(_x: float) -> float: return 4.0
	var gable_top := func(x: float) -> float: return _gable(x) - 0.05
	_planks(m, Vector3(0, 0, 3.0), Vector3(0, 0, 1), 9.0, 0.5, gable_top, C.WOOD)
	_planks(m, Vector3(0, 0, -3.0), Vector3(0, 0, -1), 9.0, 0.5, gable_top, C.WOOD)
	_planks(m, Vector3(4.5, 0, 0), Vector3(1, 0, 0), 6.0, 0.5, flat_top, C.WOOD)
	_planks(m, Vector3(-4.5, 0, 0), Vector3(-1, 0, 0), 6.0, 0.5, flat_top, C.WOOD)

	# Postes de esquina, cinta a media altura y rodapié.
	var trim := C.WOOD_LIGHT
	for x in [-4.5, 4.5]:
		for z in [-3.0, 3.0]:
			m.rbox(M.at(Vector3(x, 2.25, z)), Vector3(0.34, 3.6, 0.34), 0.05, m.vary(trim, 0.03))
	for z in [-3.08, 3.08]:
		m.rbox(M.at(Vector3(0, 4.0, z)), Vector3(9.4, 0.3, 0.14), 0.04, trim)
	for x in [-4.58, 4.58]:
		m.rbox(M.at(Vector3(x, 3.85, 0)), Vector3(0.14, 0.3, 6.2), 0.04, trim)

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
				var col: Color = m.vary(C.ROOF, 0.05)
				if m.rand(0, 1) < 0.06:
					col = col.lerp(Color(0.36, 0.42, 0.3), 0.5)
				var pos := Vector3(a.x, a.y, 0) + xdir * s + ndir * 0.115 + z_axis * zz
				m.rbox(Transform3D(Basis(sx, sy, z_axis), pos), Vector3(0.4, 0.045, 0.315 + m.rand(-0.01, 0.01)), 0.014, col, 1)
		# Tablas de alero en los dos frentes.
		for z in [-3.36, 3.36]:
			m.rbox(Transform3D(Basis(xdir, ndir, z_axis), mid + Vector3(0, -0.02, z)), Vector3(length + 0.14, 0.3, 0.09), 0.025, trim)
	k.metal.tube(Vector3(0, 7.46, -3.45), Vector3(0, 7.46, 3.45), 0.13, C.METAL_DARK, 12, 0.03)
	for x in [-3.6, 3.6]:
		k.metal.tube(Vector3(x, 6.15, -3.42), Vector3(x, 6.15, 3.42), 0.06, C.METAL_DARK, 8)
	# Canalones y bajantes.
	for x in [-4.98, 4.98]:
		k.metal.tube(Vector3(x, 3.86, -3.4), Vector3(x, 3.86, 3.4), 0.09, C.METAL, 10, 0.02)
		var s := signf(x)
		k.metal.pipe([Vector3(x, 3.8, 3.2), Vector3(x - s * 0.3, 3.5, 3.2), Vector3(x - s * 0.3, 0.3, 3.2), Vector3(x - s * 0.1, 0.12, 3.35)], 0.06, C.METAL, 10)
		for y in [1.0, 2.2, 3.2]:
			k.metal.ring(M.at(Vector3(x - s * 0.3, y, 3.2)), 0.065, 0.018, C.METAL_DARK, 10, 5)

	# Portón corredero.
	var door := wall_xf(Vector3(1.6, 0, 3.12), Vector3(0, 0, 1))
	var door_col := C.WOOD.lightened(0.14)
	for i in 12:
		m.rbox(door * M.at(Vector3(-1.6 + (i + 0.5) * 3.2 / 12.0, 1.62, 0)), Vector3(3.2 / 12.0 - 0.02, 3.0, 0.07), 0.018, m.vary(door_col, 0.05), 1)
	for p in [[0.0, 3.08, 3.45, 0.24], [0.0, 0.2, 3.45, 0.24]]:
		m.rbox(door * M.at(Vector3(p[0], p[1], 0.06)), Vector3(p[2], p[3], 0.08), 0.025, trim)
	for x in [-1.6, 1.6]:
		m.rbox(door * M.at(Vector3(x, 1.62, 0.06)), Vector3(0.24, 3.1, 0.08), 0.025, trim)
	for a in [41.0, -41.0]:
		m.rbox(door * M.at(Vector3(0, 1.62, 0.07), Vector3(0, 0, a)), Vector3(4.15, 0.2, 0.07), 0.02, trim)
	k.metal.tube(Vector3(-0.6, 3.42, 3.2), Vector3(4.2, 3.42, 3.2), 0.05, C.METAL_DARK, 10, 0.01)
	for x in [0.5, 2.7]:
		k.metal.tube(Vector3(x, 3.42, 3.14), Vector3(x, 3.42, 3.26), 0.11, C.METAL_DARK, 14, 0.02)
		k.metal.rbox(M.at(Vector3(x, 3.25, 3.2)), Vector3(0.1, 0.3, 0.04), 0.01, C.METAL_DARK, 1)
	k.metal.pipe([Vector3(0.35, 1.3, 3.2), Vector3(0.35, 1.3, 3.3), Vector3(0.35, 1.9, 3.3), Vector3(0.35, 1.9, 3.2)], 0.03, C.METAL_DARK, 8)
	for y in [0.75, 2.5]:
		k.metal.rbox(M.at(Vector3(1.6, y, 3.22)), Vector3(3.0, 0.1, 0.02), 0.008, C.METAL_BAND, 1)
		for i in 9:
			k.metal.ball(Vector3(0.3 + i * 0.33, y, 3.235), 0.026, C.METAL_DARK, 6)

	# Ventanas.
	_window(k, wall_xf(Vector3(-2.9, 2.3, 3.07), Vector3(0, 0, 1)), 0.85, 1.05)
	_window(k, wall_xf(Vector3(-1.05, 2.3, 3.07), Vector3(0, 0, 1)), 0.85, 1.05)
	_window(k, wall_xf(Vector3(0, 5.35, 3.07), Vector3(0, 0, 1)), 1.0, 0.9, false)
	_window(k, wall_xf(Vector3(0, 5.35, -3.07), Vector3(0, 0, -1)), 1.0, 0.9, false)
	for z in [-1.5, 1.2]:
		_window(k, wall_xf(Vector3(-4.57, 2.3, z), Vector3(-1, 0, 0)), 0.85, 1.05)
		_window(k, wall_xf(Vector3(4.57, 2.3, z), Vector3(1, 0, 0)), 0.85, 1.05)
	# Polea y viga del altillo.
	m.rbox(M.at(Vector3(0, 6.45, 3.5)), Vector3(0.16, 0.16, 1.1), 0.03, trim)
	k.metal.tube(Vector3(0, 6.3, 3.95), Vector3(0, 5.9, 3.95), 0.015, C.METAL_DARK, 6)
	k.metal.ring(M.at(Vector3(0, 6.22, 3.95), Vector3(0, 0, 90)), 0.09, 0.03, C.METAL_DARK, 14, 6)

	# Farol sobre el portón.
	k.metal.pipe([Vector3(3.55, 3.3, 3.12), Vector3(3.55, 3.3, 3.5), Vector3(3.55, 3.12, 3.5)], 0.025, C.METAL_DARK, 8)
	k.metal.lathe(M.at(Vector3(3.55, 3.02, 3.5)), [Vector2(0.03, 0.12), Vector2(0.17, 0.0), Vector2(0.15, -0.02), Vector2(0, 0.08)], C.METAL_DARK, 12)
	k.luz(C.WARM, 3.5).ball(Vector3(3.55, 2.94, 3.5), 0.09, C.WARM, 10)

	# Paneles solares con sus células.
	var pa: Vector2 = ROOF_PROFILE[2]
	var pb: Vector2 = ROOF_PROFILE[3]
	var pdir := Vector3(pb.x - pa.x, pb.y - pa.y, 0).normalized()
	var pn := z_axis.cross(pdir)
	for i in 3:
		var pxf := Transform3D(Basis(pdir, pn, z_axis), Vector3(pa.x, pa.y, 0) + pdir * 2.0 + pn * 0.33 + z_axis * (-2.0 + i * 1.95))
		k.metal.rbox(pxf, Vector3(2.3, 0.06, 1.7), 0.02, C.METAL, 1)
		for cx in 5:
			for cz in 4:
				k.metal.rbox(pxf * M.at(Vector3(-0.9 + cx * 0.45, 0.04, -0.6 + cz * 0.4)), Vector3(0.41, 0.025, 0.36), 0.008,
					k.metal.vary(C.SOLAR, 0.025), 1)
		for cx in [-0.9, 0.9]:
			for cz in [-0.65, 0.65]:
				k.metal.tube(pxf * Vector3(cx, -0.03, cz), pxf * Vector3(cx, -0.24, cz), 0.03, C.METAL_DARK, 6)

	# Antena parabólica.
	k.metal.tube(Vector3(-2.5, 6.35, -1.5), Vector3(-2.5, 7.75, -1.5), 0.05, C.METAL_DARK, 10)
	var dish := M.at(Vector3(-2.5, 7.8, -1.5), Vector3(40, 0, 20))
	var dp := []
	for i in 9:
		var r := 0.78 * i / 8.0
		dp.append(Vector2(r, 0.36 * pow(r / 0.78, 2.0)))
	for i in 9:
		var r := 0.76 * (8 - i) / 8.0
		dp.append(Vector2(r, 0.36 * pow(r / 0.78, 2.0) + 0.025))
	k.metal.lathe(dish, dp, C.METAL, 28, true)
	k.metal.ring(dish * M.at(Vector3(0, 0.37, 0)), 0.78, 0.022, C.METAL_DARK, 28, 6)
	for a in 3:
		var ang := TAU * a / 3.0
		k.metal.tube(dish * Vector3(cos(ang) * 0.7, 0.3, sin(ang) * 0.7), dish * Vector3(0, 0.75, 0), 0.012, C.METAL_DARK, 5)
	k.metal.ball(dish * Vector3(0, 0.75, 0), 0.06, C.METAL_DARK, 8)

	# Linterna de ventilación en la cumbrera, con veleta.
	m.rbox(M.at(Vector3(0, 7.75, 1.2)), Vector3(1.0, 0.7, 1.0), 0.03, C.WOOD.lightened(0.05))
	for s in [-1.0, 1.0]:
		for i in 4:
			m.rbox(M.at(Vector3(s * 0.51, 7.55 + i * 0.14, 1.2), Vector3(0, 0, -30 * s)), Vector3(0.03, 0.12, 0.8), 0.008, C.WOOD_LIGHT, 1)
			m.rbox(M.at(Vector3(0, 7.55 + i * 0.14, 1.2 + s * 0.51), Vector3(30 * s, 0, 0)), Vector3(0.8, 0.12, 0.03), 0.008, C.WOOD_LIGHT, 1)
	m.lathe(M.at(Vector3(0, 8.1, 1.2), Vector3(0, 45, 0)), [Vector2(0.95, 0), Vector2(0, 0.7)], C.ROOF.darkened(0.1), 4)
	k.metal.tube(Vector3(0, 8.75, 1.2), Vector3(0, 9.6, 1.2), 0.02, C.METAL_DARK, 6)
	k.metal.rbox(M.at(Vector3(0, 9.4, 1.2), Vector3(0, 30, 0)), Vector3(0.9, 0.03, 0.03), 0.008, C.METAL_DARK, 1)
	k.metal.lathe(M.at(Vector3(0.39, 9.4, 0.975), Vector3(0, 30, -90)), [Vector2(0.09, 0), Vector2(0, 0.2)], C.ACCENT, 4)
	k.metal.ball(Vector3(0, 9.62, 1.2), 0.05, C.PAINT, 8)

	# Alrededores: barriles, balas de heno y escalera de mano.
	_barrel(k, Vector3(-3.6, 0, 3.75))
	_barrel(k, Vector3(-4.2, 0, 4.45), 0.85)
	for p in [[Vector3(4.0, 0.3, 3.9), 0.0], [Vector3(4.05, 0.9, 3.9), 8.0], [Vector3(2.9, 0.3, 4.3), 80.0]]:
		var hx := M.at(p[0], Vector3(0, p[1], 0))
		m.rbox(hx, Vector3(1.1, 0.58, 0.6), 0.09, m.vary(Color(0.82, 0.7, 0.36), 0.04), 3)
		for bx in [-0.3, 0.3]:
			m.rbox(hx * M.at(Vector3(bx, 0, 0)), Vector3(0.04, 0.6, 0.62), 0.015, Color(0.45, 0.33, 0.2), 1)
	var la := Vector3(5.2, 0, -1.3)
	var lb := Vector3(4.62, 3.7, -1.3)
	for dz in [-0.25, 0.25]:
		m.rbox(M.along(la + Vector3(0, 0, dz), lb + Vector3(0, 0, dz)) * M.at(Vector3(0, la.distance_to(lb) * 0.5, 0)), Vector3(0.07, la.distance_to(lb), 0.05), 0.015, trim, 1)
	for i in 10:
		var p: Vector3 = la.lerp(lb, (i + 0.7) / 11.0)
		m.tube(p + Vector3(0, 0, -0.25), p + Vector3(0, 0, 0.25), 0.022, trim, 6)
	return k.build("Granero")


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


static func ship(landed := true) -> Node3D:
	var k := Kit.new()
	var root := Node3D.new()
	root.name = "Nave"
	var hull := C.HULL
	var dark := C.METAL_DARK
	var accent := C.ACCENT
	var mt: M = k.metal
	var lift := 1.25 if landed else 0.0
	var B := M.at(Vector3(0, lift, 0))

	# Casco: piel suave con líneas de panel, franja roja y panza gris.
	var n := 44
	var secs := []
	for d in [[-4.85, 0.02, 0.015], [-4.6, 0.13, 0.09], [-3.2, 0.6, 0.4], [-1.4, 1.0, 0.64], [0.8, 1.15, 0.74], [2.6, 1.05, 0.64], [3.25, 0.74, 0.45]]:
		secs.append(_hull_ring(d[0], d[1], d[2], n))
	secs = M.resample(secs, 10)
	var hull_col := func(s: int, i: int) -> Color:
		var a := TAU * i / n
		var c := hull
		if sin(a) < -0.45:
			c = hull.darkened(0.3)
		if s >= 13 and s <= 16:
			c = accent
		if s % 10 == 0 or s % 10 == 9:
			c = c.darkened(0.22)
		if i % 11 == 0 and s > 18:
			c = c.darkened(0.16)
		return c
	mt.loft(B, secs, hull, true, hull_col)

	# Cabina de cristal oscuro con su armazón.
	var cn := 28
	var cab := []
	for d in [[-3.0, 0.03, 0.02, 0.4], [-2.6, 0.24, 0.16, 0.46], [-1.9, 0.4, 0.29, 0.55], [-0.8, 0.44, 0.33, 0.6], [0.1, 0.27, 0.2, 0.58], [0.5, 0.05, 0.04, 0.5]]:
		cab.append(_hull_ring(d[0], d[1], d[2], cn, d[3]))
	cab = M.resample(cab, 6)
	mt.loft(B, cab, Color(0.07, 0.14, 0.24))
	for s in [6, 12, 18, 24]:
		var ring: PackedVector3Array = cab[s]
		for i in cn / 2:
			mt.tube(B * (ring[i] * Vector3(1.02, 1.0, 1) + Vector3(0, 0.012, 0)), B * (ring[i + 1] * Vector3(1.02, 1.0, 1) + Vector3(0, 0.012, 0)), 0.022, hull, 6)
	for s in range(3, cab.size() - 4):
		var r0: PackedVector3Array = cab[s]
		var r1: PackedVector3Array = cab[s + 1]
		mt.tube(B * (r0[cn / 4] + Vector3(0, 0.012, 0)), B * (r1[cn / 4] + Vector3(0, 0.012, 0)), 0.022, hull, 6)

	for side in [-1.0, 1.0]:
		# Ala con perfil, punta roja, borde de ataque oscuro y línea de alerón.
		var wn := 24
		var wsec := []
		for d in [[0.85, -0.6, 2.7, 0.17, -0.1], [2.7, 0.9, 2.9, 0.11, -0.25], [4.4, 1.9, 3.0, 0.055, -0.36], [4.62, 2.2, 3.0, 0.02, -0.375]]:
			wsec.append(_airfoil(wn, d[3], Vector3(d[0] * side, d[4], d[1]), Vector3(0, 0, 1), UP, d[2] - d[1]))
		wsec = M.resample(wsec, 8)
		var wing_col := func(s: int, i: int) -> Color:
			var c := accent if s >= 15 else hull
			if i == 0 or i == wn - 1 or i == 1 or i == wn - 2:
				c = dark
			if i == 9 or i == 14:
				c = c.darkened(0.3)
			if s % 4 == 0 and s < 15:
				c = c.darkened(0.12)
			return c
		mt.loft(B, wsec, hull, true, wing_col)
		# Carenados de los actuadores y góndola de punta de ala con luz de posición.
		for wx in [1.6, 2.9]:
			var wy := lerpf(-0.1, -0.36, (wx - 0.85) / 3.55) - 0.1
			mt.ball(B * Vector3(wx * side, wy, 2.3), 0.09, dark, 10, Vector3(1, 0.8, 5.0))
		mt.tube(B * Vector3(4.6 * side, -0.37, 1.7), B * Vector3(4.6 * side, -0.37, 3.15), 0.07, hull, 12, 0.03)
		mt.ball(B * Vector3(4.6 * side, -0.37, 1.7), 0.07, dark, 10, Vector3(1, 1, 2.2))
		var nav := Color(1.0, 0.15, 0.12) if side < 0.0 else Color(0.2, 1.0, 0.35)
		k.luz(nav, 3.0).ball(B * Vector3(4.6 * side, -0.37, 1.62), 0.045, nav, 8)
		# Depósito bajo el ala.
		mt.ball(B * Vector3(2.9 * side, -0.62, 1.9), 0.2, hull.darkened(0.08), 16, Vector3(1, 1, 4.6))
		mt.rbox(B * M.at(Vector3(2.9 * side, -0.42, 1.9)), Vector3(0.08, 0.22, 0.7), 0.02, dark, 1)

		# Motor: góndola de torno con labio, anillos, álabes y tobera de pétalos.
		var mx: float = 1.45 * side
		var E: Transform3D = B * M.along(Vector3(mx, -0.05, 0.2), Vector3(mx, -0.05, 3.9))
		var prof := [Vector2(0.4, 0.4), Vector2(0.43, 0.08), Vector2(0.47, 0.0), Vector2(0.55, 0.03), Vector2(0.62, 0.16), Vector2(0.655, 0.5),
			Vector2(0.65, 1.3), Vector2(0.66, 1.34), Vector2(0.66, 1.46), Vector2(0.65, 1.5), Vector2(0.62, 2.5), Vector2(0.56, 3.1),
			Vector2(0.58, 3.14), Vector2(0.58, 3.3), Vector2(0.54, 3.34), Vector2(0.44, 3.62), Vector2(0.4, 3.62), Vector2(0.37, 3.0)]
		var pc := [dark, hull, hull, hull, hull, dark, dark, accent, dark, dark, dark, dark, accent, dark, dark, dark, dark]
		mt.lathe(E, prof, dark, 40, false, pc)
		mt.lathe(E, [Vector2(0, 0.4), Vector2(0.4, 0.4)], Color(0.07, 0.07, 0.09), 40)
		mt.lathe(E, [Vector2(0, 0.02), Vector2(0.06, 0.08), Vector2(0.13, 0.25), Vector2(0.16, 0.4)], hull, 24, true)
		for i in 18:
			var bx := E * Transform3D(Basis(UP, TAU * i / 18.0), Vector3(0, 0.33, 0))
			mt.rbox(bx * Transform3D(Basis(Vector3(1, 0, 0), deg_to_rad(32)), Vector3(0.27, 0, 0)), Vector3(0.24, 0.015, 0.11), 0.005, Color(0.5, 0.52, 0.56), 1)
		for i in 20:
			var px := E * Transform3D(Basis(UP, TAU * (i + 0.5) / 20.0), Vector3(0, 3.48, 0))
			mt.rbox(px * Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(20)), Vector3(0.5, 0, 0)), Vector3(0.025, 0.3, 0.13), 0.008, Color(0.3, 0.31, 0.35), 1)
		var glow: M = k.luz(Color(1.0, 0.72, 0.38), 4.0) if not landed else mt
		glow.lathe(E, [Vector2(0.37, 3.0), Vector2(0.12, 3.0), Vector2(0, 3.25)], Color(0.1, 0.1, 0.12), 32)
		for y in [0.9, 2.0, 2.8]:
			mt.ring(E * M.at(Vector3(0, y, 0)), lerpf(0.655, 0.585, clampf((y - 0.5) / 2.6, 0, 1)), 0.018, Color(0.3, 0.32, 0.36), 40, 6)
		# Pilón que une el motor al casco.
		mt.rbox(B * M.at(Vector3(1.02 * side, -0.02, 1.9)), Vector3(0.5, 0.2, 2.2), 0.08, hull.darkened(0.12), 3)

		# Deriva inclinada con perfil y punta roja.
		var fsec := []
		for d in [[0.42, 1.55, 3.2, 0.1, 0.48], [1.2, 2.1, 3.27, 0.07, 0.75], [1.8, 2.55, 3.32, 0.035, 0.96]]:
			fsec.append(_airfoil(16, d[3], Vector3(d[4] * side, d[0], d[1]), Vector3(0, 0, 1), Vector3(1, 0, 0), d[2] - d[1]))
		fsec = M.resample(fsec, 6)
		var fin_col := func(s: int, i: int) -> Color:
			return accent if s >= 9 else (dark if i == 0 or i == 15 else hull)
		mt.loft(B, fsec, hull, true, fin_col)
		# Toma de aire lateral, toberas de maniobra y cañón láser.
		mt.rbox(B * M.at(Vector3(0.98 * side, 0.2, -0.3), Vector3(0, 0, -18 * side)), Vector3(0.16, 0.34, 0.95), 0.05, dark, 2)
		mt.rbox(B * M.at(Vector3(1.02 * side, 0.2, -0.72), Vector3(0, 0, -18 * side)), Vector3(0.1, 0.26, 0.06), 0.02, Color(0.05, 0.05, 0.07), 1)
		for zz in [-3.5, -3.3]:
			mt.tube(B * Vector3(0.36 * side, 0.12, zz), B * Vector3(0.5 * side, 0.2, zz), 0.035, dark, 8)
		mt.tube(B * Vector3(0.55 * side, -0.28, -3.9), B * Vector3(0.55 * side, -0.28, -2.4), 0.05, dark, 10, 0.015)
		mt.tube(B * Vector3(0.55 * side, -0.28, -4.1), B * Vector3(0.55 * side, -0.28, -3.9), 0.032, Color(0.25, 0.26, 0.3), 8)
		k.luz(C.GLOW, 3.0).ball(B * Vector3(0.55 * side, -0.28, -4.1), 0.03, C.GLOW, 6)
		# Luz de aterrizaje.
		k.luz(Color(1, 0.96, 0.85), 3.0).ball(B * Vector3(0.7 * side, -0.38, -1.6), 0.06, Color.WHITE, 8, Vector3(1, 0.5, 1))

	# Lomo, antenas, tubo de pitot y trampillas.
	mt.rbox(B * M.at(Vector3(0, 0.76, 1.5)), Vector3(0.26, 0.09, 3.0), 0.04, accent, 2)
	for zz in [0.6, 1.4, 2.2]:
		mt.rbox(B * M.at(Vector3(0.45, 0.72, zz), Vector3(0, 0, -14)), Vector3(0.4, 0.03, 0.5), 0.012, hull.darkened(0.1), 1)
		mt.rbox(B * M.at(Vector3(-0.45, 0.72, zz), Vector3(0, 0, 14)), Vector3(0.4, 0.03, 0.5), 0.012, hull.darkened(0.1), 1)
	mt.tube(B * Vector3(0, 0.8, 2.4), B * Vector3(0, 1.25, 2.6), 0.016, dark, 6)
	mt.rbox(B * M.at(Vector3(0, 0.95, 0.6), Vector3(20, 0, 0)), Vector3(0.03, 0.34, 0.2), 0.012, dark, 1)
	mt.tube(B * Vector3(0, 0.0, -5.35), B * Vector3(0, 0.0, -4.8), 0.014, dark, 6)
	k.luz(Color(1, 0.2, 0.15), 3.0).ball(B * Vector3(0, 0.85, 2.95), 0.04, Color(1, 0.2, 0.15), 8)

	if landed:
		# Tren de aterrizaje: pata, amortiguador, tirante, dos ruedas y compuerta.
		for p in [Vector3(-1.4, 0, 1.2), Vector3(1.4, 0, 1.2), Vector3(0, 0, -2.6)]:
			var top: Vector3 = p + Vector3(0, 1.0, 0)
			var axle: Vector3 = p + Vector3(0, 0.24, 0)
			mt.tube(top, p + Vector3(0, 0.55, 0), 0.075, dark, 12, 0.015)
			mt.tube(p + Vector3(0, 0.55, 0), axle, 0.045, Color(0.85, 0.87, 0.9), 12)
			mt.tube(top + Vector3(0, -0.1, 0.5), p + Vector3(0, 0.5, 0), 0.03, dark, 8)
			mt.tube(axle + Vector3(-0.22, 0, 0), axle + Vector3(0.22, 0, 0), 0.035, dark, 8)
			for wx in [-0.16, 0.16]:
				var wxf := M.at(axle + Vector3(wx, 0, 0), Vector3(0, 0, 90))
				k.mate.ring(wxf, 0.15, 0.09, C.TYRE, 24, 10)
				mt.lathe(wxf, [Vector2(0, -0.05), Vector2(0.1, -0.05), Vector2(0.1, 0.05), Vector2(0, 0.05)], Color(0.6, 0.62, 0.66), 14)
			var sgn: float = signf(p.x) if p.x != 0.0 else 1.0
			mt.rbox(M.at(top + Vector3(0.28 * sgn, -0.25, 0), Vector3(0, 0, 70 * sgn)), Vector3(0.6, 0.03, 0.7), 0.012, hull.darkened(0.1), 1)
		# Escalerilla de acceso a la cabina.
		for dz in [-1.75, -1.35]:
			mt.tube(Vector3(-0.95, 0.02, dz), Vector3(-0.62, lift + 0.3, dz), 0.022, dark, 6)
		for i in 5:
			var t := (i + 0.6) / 5.5
			var q := Vector3(-0.95, 0.02, 0).lerp(Vector3(-0.62, lift + 0.3, 0), t)
			mt.tube(q + Vector3(0, 0, -1.75), q + Vector3(0, 0, -1.35), 0.018, Color(0.8, 0.82, 0.85), 6)
	var model := k.build("Modelo")
	root.add_child(model)
	return root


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
		var c := C.GRASS.lerp(C.GRASS_DARK, k)
		c = c.lerp(Color(0.55, 0.6, 0.28), clampf(fine.get_noise_2d(p.x * 0.35 + 50.0, p.y * 0.35) * 1.4, 0.0, 0.5))
		var soil := C.DIRT.lerp(C.DIRT_DARK, k * 0.6)
		soil = soil.lerp(C.DIRT_DARK, clampf(fine.get_noise_2d(p.x * 2.0, p.y * 2.0 + 90.0), 0.0, 0.35))
		# Franja de hierba pisada en el borde de la tierra.
		c = c.lerp(C.GRASS_DARK.lerp(C.DIRT_DARK, 0.45), smoothstep(0.02, 0.4, d) * (1.0 - smoothstep(0.4, 0.75, d)))
		c = c.lerp(soil, smoothstep(0.35, 0.75, d))
		return c.lerp(C.CLIFF.lerp(C.DIRT_DARK, k * 0.4), smoothstep(0.88, 0.99, e))


static func island(radius_x := 34.0, radius_z := 23.0, paths: Array = [], dirt_spots: Array = [], seed_value := 5, step := 0.45,
		grass_count := 26000) -> Node3D:
	var root := Node3D.new()
	root.name = "Isla"
	var T := Terrain.new(radius_x, radius_z, paths, dirt_spots, seed_value)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value * 31 + 3

	# --- Parte de arriba: rejilla fina y algo irregular, recortada contra el borde.
	var top: M = M.new()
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
	var cliff: M = M.new()
	var segs := 640
	var levels := 46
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
				var col := C.CLIFF.lerp(C.CLIFF_DARK, band * 0.75 + 0.25 * (strata.get_noise_3dv(mid * 1.5) * 0.5 + 0.5))
				col = col.lerp(C.DIRT_DARK.darkened(0.3), f * 0.85)
				if l <= 1:
					col = C.GRASS_DARK.lerp(C.DIRT_DARK, 0.25)
				elif l <= 3:
					col = C.DIRT_DARK.lerp(C.CLIFF, (l - 2) * 0.4)
				cliff.flat(t[0], t[1], t[2], Vector3(mid.x * 0.5, mid.y, mid.z * 0.5), cliff.vary(col, 0.03))
	# Rocas incrustadas en la pared y colgando por debajo.
	for i in 170:
		var gi := rng.randi() % segs
		var gl := rng.randi_range(3, levels - 3)
		var p: Vector3 = (grid[gl] as PackedVector3Array)[gi]
		var f := float(gl) / levels
		var squash := Vector3(rng.randf_range(0.8, 1.3), rng.randf_range(0.6, 1.5 + f), rng.randf_range(0.8, 1.3))
		cliff.rock(Transform3D(Basis.from_euler(Vector3(rng.randf() * 3.0, rng.randf() * 6.0, 0)).scaled(squash), p * Vector3(0.97, 1, 0.97)),
			rng.randf_range(0.6, 2.4), 0.4, i, C.CLIFF.lerp(C.CLIFF_DARK, rng.randf()).lerp(C.DIRT_DARK.darkened(0.3), f * 0.8), 2)
	cliff.commit(root, "mate")

	# --- Hierba: miles de matas de varias hojas, solo donde no hay tierra.
	var tuft: M = M.new()
	for b in 7:
		var ang := TAU * b / 7.0 + rng.randf() * 0.6
		var lean := Vector3(cos(ang), 0, sin(ang))
		var side := UP.cross(lean) * 0.022
		var hgt := rng.randf_range(0.2, 0.42)
		var base := lean * 0.03
		var pts := []
		for s in 4:
			var t := s / 3.0
			pts.append(base + lean * (0.16 * t * t) + UP * (hgt * t))
		for s in 3:
			var w0 := 1.0 - s / 3.0
			var w1 := 1.0 - (s + 1) / 3.0
			var c0 := C.GRASS_DARK.lerp(C.LEAF_LIGHT, s / 3.0)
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
	var small: M = M.new()
	var placed := 0
	tries = 0
	while placed < 1500 and tries < 40000:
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
			r, 0.3, placed, C.ROCK.lerp(C.DIRT_DARK, rng.randf() * 0.6), 1)
		placed += 1
	placed = 0
	tries = 0
	var petals := [Color(0.95, 0.9, 0.5), Color(0.92, 0.6, 0.85), Color(0.95, 0.95, 0.98), Color(0.6, 0.7, 1.0)]
	while placed < 700 and tries < 30000:
		tries += 1
		var p := Vector2(rng.randf_range(-half_x, half_x), rng.randf_range(-half_z, half_z))
		var e := T.edge(p)
		if e > 0.93 or T.dirt(p) > 0.15:
			continue
		var o := Vector3(p.x, T.height(p, e, 0.0), p.y)
		var hgt := rng.randf_range(0.18, 0.34)
		small.tube(o, o + Vector3(0, hgt, 0), 0.008, C.LEAF, 4)
		var pc: Color = petals[rng.randi() % petals.size()]
		for q in 5:
			var ang := TAU * q / 5.0
			small.ball(o + Vector3(cos(ang) * 0.035, hgt, sin(ang) * 0.035), 0.026, pc, 6, Vector3(1, 0.45, 1))
		small.ball(o + Vector3(0, hgt + 0.008, 0), 0.02, Color(0.98, 0.78, 0.2), 6)
		placed += 1
	small.commit(root, "mate")
	return root
