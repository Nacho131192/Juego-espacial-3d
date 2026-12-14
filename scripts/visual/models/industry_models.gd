class_name IndustryModels
extends RefCounted
## Modelos de alto detalle de la zona industrial: fábrica, depósitos, máquinas,
## centro de reparto, cinta, paneles solares, contenedor, invernaderos y consola.

const UP := Vector3.UP
const METAL := BaseModels.METAL
const METAL_DARK := BaseModels.METAL_DARK
const METAL_BAND := BaseModels.METAL_BAND
const GLOW := BaseModels.GLOW
const WARM := BaseModels.WARM
const PAINT := BaseModels.PAINT
const ACCENT := BaseModels.ACCENT
const PIPE := Color(0.55, 0.75, 0.8)
const STRIPE := Color(0.6, 0.3, 0.2)
const BOLT := Color(0.2, 0.21, 0.24)
const CONCRETE := Color(0.5, 0.5, 0.52)
const BLACK := Color(0.09, 0.09, 0.1)
const CONTAINER := Color(0.3, 0.5, 0.62)
const GREEN_LED := Color(0.4, 1.0, 0.45)
const RED_LED := Color(1.0, 0.25, 0.18)
const SCREEN := Color(1.0, 0.6, 0.2)


# ================================================================ PIEZAS COMUNES

static func _at(pos: Vector3, rot_deg := Vector3.ZERO) -> Transform3D:
	return MeshKit.at(pos, rot_deg)


## Fila de remaches entre a y b (solo en calidad alta).
static func _rivets(m: MeshKit, a: Vector3, b: Vector3, n: int, r := 0.022, col := BOLT) -> void:
	if not MeshKit.fine():
		return
	for i in n:
		m.ball(a.lerp(b, (i + 0.5) / n), r, col, 6)


## Prisma facetado de n caras (como un torno, pero con caras planas y sin reducir lados).
## La cara "s" queda centrada en el ángulo TAU*s/n. Los radios son hasta el vértice.
static func _ngon(m: MeshKit, xf: Transform3D, profile: Array, n: int, col: Color, cols: Array = []) -> void:
	var nb := xf.basis.orthonormalized()
	var ap := cos(PI / n)
	for i in profile.size() - 1:
		var p0: Vector2 = profile[i]
		var p1: Vector2 = profile[i + 1]
		var sn := Vector2(p1.y - p0.y, -(p1.x - p0.x) * ap).normalized()
		var c: Color = cols[i] if i < cols.size() else col
		for s in n:
			var a0 := TAU * (s - 0.5) / n
			var a1 := TAU * (s + 0.5) / n
			var am := TAU * s / n
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var nn := nb * (Vector3(cos(am), 0, sin(am)) * sn.x + UP * sn.y)
			m.quad(xf * (d0 * p0.x + UP * p0.y), xf * (d1 * p0.x + UP * p0.y), xf * (d1 * p1.x + UP * p1.y), xf * (d0 * p1.x + UP * p1.y), nn, nn, nn, nn, c)


## Chapa ondulada: nervios verticales redondeados. "top" da la altura en cada punto.
static func _corrugated(m: MeshKit, center: Vector3, out: Vector3, length: float, y0: float, top: Callable, col: Color, pitch := 0.17, depth := 0.1) -> void:
	var dir := UP.cross(out)
	pitch *= float(MeshKit.pick(2.0, 1.4, 1.0))
	var n := maxi(int(round(length / pitch)), 1)
	var pw := length / n
	var bs := Basis(dir, UP, out)
	for i in n:
		var x := -length * 0.5 + (i + 0.5) * pw
		var h: float = float(top.call(x)) - y0
		m.rbox(Transform3D(bs, center + dir * x + UP * (y0 + h * 0.5)), Vector3(pw * 0.68, h, depth), depth * 0.45, m.vary(col, 0.022), 2)


## Brida con pernos, perpendicular al eje.
static func _flange(m: MeshKit, pos: Vector3, axis: Vector3, r: float, col: Color) -> void:
	axis = axis.normalized()
	m.tube(pos - axis * 0.04, pos + axis * 0.04, r * 1.5, col, 18, 0.01)
	if MeshKit.fine():
		var xf := MeshKit.along(pos, pos + axis)
		for i in 8:
			var a := TAU * i / 8.0
			var p := xf * Vector3(cos(a) * r * 1.27, 0, sin(a) * r * 1.27)
			m.tube(p - axis * 0.062, p + axis * 0.062, maxf(r * 0.11, 0.012), BOLT, 6)


## Tubería con bridas cerca de los codos y a intervalos.
static func _fpipe(m: MeshKit, pts: Array, r: float, col: Color, sides := 16) -> void:
	m.pipe(pts, r, col, sides)
	var fc := col.darkened(0.14)
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var l := a.distance_to(b)
		if l < r * 6.0:
			continue
		var d := (b - a) / l
		_flange(m, a + d * r * 2.3, d, r, fc)
		_flange(m, b - d * r * 2.3, d, r, fc)
		var extra := int(l / 1.7)
		for j in extra:
			_flange(m, a.lerp(b, (j + 1.0) / (extra + 1)), d, r, fc)


## Válvula con volante sobre una tubería.
static func _valve(m: MeshKit, pos: Vector3, axis: Vector3, r: float, up := Vector3.UP, wheel := ACCENT) -> void:
	axis = axis.normalized()
	m.ball(pos, r * 1.55, METAL_DARK, 14)
	_flange(m, pos - axis * r * 1.7, axis, r, METAL_DARK)
	_flange(m, pos + axis * r * 1.7, axis, r, METAL_DARK)
	var top := pos + up * r * 4.2
	m.tube(pos, top, r * 0.28, METAL_DARK, 8)
	m.tube(pos + up * r * 1.3, pos + up * r * 2.1, r * 0.6, METAL_BAND, 10, 0.01)
	var wxf := MeshKit.along(top, top + up)
	m.ring(wxf, r * 1.9, r * 0.2, wheel, 20, 6)
	for i in 4:
		var a := TAU * i / 4.0
		m.tube(top, wxf * Vector3(cos(a) * r * 1.9, 0, sin(a) * r * 1.9), r * 0.13, wheel, 6)
	m.ball(top, r * 0.4, METAL_BAND, 8)


## Soporte de tubería: poste con placa, silla y abrazadera.
static func _support(m: MeshKit, p: Vector3, axis: Vector3, r: float, ground := 0.0) -> void:
	axis = axis.normalized()
	var side := UP.cross(axis).normalized()
	var h := p.y - r - ground
	var bs := Basis(side, UP, axis)
	m.rbox(Transform3D(bs, Vector3(p.x, ground + h * 0.5, p.z)), Vector3(0.1, h, 0.1), 0.02, METAL_DARK)
	m.rbox(Transform3D(bs, Vector3(p.x, ground + 0.025, p.z)), Vector3(0.34, 0.05, 0.3), 0.012, METAL_BAND, 1)
	m.rbox(Transform3D(bs, Vector3(p.x, p.y - r - 0.03, p.z)), Vector3(r * 2.8, 0.06, 0.18), 0.015, METAL_BAND, 1)
	m.ring(MeshKit.along(p, p + axis), r + 0.012, 0.022, METAL_BAND, 16, 6)
	if h > 1.2:
		for s: float in [-1.0, 1.0]:
			m.tube(Vector3(p.x, ground + 0.05, p.z) + side * s * 0.45, Vector3(p.x, ground + minf(h * 0.6, 1.3), p.z), 0.025, METAL_DARK, 6)
	if MeshKit.fine():
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				m.tube(Vector3(p.x, ground + 0.04, p.z) + side * sx * 0.13 + axis * sz * 0.11, Vector3(p.x, ground + 0.085, p.z) + side * sx * 0.13 + axis * sz * 0.11, 0.02, BOLT, 6)


## Escalerilla vertical pegada a una pared, con jaula de protección.
static func _ladder(m: MeshKit, base: Vector3, h: float, out: Vector3, cage_from := 2.2, col := METAL_DARK, cage_to := -1.0) -> void:
	out = out.normalized()
	var dir := UP.cross(out).normalized()
	var w := 0.44
	var c := base + out * 0.16
	for s: float in [-1.0, 1.0]:
		m.tube(c + dir * s * w * 0.5, c + dir * s * w * 0.5 + UP * h, 0.026, col, 8, 0.008)
	var n := int((h - 0.2) / 0.28)
	for i in n:
		var y := 0.22 + i * 0.28
		m.tube(c + UP * y - dir * w * 0.5, c + UP * y + dir * w * 0.5, 0.017, col.lightened(0.15), 6)
	var ns := maxi(int(h / 1.4), 2)
	for i in ns:
		var y := lerpf(0.35, h - 0.25, float(i) / (ns - 1))
		for s: float in [-1.0, 1.0]:
			m.tube(base + dir * s * w * 0.5 + UP * y - out * 0.1, c + dir * s * w * 0.5 + UP * y, 0.018, col, 6)
	if cage_to < 0.0:
		cage_to = h
	if cage_from < cage_to - 0.5:
		var cc := c + out * 0.33
		var nh := maxi(int((cage_to - cage_from) / 0.65), 1)
		for i in nh + 1:
			m.ring(_at(cc + UP * lerpf(cage_from, cage_to, float(i) / nh)), 0.37, 0.014, col, 20, 5)
		for i in 5:
			var a := deg_to_rad(-80.0 + i * 40.0)
			var p := cc + (out * cos(a) + dir * sin(a)) * 0.37
			m.rbox(Transform3D(Basis(dir, UP, out), p + UP * (cage_from + cage_to) * 0.5), Vector3(0.03, cage_to - cage_from, 0.012), 0.004, col, 1)


## Barandilla por una línea de puntos (a ras de suelo de la pasarela).
static func _railing(m: MeshKit, pts: Array, h := 1.0, col := PAINT) -> void:
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		m.tube(a + UP * h, b + UP * h, 0.026, col, 8)
		m.tube(a + UP * h * 0.52, b + UP * h * 0.52, 0.018, col, 6)
		var n := maxi(int(ceil(a.distance_to(b) / 0.9)), 1)
		for j in n:
			var p := a.lerp(b, float(j) / n)
			m.tube(p, p + UP * h, 0.022, col, 6)
	for i in pts.size():
		var p: Vector3 = pts[i]
		m.ball(p + UP * h, 0.032, col, 8)
		if i == pts.size() - 1:
			m.tube(p, p + UP * h, 0.022, col, 6)


## Ventana encendida con marco, parteluces, alféizar y visera.
static func _window(k: ModelKit, xf: Transform3D, w: float, h: float, bars := 3, energy := 1.8) -> void:
	var m: MeshKit = k.metal
	var fr := METAL_BAND
	k.luz(WARM, energy).rbox(xf, Vector3(w, h, 0.05), 0.005, WARM, 1)
	var t := 0.08
	m.rbox(xf * _at(Vector3(0, h * 0.5 + t * 0.5, 0.03)), Vector3(w + t * 2.0, t, 0.16), 0.02, fr)
	m.rbox(xf * _at(Vector3(0, -h * 0.5 - t * 0.5, 0.05)), Vector3(w + t * 3.0, t, 0.22), 0.02, fr)
	for s: float in [-1.0, 1.0]:
		m.rbox(xf * _at(Vector3(s * (w * 0.5 + t * 0.5), 0, 0.03)), Vector3(t, h, 0.16), 0.02, fr)
		_rivets(m, xf * Vector3(s * (w * 0.5 + t * 0.5), -h * 0.5, 0.115), xf * Vector3(s * (w * 0.5 + t * 0.5), h * 0.5, 0.115), 4, 0.016)
	for i in range(1, bars):
		m.rbox(xf * _at(Vector3(-w * 0.5 + w * i / bars, 0, 0.035)), Vector3(0.035, h, 0.05), 0.01, fr, 1)
	m.rbox(xf * _at(Vector3(0, 0, 0.035)), Vector3(w, 0.03, 0.05), 0.01, fr, 1)
	m.rbox(xf * _at(Vector3(0, h * 0.5 + t + 0.05, 0.14), Vector3(28, 0, 0)), Vector3(w + t * 3.0, 0.025, 0.3), 0.01, METAL_DARK, 1)
	_rivets(m, xf * Vector3(-w * 0.5, h * 0.5 + t * 0.5, 0.115), xf * Vector3(w * 0.5, h * 0.5 + t * 0.5, 0.115), 7, 0.016)


## Cuadro eléctrico de pared. xf: centro de la cara trasera (X ancho, Y alto, Z fuera).
static func _cabinet(k: ModelKit, xf: Transform3D, w: float, h: float, d := 0.28) -> void:
	var m: MeshKit = k.metal
	m.rbox(xf * _at(Vector3(0, 0, d * 0.5)), Vector3(w, h, d), 0.025, m.vary(Color(0.62, 0.65, 0.66), 0.02))
	m.rbox(xf * _at(Vector3(0, 0, d + 0.008)), Vector3(w - 0.09, h - 0.09, 0.03), 0.012, Color(0.7, 0.72, 0.73))
	m.rbox(xf * _at(Vector3(0, h * 0.5 + 0.02, d * 0.55)), Vector3(w + 0.06, 0.03, d + 0.1), 0.01, METAL_DARK, 1)
	m.rbox(xf * _at(Vector3(w * 0.32, 0, d + 0.035)), Vector3(0.035, 0.16, 0.03), 0.008, BOLT, 1)
	for y: float in [-0.32, 0.32]:
		m.tube(xf * Vector3(-w * 0.5 + 0.03, h * y - 0.05, d + 0.015), xf * Vector3(-w * 0.5 + 0.03, h * y + 0.05, d + 0.015), 0.016, BOLT, 6)
	for i in 5:
		m.rbox(xf * _at(Vector3(-w * 0.1, -h * 0.3 + i * 0.035, d + 0.028), Vector3(-30, 0, 0)), Vector3(w * 0.42, 0.02, 0.012), 0.004, METAL_DARK, 1)
	m.rbox(xf * _at(Vector3(-w * 0.1, h * 0.22, d + 0.026)), Vector3(w * 0.34, w * 0.3, 0.006), 0.003, PAINT, 1)
	m.rbox(xf * _at(Vector3(-w * 0.1, h * 0.22, d + 0.03)), Vector3(w * 0.05, w * 0.18, 0.006), 0.002, BLACK, 1)
	k.luz(GREEN_LED, 2.5).ball(xf * Vector3(w * 0.3, h * 0.36, d + 0.025), 0.022, GREEN_LED, 8)
	k.luz(RED_LED, 2.5).ball(xf * Vector3(w * 0.18, h * 0.36, d + 0.025), 0.022, RED_LED, 8)
	_rivets(m, xf * Vector3(-w * 0.5 + 0.02, -h * 0.5 + 0.02, d), xf * Vector3(w * 0.5 - 0.02, -h * 0.5 + 0.02, d), 6, 0.012)
	_rivets(m, xf * Vector3(-w * 0.5 + 0.02, h * 0.5 - 0.02, d), xf * Vector3(w * 0.5 - 0.02, h * 0.5 - 0.02, d), 6, 0.012)


## Foco de pared orientado hacia abajo.
static func _flood(k: ModelKit, pos: Vector3, out: Vector3, tilt := 30.0, energy := 3.0) -> void:
	var m: MeshKit = k.metal
	out = out.normalized()
	m.rbox(ModelKit.wall_xf(pos + out * 0.015, out), Vector3(0.16, 0.16, 0.03), 0.008, METAL_BAND, 1)
	m.pipe([pos, pos + out * 0.3, pos + out * 0.3 - UP * 0.08], 0.022, METAL_BAND, 8)
	var xf := ModelKit.wall_xf(pos + out * 0.33 - UP * 0.14, out) * _at(Vector3.ZERO, Vector3(tilt, 0, 0))
	m.rbox(xf, Vector3(0.36, 0.25, 0.14), 0.03, METAL_DARK)
	m.rbox(xf * _at(Vector3(0, 0, 0.075)), Vector3(0.38, 0.27, 0.03), 0.012, BOLT, 1)
	k.luz(WARM, energy).rbox(xf * _at(Vector3(0, 0, 0.088)), Vector3(0.31, 0.2, 0.02), 0.006, WARM, 1)
	for i in 6:
		m.rbox(xf * _at(Vector3(-0.14 + i * 0.056, 0, -0.085)), Vector3(0.014, 0.21, 0.05), 0.004, METAL_BAND, 1)


## Rejilla de lamas inclinadas en una pared.
static func _louvre(m: MeshKit, xf: Transform3D, w: float, h: float, n: int, col := METAL_DARK) -> void:
	m.rbox(xf * _at(Vector3(0, 0, 0.005)), Vector3(w, h, 0.02), 0.004, BLACK, 1)
	var t := 0.045
	for s: float in [-1.0, 1.0]:
		m.rbox(xf * _at(Vector3(s * (w * 0.5 + t * 0.5), 0, 0.03)), Vector3(t, h + t * 2.0, 0.08), 0.014, col)
		m.rbox(xf * _at(Vector3(0, s * (h * 0.5 + t * 0.5), 0.03)), Vector3(w, t, 0.08), 0.014, col)
	for i in n:
		m.rbox(xf * _at(Vector3(0, -h * 0.5 + (i + 0.5) * h / n, 0.035), Vector3(-38, 0, 0)), Vector3(w, 0.012, h / n * 1.15), 0.005, m.vary(col.lightened(0.12), 0.02), 1)


## Caja de madera (o maleta metálica) detallada. xf: centro de la base.
static func _crate(k: ModelKit, xf: Transform3D, s: float, metal_case := false) -> void:
	if metal_case:
		var mm: MeshKit = k.metal
		var cc := mm.vary(CONTAINER, 0.04)
		mm.rbox(xf * _at(Vector3(0, s * 0.5, 0)), Vector3(s, s, s), 0.035, cc, 3)
		for y: float in [0.22, 0.78]:
			mm.rbox(xf * _at(Vector3(0, s * y, 0)), Vector3(s + 0.025, 0.05, s + 0.025), 0.012, METAL_BAND)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				for sy: float in [0.0, 1.0]:
					mm.rbox(xf * _at(Vector3(sx * (s * 0.5 - 0.03), sy * (s - 0.07) + 0.035, sz * (s * 0.5 - 0.03))), Vector3(0.085, 0.085, 0.085), 0.02, METAL)
			mm.rbox(xf * _at(Vector3(sx * 0.1, s * 0.6, s * 0.5 + 0.01)), Vector3(0.05, 0.1, 0.02), 0.006, METAL, 1)
		mm.pipe([xf * Vector3(-0.09, s + 0.0, 0), xf * Vector3(-0.09, s + 0.05, 0), xf * Vector3(0.09, s + 0.05, 0), xf * Vector3(0.09, s, 0)], 0.014, BOLT, 6)
		k.luz(GLOW, 2.0).rbox(xf * _at(Vector3(0, s * 0.42, s * 0.5 + 0.006)), Vector3(s * 0.5, 0.035, 0.012), 0.004, GLOW, 1)
		return
	var m: MeshKit = k.mate
	var wood := m.vary(BaseModels.WOOD_LIGHT, 0.05)
	m.rbox(xf * _at(Vector3(0, s * 0.5, 0)), Vector3(s - 0.05, s - 0.05, s - 0.05), 0.01, wood.darkened(0.35), 1)
	var c := Vector3(0, s * 0.5, 0)
	var faces := [[Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(-1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(0, 1, 0)], [Vector3(0, 1, 0), Vector3(0, 0, -1)]]
	for fi in faces.size():
		var o: Vector3 = faces[fi][0]
		var v: Vector3 = faces[fi][1]
		var u := v.cross(o)
		var fx := xf * Transform3D(Basis(u, v, o), c + o * (s * 0.5 - 0.02))
		for i in 5:
			m.rbox(fx * _at(Vector3(-s * 0.5 + (i + 0.5) * s / 5.0, 0, 0)), Vector3(s / 5.0 - 0.008, s - 0.03, 0.03), 0.008, m.vary(wood, 0.05), 1)
		var fw := wood.darkened(0.14)
		for e: float in [-1.0, 1.0]:
			m.rbox(fx * _at(Vector3(0, e * (s * 0.5 - 0.035), 0.022)), Vector3(s, 0.065, 0.03), 0.009, m.vary(fw, 0.03), 1)
			m.rbox(fx * _at(Vector3(e * (s * 0.5 - 0.035), 0, 0.022)), Vector3(0.065, s - 0.13, 0.03), 0.009, m.vary(fw, 0.03), 1)
		if fi < 4:
			m.rbox(fx * _at(Vector3(0, 0, 0.02), Vector3(0, 0, 45.0 if fi % 2 == 0 else -45.0)), Vector3(s * 1.2, 0.06, 0.026), 0.008, m.vary(fw, 0.03), 1)
		if MeshKit.fine():
			for ex: float in [-1.0, 1.0]:
				for ey: float in [-1.0, 1.0]:
					k.metal.ball(fx * Vector3(ex * (s * 0.5 - 0.035), ey * (s * 0.5 - 0.035), 0.036), 0.011, BOLT, 6)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			for sy: float in [0.0, 1.0]:
				k.metal.rbox(xf * _at(Vector3(sx * (s * 0.5 - 0.025), sy * (s - 0.06) + 0.03, sz * (s * 0.5 - 0.025))), Vector3(0.075, 0.075, 0.075), 0.012, METAL_DARK, 1)


# ================================================================ HUMO

## Humo: volutas grises facetadas que suben y se abren (pieza estática).
static func smoke(height := 5.0) -> Node3D:
	var n := Node3D.new()
	n.name = "Humo"
	var m := MeshKit.new()
	for i in 6:
		var t := float(i) / 5.0
		var puff := Color(0.72, 0.72, 0.74, lerpf(0.75, 0.15, t))
		var r := lerpf(0.45, 1.3, t)
		var c := Vector3(t * t * 1.6, 0.3 + t * height, sin(t * 5.0) * 0.4)
		m.rock(Transform3D(Basis.from_scale(Vector3(1.0, 0.86, 1.0)), c), r * 0.9, 0.3, 40 + i, puff, 3, 0.03)
		# Volutas menores pegadas a la principal.
		for j in 3:
			var a := TAU * j / 3.0 + i * 1.3
			var o := Vector3(cos(a) * r * 0.62, sin(a * 1.7) * r * 0.35, sin(a) * r * 0.62)
			m.rock(_at(c + o), r * 0.5, 0.28, 90 + i * 7 + j, Color(puff.r, puff.g, puff.b, puff.a * 0.9), 1, 0.03)
	var mi := m.commit(n, "mate")
	if mi != null:
		var mat := mi.material_override as StandardMaterial3D
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 1.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


# ================================================================ FÁBRICA

static func _roof_y(x: float) -> float:
	return 4.4 + (x + 4.2) / 8.4


## Chimenea troncocónica con franjas, virolas, boca hueca y collarín.
static func _chimney(k: ModelKit, base: Vector3, h: float, r0: float, r1: float, stripes: Array) -> void:
	var m: MeshKit = k.metal
	var body := METAL_DARK.lightened(0.15)
	var ys := [0.0]
	var n := int(h / 0.45)
	for i in range(1, n):
		ys.append(h * i / n)
	for s: float in stripes:
		ys.append(s - 0.16)
		ys.append(s + 0.16)
	ys.append(h)
	ys.sort()
	var prof := []
	var cols := []
	for i in ys.size():
		var y: float = ys[i]
		prof.append(Vector2(lerpf(r0, r1, y / h), y))
		if i < ys.size() - 1:
			var mid: float = (y + float(ys[i + 1])) * 0.5
			var c := m.vary(body, 0.025)
			for s: float in stripes:
				if absf(mid - s) < 0.16:
					c = STRIPE
			cols.append(c)
	prof.append(Vector2(r1 + 0.05, h + 0.02))
	prof.append(Vector2(r1 + 0.05, h + 0.12))
	prof.append(Vector2(r1 - 0.07, h + 0.12))
	prof.append(Vector2(r1 - 0.07, h - 0.7))
	prof.append(Vector2(0, h - 0.7))
	cols.append_array([METAL_BAND, METAL_BAND, METAL_BAND, BLACK, BLACK])
	m.lathe(_at(base), prof, body, 36, false, cols)
	for i in range(1, n):
		var y := h * i / n
		var rr := lerpf(r0, r1, y / h)
		m.ring(_at(base + UP * y), rr + 0.004, 0.016, METAL_BAND, 36, 5)
		if MeshKit.fine():
			for j in 24:
				var a := TAU * (j + 0.5 * (i % 2)) / 24.0
				m.ball(base + Vector3(cos(a) * (rr + 0.006), y + 0.06, sin(a) * (rr + 0.006)), 0.016, BOLT, 6)
	# Collarín sobre la cubierta.
	m.lathe(_at(base), [Vector2(r0 + 0.3, 0.3), Vector2(r0 + 0.3, 0.62), Vector2(r0 + 0.06, 0.95), Vector2(r0 + 0.06, 1.05), Vector2(r0 - 0.02, 1.05)], METAL_BAND, 36)


## Complejo de fábrica: nave principal con chimeneas, anexo en diente de sierra, tuberías y ventanas encendidas.
static func factory() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var mt: MeshKit = k.mate
	var back := METAL_DARK.darkened(0.3)
	var z_axis := Vector3(0, 0, 1)

	# ---- Nave principal: núcleo oscuro y chapa ondulada.
	m.rbox(_at(Vector3(0, 2.1, 0)), Vector3(7.92, 4.2, 5.92), 0.02, back, 1)
	var wa := PackedVector3Array()
	var wb := PackedVector3Array()
	for p: Vector2 in [Vector2(-3.96, 4.0), Vector2(-3.96, 4.25), Vector2(3.96, 5.2), Vector2(3.96, 4.0)]:
		wa.append(Vector3(p.x, p.y, -2.96))
		wb.append(Vector3(p.x, p.y, 2.96))
	m.loft(Transform3D.IDENTITY, [wa, wb], back)
	var top_front := func(x: float) -> float: return _roof_y(x) - 0.14
	var top_back := func(x: float) -> float: return _roof_y(-x) - 0.14
	var top_left := func(_x: float) -> float: return _roof_y(-4.0) - 0.14
	var top_right := func(_x: float) -> float: return _roof_y(4.0) - 0.14
	_corrugated(m, Vector3(0, 0, 3.0), Vector3(0, 0, 1), 8.0, 0.5, top_front, METAL)
	_corrugated(m, Vector3(0, 0, -3.0), Vector3(0, 0, -1), 8.0, 0.5, top_back, METAL)
	_corrugated(m, Vector3(4.0, 0, 0), Vector3(1, 0, 0), 6.0, 0.5, top_right, METAL)
	_corrugated(m, Vector3(-4.0, 0, 0), Vector3(-1, 0, 0), 6.0, 0.5, top_left, METAL)
	# Postes de esquina y correas con remaches.
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var ch := _roof_y(sx * 4.0) - 0.1
			m.rbox(_at(Vector3(sx * 4.0, ch * 0.5, sz * 3.0)), Vector3(0.3, ch, 0.3), 0.04, METAL_DARK)
			_rivets(m, Vector3(sx * 4.0, 0.6, sz * 3.16), Vector3(sx * 4.0, ch - 0.1, sz * 3.16), 18)
			_rivets(m, Vector3(sx * 4.16, 0.6, sz * 3.0), Vector3(sx * 4.16, ch - 0.1, sz * 3.0), 18)
	for y: float in [2.08, 3.62]:
		for sz: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(0, y, sz * 3.07)), Vector3(7.8, 0.13, 0.06), 0.015, METAL_DARK)
			_rivets(m, Vector3(-3.8, y, sz * 3.105), Vector3(3.8, y, sz * 3.105), 40)
		for sx: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(sx * 4.07, y, 0)), Vector3(0.06, 0.13, 5.8), 0.015, METAL_DARK)
			_rivets(m, Vector3(sx * 4.105, y, -2.8), Vector3(sx * 4.105, y, 2.8), 30)

	# ---- Zócalo por paneles con pernos.
	for side in [[Vector3(0, 0, 3.1), Vector3(0, 0, 1), 8.2], [Vector3(0, 0, -3.1), Vector3(0, 0, -1), 8.2],
			[Vector3(4.1, 0, 0), Vector3(1, 0, 0), 6.2], [Vector3(-4.1, 0, 0), Vector3(-1, 0, 0), 6.2]]:
		var out: Vector3 = side[1]
		var sl: float = side[2]
		var sxf := ModelKit.wall_xf(side[0], out)
		var np := int(sl / 0.82)
		for i in np:
			var px := -sl * 0.5 + (i + 0.5) * sl / np
			m.rbox(sxf * _at(Vector3(px, 0.25, -0.06)), Vector3(sl / np - 0.02, 0.5, 0.14), 0.025, m.vary(METAL_BAND, 0.02))
			_rivets(m, sxf * Vector3(px - sl / np * 0.4, 0.42, 0.012), sxf * Vector3(px + sl / np * 0.4, 0.42, 0.012), 4, 0.02, METAL_DARK)
			_rivets(m, sxf * Vector3(px - sl / np * 0.4, 0.09, 0.012), sxf * Vector3(px + sl / np * 0.4, 0.09, 0.012), 4, 0.02, METAL_DARK)
		m.rbox(sxf * _at(Vector3(0, 0.52, -0.03)), Vector3(sl + 0.04, 0.05, 0.2), 0.015, METAL_DARK, 1)

	# ---- Cubierta inclinada: tablero, chapas, juntas alzadas, lucernarios.
	var xdir := Vector3(8.4, 1.0, 0).normalized()
	var ndir := z_axis.cross(xdir)
	var rb := Basis(xdir, ndir, z_axis)
	var roof := Transform3D(rb, Vector3(0, 4.9, 0))
	m.rbox(roof * _at(Vector3(0, -0.09, 0)), Vector3(8.8, 0.16, 6.6), 0.03, METAL_DARK.darkened(0.15), 1)
	var seams := 16
	for i in seams:
		var zz := -3.3 + (i + 0.5) * 6.6 / seams
		m.rbox(roof * _at(Vector3(0, 0.005, zz)), Vector3(8.76, 0.03, 6.6 / seams - 0.03), 0.008, m.vary(METAL_DARK, 0.03), 1)
	for i in seams + 1:
		var zz := -3.3 + i * 6.6 / seams
		m.rbox(roof * _at(Vector3(0, 0.035, zz)), Vector3(8.8, 0.075, 0.045), 0.015, METAL_BAND)
		_rivets(m, roof * Vector3(-4.3, 0.075, zz), roof * Vector3(4.3, 0.075, zz), 22, 0.016)
	# Remates de alero y canalón.
	for sz: float in [-1.0, 1.0]:
		m.rbox(roof * _at(Vector3(0, -0.2, sz * 3.2)), Vector3(8.8, 0.34, 0.1), 0.025, METAL_BAND)
		_rivets(m, roof * Vector3(-4.3, -0.2, sz * 3.255), roof * Vector3(4.3, -0.2, sz * 3.255), 44, 0.018, METAL_DARK)
	for sx: float in [-1.0, 1.0]:
		m.rbox(roof * _at(Vector3(sx * 4.38, -0.14, 0)), Vector3(0.08, 0.3, 6.5), 0.02, METAL_BAND)
	m.tube(Vector3(-4.52, 4.28, -3.3), Vector3(-4.52, 4.28, 3.3), 0.09, METAL, 12, 0.02)
	_fpipe(m, [Vector3(-4.52, 4.24, 3.15), Vector3(-4.3, 3.95, 3.22), Vector3(-4.3, 3.2, 3.22)], 0.055, METAL, 10)
	# Lucernarios.
	for sx: float in [-2.7, 0.0, 2.7]:
		var lx := roof * _at(Vector3(sx, 0, 1.45))
		m.rbox(lx * _at(Vector3(0, 0.13, 0)), Vector3(1.8, 0.26, 1.3), 0.03, METAL_BAND)
		k.luz(WARM, 1.3).rbox(lx * _at(Vector3(0, 0.265, 0)), Vector3(1.62, 0.02, 1.12), 0.004, WARM, 1)
		k.cristal.rbox(lx * _at(Vector3(0, 0.31, 0)), Vector3(1.66, 0.02, 1.16), 0.004, BaseModels.GLASS, 1)
		for i in 5:
			m.rbox(lx * _at(Vector3(-0.81 + i * 0.405, 0.31, 0)), Vector3(0.04, 0.06, 1.24), 0.012, METAL_DARK, 1)
		for sz: float in [-1.0, 0.0, 1.0]:
			m.rbox(lx * _at(Vector3(0, 0.31, sz * 0.6)), Vector3(1.76, 0.06, 0.04), 0.012, METAL_DARK, 1)
		_rivets(m, lx * Vector3(-0.85, 0.13, 0.655), lx * Vector3(0.85, 0.13, 0.655), 12, 0.018)
		_rivets(m, lx * Vector3(-0.85, 0.13, -0.655), lx * Vector3(0.85, 0.13, -0.655), 12, 0.018)

	# ---- Portón seccional con marco, guías, franja luminosa y bolardos.
	var door := ModelKit.wall_xf(Vector3(0, 0, 3.06), z_axis)
	m.rbox(door * _at(Vector3(0, 1.1, 0.0)), Vector3(2.0, 2.2, 0.08), 0.01, BLACK, 1)
	var slats := 15
	for i in slats:
		var sy := 0.12 + (i + 0.5) * 2.06 / slats
		m.rbox(door * _at(Vector3(0, sy, 0.05)), Vector3(1.98, 2.06 / slats - 0.012, 0.07), 0.02, m.vary(METAL_DARK, 0.03))
		if i % 5 == 3:
			for wx in 4:
				k.luz(WARM, 1.4).rbox(door * _at(Vector3(-0.72 + wx * 0.48, sy, 0.09)), Vector3(0.3, 0.07, 0.012), 0.004, WARM, 1)
	for i in 10:
		m.rbox(door * _at(Vector3(-0.9 + i * 0.2, 0.06, 0.06)), Vector3(0.2, 0.12, 0.08), 0.01, PAINT if i % 2 == 0 else BLACK, 1)
	for s: float in [-1.0, 1.0]:
		m.rbox(door * _at(Vector3(s * 1.1, 1.18, 0.08)), Vector3(0.2, 2.36, 0.22), 0.03, METAL_BAND)
		m.rbox(door * _at(Vector3(s * 0.97, 1.1, 0.12)), Vector3(0.06, 2.2, 0.1), 0.012, METAL, 1)
		_rivets(m, door * Vector3(s * 1.1, 0.15, 0.195), door * Vector3(s * 1.1, 2.3, 0.195), 12)
		# Bolardos.
		var bp := Vector3(s * 1.45, 0, 3.75)
		m.tube(bp, bp + UP * 0.85, 0.09, PAINT, 14, 0.02)
		for y: float in [0.3, 0.6]:
			m.tube(bp + UP * y, bp + UP * (y + 0.12), 0.094, BLACK, 14)
		m.ball(bp + UP * 0.85, 0.09, PAINT, 14)
		m.tube(bp, bp + UP * 0.04, 0.16, METAL_BAND, 14, 0.01)
	m.rbox(door * _at(Vector3(0, 2.36, 0.08)), Vector3(2.4, 0.36, 0.24), 0.03, METAL_BAND)
	k.luz(GLOW, 2.0).rbox(door * _at(Vector3(0, 2.35, 0.2)), Vector3(1.6, 0.2, 0.03), 0.008, GLOW, 1)
	for i in 9:
		m.rbox(door * _at(Vector3(-0.8 + i * 0.2, 2.35, 0.215)), Vector3(0.02, 0.22, 0.02), 0.005, METAL_BAND, 1)
	_rivets(m, door * Vector3(-1.1, 2.5, 0.2), door * Vector3(1.1, 2.5, 0.2), 14)
	mt.rbox(_at(Vector3(0, 0.03, 3.75)), Vector3(2.6, 0.06, 1.3), 0.015, CONCRETE, 1)

	# ---- Ventanas, puerta de personal, cuadros, focos.
	for i in 3:
		_window(k, ModelKit.wall_xf(Vector3(-2.4 + i * 2.4, 2.8, 3.07), z_axis), 1.5, 0.7, 4)
	for z: float in [-1.6, 1.5]:
		_window(k, ModelKit.wall_xf(Vector3(4.07, 2.85, z + 0.6), Vector3(1, 0, 0)), 1.1, 0.55, 3)
	for x: float in [-2.6, 0.0, 2.6]:
		_window(k, ModelKit.wall_xf(Vector3(x, 2.8, -3.07), Vector3(0, 0, -1)), 1.5, 0.7, 4)
	var pd := ModelKit.wall_xf(Vector3(-2.85, 0, 3.07), z_axis)
	m.rbox(pd * _at(Vector3(0, 1.0, 0.02)), Vector3(0.86, 1.96, 0.08), 0.02, Color(0.34, 0.46, 0.52))
	m.rbox(pd * _at(Vector3(0, 1.0, 0.0)), Vector3(1.04, 2.1, 0.07), 0.02, METAL_BAND)
	m.rbox(pd * _at(Vector3(0, 0.55, 0.065)), Vector3(0.66, 0.7, 0.02), 0.012, Color(0.3, 0.41, 0.47), 1)
	k.luz(WARM, 1.8).rbox(pd * _at(Vector3(0, 1.5, 0.065)), Vector3(0.42, 0.42, 0.02), 0.01, WARM, 1)
	m.pipe([pd * Vector3(0.3, 1.0, 0.06), pd * Vector3(0.3, 1.0, 0.12), pd * Vector3(0.3, 1.18, 0.12), pd * Vector3(0.3, 1.18, 0.06)], 0.014, METAL, 6)
	for y: float in [0.3, 1.0, 1.7]:
		m.tube(pd * Vector3(-0.44, y - 0.06, 0.07), pd * Vector3(-0.44, y + 0.06, 0.07), 0.02, BOLT, 6)
	mt.rbox(pd * _at(Vector3(0, 0.04, 0.4)), Vector3(1.1, 0.08, 0.7), 0.015, CONCRETE, 1)
	_flood(k, Vector3(-2.85, 2.28, 3.1), z_axis, 40.0, 2.5)
	_cabinet(k, ModelKit.wall_xf(Vector3(2.35, 1.25, 3.08), z_axis), 0.85, 1.3)
	_cabinet(k, ModelKit.wall_xf(Vector3(3.3, 1.35, 3.08), z_axis), 0.5, 0.8, 0.22)
	m.pipe([Vector3(2.35, 1.9, 3.22), Vector3(2.35, 2.22, 3.22), Vector3(3.85, 2.22, 3.22), Vector3(3.85, 0.1, 3.22)], 0.03, METAL_DARK, 8)
	m.pipe([Vector3(3.3, 1.75, 3.2), Vector3(3.3, 2.22, 3.2)], 0.025, METAL_DARK, 8)
	for x: float in [2.7, 3.1, 3.55]:
		m.rbox(_at(Vector3(x, 2.22, 3.2)), Vector3(0.05, 0.1, 0.1), 0.01, METAL_BAND, 1)
	_flood(k, Vector3(-3.6, 3.95, 3.1), z_axis)
	_flood(k, Vector3(3.6, 4.6, 3.1), z_axis)
	_flood(k, Vector3(1.3, 3.3, 3.1), z_axis, 35.0)
	_flood(k, Vector3(-1.3, 3.3, 3.1), z_axis, 35.0)

	# ---- Chimeneas con franjas, escalerillas, plataformas, pasarela y humo.
	var root := Node3D.new()
	root.name = "Fabrica"
	var plat_y := 8.0
	for i in 2:
		var x := -1.2 + i * 2.2
		var cb := Vector3(x, 4.3, -1.2)
		_chimney(k, cb, 5.85, 0.72, 0.5, [1.9, 4.3, 5.6])
		var pr := lerpf(0.72, 0.5, (plat_y - 4.3) / 5.85)
		var other := 1.0 if i == 0 else -1.0
		# Plataforma anular de rejilla con cartelas.
		m.lathe(_at(Vector3(x, plat_y, -1.2)), [Vector2(pr, -0.07), Vector2(1.06, -0.07), Vector2(1.06, 0.0), Vector2(pr, 0.0)], METAL_BAND, 32)
		m.ring(_at(Vector3(x, plat_y - 0.03, -1.2)), 1.06, 0.03, PAINT, 32, 6)
		for j in 12:
			var a := TAU * (j + 0.5) / 12.0
			var d := Vector3(cos(a), 0, sin(a))
			m.rbox(Transform3D(Basis(d, UP, d.cross(UP)), Vector3(x, plat_y - 0.03, -1.2) + d * 0.83), Vector3(0.44, 0.015, 0.03), 0.004, BOLT, 1)
		for j in 8:
			var a := TAU * (j + 0.5) / 8.0
			var d := Vector3(cos(a), 0, sin(a))
			m.tube(Vector3(x, plat_y - 0.07, -1.2) + d * 1.0, Vector3(x, plat_y - 0.75, -1.2) + d * (pr + 0.06), 0.025, METAL_DARK, 6)
		# Barandilla (abierta hacia la pasarela).
		var seg := 14
		for j in seg:
			var a0 := TAU * j / seg
			var a1 := TAU * (j + 1) / seg
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var c0 := Vector3(x, plat_y, -1.2)
			if (d0 + d1).normalized().x * other > 0.9:
				continue
			m.tube(c0 + d0 * 1.02, c0 + d0 * 1.02 + UP * 1.0, 0.022, PAINT, 6)
			m.tube(c0 + d1 * 1.02, c0 + d1 * 1.02 + UP * 1.0, 0.022, PAINT, 6)
			m.tube(c0 + d0 * 1.02 + UP * 1.0, c0 + d1 * 1.02 + UP * 1.0, 0.026, PAINT, 8)
			m.tube(c0 + d0 * 1.02 + UP * 0.52, c0 + d1 * 1.02 + UP * 0.52, 0.018, PAINT, 6)
			m.ball(c0 + d0 * 1.02 + UP * 1.0, 0.03, PAINT, 8)
			m.ball(c0 + d1 * 1.02 + UP * 1.0, 0.03, PAINT, 8)
		# Escalerilla con jaula desde la cubierta.
		var lb := Vector3(x, _roof_y(x) + 0.02, -1.2 + 0.6)
		_ladder(m, lb, plat_y + 1.1 - lb.y, z_axis, 0.9, METAL_DARK, plat_y - lb.y - 0.15)
		# Vientos.
		for a: float in [0.6, 2.2, 3.9, 5.4]:
			var d := Vector3(cos(a), 0, sin(a))
			var foot := Vector3(x, 0, -1.2) + d * 1.9
			foot.y = _roof_y(foot.x) + 0.02
			m.tube(Vector3(x, 9.4, -1.2) + d * 0.54, foot, 0.012, BOLT, 5)
			m.rbox(roof * _at(roof.affine_inverse() * foot + Vector3(0, 0.03, 0)), Vector3(0.14, 0.06, 0.14), 0.012, METAL_BAND, 1)
		# Luz de balizamiento.
		k.luz(RED_LED, 3.0).ball(Vector3(x, 10.62, -1.2 - 0.66), 0.07, RED_LED, 10)
		m.pipe([Vector3(x, 10.0, -1.2 - 0.52), Vector3(x, 10.0, -1.2 - 0.66), Vector3(x, 10.57, -1.2 - 0.66)], 0.02, BOLT, 6)
		m.tube(Vector3(x, 10.5, -1.2 - 0.66), Vector3(x, 10.56, -1.2 - 0.66), 0.045, METAL_BAND, 8)
		# Costuras verticales por virola.
		for j in 13:
			for q in 4:
				var ya := 5.85 * (j + 0.08) / 13.0
				var yb := 5.85 * (j + 0.92) / 13.0
				var aa := TAU * (q + 0.5 * (j % 2)) / 4.0 + 0.5
				var dq := Vector3(cos(aa), 0, sin(aa))
				m.tube(cb + dq * (lerpf(0.72, 0.5, ya / 5.85) + 0.004) + UP * ya, cb + dq * (lerpf(0.72, 0.5, yb / 5.85) + 0.004) + UP * yb, 0.012, METAL_BAND, 5)
		var s := smoke(4.0 + i)
		s.position = Vector3(x, 10.2, -1.2)
		root.add_child(s)
	# Pasarela entre las dos chimeneas.
	m.rbox(_at(Vector3(-0.1, plat_y - 0.035, -1.2)), Vector3(1.3, 0.07, 0.72), 0.012, METAL_BAND)
	for i in 9:
		m.rbox(_at(Vector3(-0.66 + i * 0.14, plat_y + 0.004, -1.2)), Vector3(0.03, 0.012, 0.66), 0.003, BOLT, 1)
	for sz: float in [-1.0, 1.0]:
		_railing(m, [Vector3(-0.75, plat_y, -1.2 + sz * 0.36), Vector3(0.55, plat_y, -1.2 + sz * 0.36)], 1.0)
		m.rbox(_at(Vector3(-0.1, plat_y + 0.06, -1.2 + sz * 0.36)), Vector3(1.3, 0.12, 0.02), 0.005, PAINT, 1)

	# ---- Equipo de cubierta: climatizador y conducto que baja por la pared derecha.
	var hv := roof * _at(Vector3(3.0, 0, -1.45))
	m.rbox(hv * _at(Vector3(0, 0.06, 0)), Vector3(1.5, 0.12, 1.5), 0.02, METAL_BAND)
	m.rbox(hv * _at(Vector3(0, 0.55, 0)), Vector3(1.36, 0.86, 1.36), 0.05, m.vary(METAL, 0.02), 3)
	_louvre(m, hv * Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)), Vector3(0, 0.55, 0.68)), 1.0, 0.55, 9)
	_louvre(m, hv * Transform3D(Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)), Vector3(0, 0.55, -0.68)), 1.0, 0.55, 9)
	m.lathe(hv * _at(Vector3(0, 0.98, 0)), [Vector2(0.5, 0), Vector2(0.5, 0.14), Vector2(0.44, 0.14), Vector2(0.44, 0.03), Vector2(0, 0.03)], METAL_DARK, 28)
	for i in 6:
		m.rbox(hv * _at(Vector3(0, 1.07, 0), Vector3(0, i * 60.0, 0)) * _at(Vector3(0.22, 0, 0), Vector3(24, 0, 0)), Vector3(0.4, 0.012, 0.14), 0.005, METAL_BAND, 1)
	m.ball(hv * Vector3(0, 1.07, 0), 0.08, BOLT, 10)
	for r: float in [0.16, 0.3, 0.44]:
		m.ring(hv * _at(Vector3(0, 1.13, 0)), r, 0.009, BOLT, 28, 4)
	for i in 8:
		var a := TAU * i / 8.0
		m.tube(hv * Vector3(0, 1.13, 0), hv * Vector3(cos(a) * 0.5, 1.13, sin(a) * 0.5), 0.008, BOLT, 4)
	_rivets(m, hv * Vector3(-0.64, 0.95, 0.685), hv * Vector3(0.64, 0.95, 0.685), 12, 0.016)
	_rivets(m, hv * Vector3(-0.64, 0.15, 0.685), hv * Vector3(0.64, 0.15, 0.685), 12, 0.016)
	# Conducto rectangular por tramos.
	var duct := [Vector3(3.55, 5.72, -0.2), Vector3(4.42, 5.72, -0.2), Vector3(4.42, 2.5, -0.2)]
	m.rbox(_at(Vector3(3.5, 5.72, -0.5)), Vector3(0.5, 0.42, 0.9), 0.02, METAL)
	for i in duct.size() - 1:
		var da: Vector3 = duct[i]
		var db: Vector3 = duct[i + 1]
		var dl := da.distance_to(db)
		var dx := MeshKit.along(da, db)
		var nseg := maxi(int(dl / 0.6), 1)
		for j in nseg:
			m.rbox(dx * _at(Vector3(0, (j + 0.5) * dl / nseg, 0)), Vector3(0.42, dl / nseg - 0.01, 0.52), 0.015, m.vary(METAL, 0.025))
		for j in nseg + 1:
			m.rbox(dx * _at(Vector3(0, j * dl / nseg, 0)), Vector3(0.5, 0.045, 0.6), 0.01, METAL_DARK, 1)
	m.rbox(_at(Vector3(4.42, 5.72, -0.2)), Vector3(0.46, 0.46, 0.56), 0.03, METAL)
	m.rbox(_at(Vector3(4.3, 2.4, -0.2)), Vector3(0.7, 0.5, 0.7), 0.03, METAL_DARK)
	_louvre(m, ModelKit.wall_xf(Vector3(4.65, 2.4, -0.2), Vector3(1, 0, 0)), 0.5, 0.32, 6, METAL_BAND)
	for y: float in [3.3, 4.5]:
		m.rbox(_at(Vector3(4.25, y, -0.2)), Vector3(0.3, 0.06, 0.7), 0.012, METAL_BAND, 1)
	# Rejillas de ventilación en cubierta.
	for z: float in [-2.4, -0.2]:
		var vx := roof * _at(Vector3(-3.1, 0, z))
		m.lathe(vx, [Vector2(0.2, 0.0), Vector2(0.2, 0.3), Vector2(0.34, 0.36), Vector2(0.3, 0.5), Vector2(0.0, 0.58)], METAL, 20)
		m.ring(vx * _at(Vector3(0, 0.3, 0)), 0.21, 0.02, METAL_BAND, 20, 5)

	# ---- Anexo izquierdo con tejado en diente de sierra.
	m.rbox(_at(Vector3(-6.0, 1.5, 0.3)), Vector3(3.94, 3.0, 4.94), 0.02, back, 1)
	var flat3 := func(_x: float) -> float: return 3.0
	_corrugated(m, Vector3(-6.0, 0, 2.8), z_axis, 4.0, 0.3, flat3, METAL.darkened(0.05))
	_corrugated(m, Vector3(-6.0, 0, -2.2), Vector3(0, 0, -1), 4.0, 0.3, flat3, METAL.darkened(0.05))
	_corrugated(m, Vector3(-8.0, 0, 0.3), Vector3(-1, 0, 0), 5.0, 0.3, flat3, METAL.darkened(0.05))
	for z: float in [-2.2, 2.8]:
		m.rbox(_at(Vector3(-8.0, 1.52, z)), Vector3(0.26, 3.04, 0.26), 0.04, METAL_DARK)
		_rivets(m, Vector3(-8.0, 0.4, z + signf(z) * 0.14), Vector3(-8.0, 2.9, z + signf(z) * 0.14), 13)
		m.rbox(_at(Vector3(-6.0, 0.16, z + signf(z) * 0.06)), Vector3(4.1, 0.32, 0.1), 0.02, METAL_BAND)
		m.rbox(_at(Vector3(-6.0, 3.0, z + signf(z) * 0.07)), Vector3(4.1, 0.16, 0.08), 0.02, METAL_DARK)
		_rivets(m, Vector3(-7.9, 3.0, z + signf(z) * 0.115), Vector3(-4.1, 3.0, z + signf(z) * 0.115), 22)
		_rivets(m, Vector3(-7.9, 0.24, z + signf(z) * 0.115), Vector3(-4.1, 0.24, z + signf(z) * 0.115), 16, 0.02, METAL_DARK)
	m.rbox(_at(Vector3(-8.06, 0.16, 0.3)), Vector3(0.1, 0.32, 5.1), 0.02, METAL_BAND)
	m.rbox(_at(Vector3(-8.07, 3.0, 0.3)), Vector3(0.08, 0.16, 5.1), 0.02, METAL_DARK)
	_rivets(m, Vector3(-8.115, 3.0, -2.1), Vector3(-8.115, 3.0, 2.7), 26)
	for i in 2:
		var x0 := -8.0 + i * 2.0
		var sa := Vector3(x0 + 0.06, 4.1, 0.3)
		var sb := Vector3(x0 + 2.0, 3.0, 0.3)
		var sd := (sb - sa).normalized()
		var sn := sd.cross(z_axis) * -1.0
		if sn.y < 0.0:
			sn = -sn
		var sx := Transform3D(Basis(sd, sn, sd.cross(sn)), (sa + sb) * 0.5)
		var slen := sa.distance_to(sb)
		m.rbox(sx * _at(Vector3(0, -0.04, 0)), Vector3(slen + 0.1, 0.1, 5.16), 0.02, METAL_DARK.darkened(0.15), 1)
		for j in 13:
			var zz := -2.58 + j * 0.43
			m.rbox(sx * _at(Vector3(0, 0.035, zz)), Vector3(slen + 0.1, 0.06, 0.04), 0.012, METAL_BAND, 1)
			if j < 12:
				m.rbox(sx * _at(Vector3(0, 0.014, zz + 0.215)), Vector3(slen + 0.06, 0.02, 0.38), 0.006, m.vary(METAL_DARK, 0.03), 1)
			_rivets(m, sx * Vector3(-slen * 0.48, 0.07, zz), sx * Vector3(slen * 0.48, 0.07, zz), 7, 0.015)
		# Cara vertical acristalada (luz del norte).
		m.rbox(_at(Vector3(x0 + 0.05, 3.55, 0.3)), Vector3(0.12, 1.1, 5.1), 0.02, METAL_BAND)
		for j in 6:
			k.luz(WARM, 1.5).rbox(_at(Vector3(x0 - 0.015, 3.57, -1.8 + j * 0.84)), Vector3(0.02, 0.74, 0.72), 0.005, WARM, 1)
			m.rbox(_at(Vector3(x0 - 0.02, 3.57, -1.8 + j * 0.84)), Vector3(0.035, 0.74, 0.03), 0.008, METAL_BAND, 1)
			m.rbox(_at(Vector3(x0 - 0.02, 3.57, -1.8 + j * 0.84)), Vector3(0.035, 0.03, 0.72), 0.008, METAL_BAND, 1)
		_rivets(m, Vector3(x0 - 0.012, 4.03, -2.2), Vector3(x0 - 0.012, 4.03, 2.8), 26, 0.016)
		_rivets(m, Vector3(x0 - 0.012, 3.1, -2.2), Vector3(x0 - 0.012, 3.1, 2.8), 26, 0.016)
		# Testeros triangulares.
		for z: float in [-2.24, 2.84]:
			var inside := Vector3(x0 + 0.7, 3.4, 0.3)
			m.flat(Vector3(x0, 3.0, z), Vector3(x0, 4.08, z), Vector3(x0 + 2.0, 3.0, z), inside, METAL.darkened(0.08))
			var es := signf(z - 0.3)
			m.rbox(Transform3D(Basis(sd, sn, sd.cross(sn)), (sa + sb) * 0.5 + Vector3(0, -0.06, z - 0.3 + es * 0.02)), Vector3(slen + 0.12, 0.16, 0.06), 0.015, METAL_BAND, 1)
	for i in 2:
		_window(k, ModelKit.wall_xf(Vector3(-6.9 + i * 1.8, 1.9, 2.87), z_axis), 1.1, 0.6, 3)
	_window(k, ModelKit.wall_xf(Vector3(-8.07, 1.9, -0.9), Vector3(-1, 0, 0)), 1.1, 0.6, 3)
	_window(k, ModelKit.wall_xf(Vector3(-8.07, 1.9, 1.5), Vector3(-1, 0, 0)), 1.1, 0.6, 3)
	_flood(k, Vector3(-6.0, 2.75, 2.9), z_axis, 35.0)
	_cabinet(k, ModelKit.wall_xf(Vector3(-6.0, 1.0, 2.88), z_axis), 0.55, 0.9, 0.22)
	m.pipe([Vector3(-6.0, 1.45, 3.0), Vector3(-6.0, 1.52, 3.0), Vector3(-6.0, 1.52, 2.9)], 0.025, METAL_DARK, 8)
	# Chimenea pequeña del anexo.
	var st := Vector3(-7.2, 3.4, -1.4)
	m.lathe(_at(st), [Vector2(0.45, 0.0), Vector2(0.36, 2.3), Vector2(0.4, 2.32), Vector2(0.4, 2.42), Vector2(0.3, 2.42), Vector2(0.3, 1.9), Vector2(0, 1.9)], METAL_DARK, 24, false,
		[METAL_DARK, METAL_BAND, METAL_BAND, METAL_BAND, BLACK, BLACK])
	m.lathe(_at(st), [Vector2(0.62, 0.2), Vector2(0.62, 0.45), Vector2(0.46, 0.7), Vector2(0.4, 0.7)], METAL_BAND, 24)
	for y: float in [1.0, 1.6]:
		m.ring(_at(st + UP * y), lerpf(0.45, 0.36, y / 2.3) + 0.004, 0.016, METAL_BAND, 24, 5)
	m.lathe(_at(st + UP * 2.6), [Vector2(0.5, 0.0), Vector2(0.0, 0.25)], METAL_BAND, 24)
	for i in 4:
		var a := TAU * i / 4.0 + 0.4
		m.tube(st + Vector3(cos(a) * 0.34, 2.4, sin(a) * 0.34), st + Vector3(cos(a) * 0.4, 2.62, sin(a) * 0.4), 0.015, BOLT, 5)

	# ---- Tuberías con bridas, válvulas y soportes (lado derecho).
	_fpipe(m, [Vector3(4.02, 3.2, 1.5), Vector3(6.5, 3.2, 1.5), Vector3(6.5, 0.62, 1.5)], 0.175, PIPE)
	m.rbox(_at(Vector3(4.1, 3.2, 1.5)), Vector3(0.08, 0.6, 0.6), 0.02, METAL_BAND)
	_valve(m, Vector3(5.2, 3.2, 1.5), Vector3(1, 0, 0), 0.175)
	_support(m, Vector3(5.85, 3.2, 1.5), Vector3(1, 0, 0), 0.175)
	# Bomba al pie de la bajante.
	mt.rbox(_at(Vector3(6.5, 0.07, 1.3)), Vector3(1.0, 0.14, 1.5), 0.02, CONCRETE)
	m.lathe(_at(Vector3(6.5, 0.14, 1.5)), [Vector2(0.0, 0.0), Vector2(0.34, 0.0), Vector2(0.38, 0.06), Vector2(0.38, 0.4), Vector2(0.24, 0.5), Vector2(0.2, 0.5)], METAL_DARK, 24)
	m.tube(Vector3(6.5, 0.4, 1.3), Vector3(6.5, 0.4, 0.62), 0.22, Color(0.3, 0.45, 0.55), 20, 0.03)
	for i in 7:
		m.ring(MeshKit.along(Vector3(6.5, 0.4, 1.12 - i * 0.07), Vector3(6.5, 0.4, 0.0)), 0.225, 0.014, Color(0.26, 0.4, 0.5), 20, 4)
	m.rbox(_at(Vector3(6.5, 0.66, 0.9)), Vector3(0.2, 0.12, 0.26), 0.02, METAL_BAND)
	_rivets(m, Vector3(6.05, 0.14, 0.62), Vector3(6.95, 0.14, 0.62), 5, 0.025)
	_rivets(m, Vector3(6.05, 0.14, 1.98), Vector3(6.95, 0.14, 1.98), 5, 0.025)
	_fpipe(m, [Vector3(4.02, 1.2, -1.5), Vector3(7.0, 1.2, -1.5), Vector3(7.0, 0.05, -1.5)], 0.15, PIPE)
	m.rbox(_at(Vector3(4.1, 1.2, -1.5)), Vector3(0.08, 0.52, 0.52), 0.02, METAL_BAND)
	_valve(m, Vector3(5.35, 1.2, -1.5), Vector3(1, 0, 0), 0.15, UP, PAINT)
	_support(m, Vector3(4.75, 1.2, -1.5), Vector3(1, 0, 0), 0.15)
	_support(m, Vector3(6.3, 1.2, -1.5), Vector3(1, 0, 0), 0.15)
	m.tube(Vector3(7.0, 0.0, -1.5), Vector3(7.0, 0.07, -1.5), 0.3, METAL_BAND, 18, 0.015)
	# Manómetro.
	m.tube(Vector3(5.9, 1.2, -1.5), Vector3(5.9, 1.55, -1.5), 0.02, METAL_DARK, 6)
	m.tube(Vector3(5.9, 1.62, -1.55), Vector3(5.9, 1.62, -1.45), 0.1, METAL_BAND, 16, 0.01)
	mt.tube(Vector3(5.9, 1.62, -1.45), Vector3(5.9, 1.62, -1.442), 0.085, Color(0.92, 0.92, 0.88), 16)
	m.rbox(_at(Vector3(5.9, 1.64, -1.438), Vector3(0, 0, 35)), Vector3(0.012, 0.07, 0.006), 0.002, ACCENT, 1)
	# Haz de tuberías finas por la pared derecha.
	var pc := [PAINT, METAL, ACCENT.lightened(0.1)]
	for i in 3:
		var py := 1.75 + i * 0.13
		m.pipe([Vector3(4.14, 0.1, 2.75 - i * 0.12), Vector3(4.14, py, 2.75 - i * 0.12), Vector3(4.14, py, -2.7), Vector3(4.14, 0.1 + i * 0.0, -2.7)], 0.04, pc[i], 8)
	for z: float in [-2.2, -0.9, 0.5, 2.0]:
		m.rbox(_at(Vector3(4.13, 1.88, z)), Vector3(0.12, 0.48, 0.06), 0.012, METAL_BAND, 1)
	# Escalerilla de acceso a cubierta por la pared trasera.
	_ladder(m, Vector3(3.2, 0, -3.06), _roof_y(3.2) + 0.9, Vector3(0, 0, -1), 2.3)

	# ---- Patio: cajas, bidones y palé junto al anexo; transformador en la trasera.
	_crate(k, _at(Vector3(-7.3, 0, 3.55), Vector3(0, 8, 0)), 0.62)
	_crate(k, _at(Vector3(-6.62, 0, 3.5), Vector3(0, -6, 0)), 0.5)
	_crate(k, _at(Vector3(-7.26, 0.62, 3.55), Vector3(0, 24, 0)), 0.45)
	_crate(k, _at(Vector3(-4.75, 0.14, 3.75), Vector3(0, 3, 0)), 0.5, true)
	for i in 5:
		mt.rbox(_at(Vector3(-5.1 + i * 0.18, 0.11, 3.7)), Vector3(0.14, 0.03, 0.9), 0.008, mt.vary(BaseModels.WOOD_LIGHT, 0.05), 1)
	for z: float in [3.32, 3.7, 4.08]:
		mt.rbox(_at(Vector3(-4.74, 0.05, z)), Vector3(0.9, 0.09, 0.1), 0.01, BaseModels.WOOD_LIGHT.darkened(0.15), 1)
	var drums := [[Vector3(-5.75, 0, 3.4), Color(0.25, 0.42, 0.6)], [Vector3(-5.72, 0, 3.98), ACCENT], [Vector3(-6.2, 0, 3.75), PAINT.darkened(0.1)]]
	for dr in drums:
		var dp: Vector3 = dr[0]
		var dc: Color = dr[1]
		m.lathe(_at(dp), [Vector2(0, 0), Vector2(0.26, 0), Vector2(0.28, 0.02), Vector2(0.28, 0.27), Vector2(0.295, 0.29), Vector2(0.28, 0.31), Vector2(0.28, 0.56), Vector2(0.295, 0.58), Vector2(0.28, 0.6),
			Vector2(0.28, 0.85), Vector2(0.29, 0.87), Vector2(0.27, 0.88), Vector2(0.27, 0.85), Vector2(0, 0.85)], dc, 22)
		m.tube(dp + Vector3(0.14, 0.85, 0.05), dp + Vector3(0.14, 0.875, 0.05), 0.04, METAL_BAND, 8)
		m.tube(dp + Vector3(-0.15, 0.85, -0.08), dp + Vector3(-0.15, 0.868, -0.08), 0.02, METAL_BAND, 6)
	# Transformador con aletas y aisladores.
	var tx := _at(Vector3(-6.0, 0, -3.1))
	mt.rbox(tx * _at(Vector3(0, 0.06, 0)), Vector3(1.7, 0.12, 1.2), 0.02, CONCRETE)
	m.rbox(tx * _at(Vector3(0, 0.72, 0)), Vector3(1.1, 1.2, 0.7), 0.05, Color(0.42, 0.5, 0.46), 3)
	for sx: float in [-1.0, 1.0]:
		for i in 9:
			m.rbox(tx * _at(Vector3(sx * 0.66, 0.7, -0.28 + i * 0.07)), Vector3(0.2, 0.95, 0.025), 0.008, Color(0.36, 0.44, 0.4), 1)
	for i in 14:
		m.rbox(tx * _at(Vector3(-0.455 + i * 0.07, 0.7, -0.42)), Vector3(0.025, 0.95, 0.14), 0.008, Color(0.36, 0.44, 0.4), 1)
	for i in 3:
		var ip := tx * Vector3(-0.32 + i * 0.32, 1.32, 0.05)
		m.lathe(_at(ip), [Vector2(0.07, 0.0), Vector2(0.07, 0.04), Vector2(0.04, 0.06), Vector2(0.075, 0.1), Vector2(0.04, 0.13), Vector2(0.075, 0.17), Vector2(0.04, 0.2), Vector2(0.07, 0.24), Vector2(0.03, 0.27), Vector2(0.03, 0.36), Vector2(0, 0.36)],
			Color(0.55, 0.3, 0.22), 12)
		m.pipe([ip + UP * 0.36, ip + Vector3(0, 0.7, 0.2), Vector3(ip.x, 2.3, -2.25)], 0.012, BLACK, 5)
		m.ball(Vector3(ip.x, 2.3, -2.25), 0.04, METAL_BAND, 8)
	m.rbox(tx * _at(Vector3(0, 0.75, 0.36)), Vector3(0.5, 0.6, 0.06), 0.015, Color(0.62, 0.65, 0.66))
	m.rbox(tx * _at(Vector3(0, 0.95, 0.395)), Vector3(0.2, 0.2, 0.01), 0.004, PAINT, 1)
	k.luz(GREEN_LED, 2.5).ball(tx * Vector3(0.18, 0.55, 0.395), 0.022, GREEN_LED, 8)
	_rivets(m, tx * Vector3(-0.5, 1.28, 0.355), tx * Vector3(0.5, 1.28, 0.355), 10, 0.016)
	_rivets(m, tx * Vector3(-0.5, 0.18, 0.355), tx * Vector3(0.5, 0.18, 0.355), 10, 0.016)

	# ---- Rótulo de la nave y números.
	m.rbox(_at(Vector3(-2.6, 3.95, 3.09)), Vector3(1.5, 0.5, 0.05), 0.015, METAL_BAND)
	for i in 3:
		k.luz(GLOW, 1.6).rbox(_at(Vector3(-3.05 + i * 0.45, 3.95, 3.12)), Vector3(0.3, 0.3, 0.012), 0.004, GLOW, 1)
	_rivets(m, Vector3(-3.3, 4.15, 3.118), Vector3(-1.9, 4.15, 3.118), 8, 0.014)
	_rivets(m, Vector3(-3.3, 3.75, 3.118), Vector3(-1.9, 3.75, 3.118), 8, 0.014)
	return k.build("Fabrica", root)


# ================================================================ DEPÓSITO

## Depósito cilíndrico con virolas, escalera, barandilla, válvulas e indicador luminoso.
static func tank(height := 4.0) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var R := 1.5
	var y0 := 0.5
	var top := height + 0.3
	var head := 1.2
	# Losa, faldón y patas con cartelas.
	k.mate.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(1.78, 0), Vector2(1.78, 0.1), Vector2(1.72, 0.15), Vector2(0, 0.15)], CONCRETE, 40)
	m.lathe(Transform3D.IDENTITY, [Vector2(1.62, 0.15), Vector2(1.62, 0.2), Vector2(1.56, 0.26), Vector2(1.56, 0.44), Vector2(1.6, 0.5), Vector2(1.5, 0.52)], METAL_BAND, 48)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		var lx := ModelKit.wall_xf(d * 1.55, d)
		m.rbox(lx * _at(Vector3(0, 0.42, 0.08)), Vector3(0.1, 0.56, 0.2), 0.02, METAL_DARK)
		m.rbox(lx * _at(Vector3(0, 0.66, 0.02), Vector3(-24, 0, 0)), Vector3(0.1, 0.34, 0.12), 0.02, METAL_DARK)
		m.rbox(lx * _at(Vector3(0, 0.175, 0.06)), Vector3(0.36, 0.05, 0.3), 0.012, METAL_DARK, 1)
		if MeshKit.fine():
			for s: float in [-1.0, 1.0]:
				m.tube(lx * Vector3(s * 0.13, 0.19, 0.12), lx * Vector3(s * 0.13, 0.25, 0.12), 0.025, BOLT, 6)
	if MeshKit.fine():
		for i in 48:
			var a := TAU * i / 48.0
			m.ball(Vector3(cos(a) * 1.565, 0.35, sin(a) * 1.565), 0.022, METAL_DARK, 6)
	# Virolas.
	var nc := maxi(int(round((top - y0) / 0.85)), 2)
	var ch := (top - y0) / nc
	var prof := []
	var cols := []
	for i in nc:
		var ya := y0 + i * ch
		var c := m.vary(METAL, 0.025)
		if 0.75 * height >= ya and 0.75 * height < ya + ch:
			c = METAL_DARK
		prof.append_array([Vector2(R, ya), Vector2(R + 0.014, ya + 0.04), Vector2(R + 0.014, ya + ch - 0.04)])
		cols.append_array([c, c, c])
	prof.append(Vector2(R, top))
	m.lathe(Transform3D.IDENTITY, prof, METAL, 56, false, cols)
	for i in nc + 1:
		var y := y0 + i * ch
		m.ring(_at(Vector3(0, y, 0)), R + 0.002, 0.022, METAL_BAND, 56, 6)
		if MeshKit.fine() and i > 0:
			for j in 56:
				var a := TAU * (j + 0.5 * (i % 2)) / 56.0
				var d := Vector3(cos(a), 0, sin(a)) * (R + 0.014)
				m.ball(d + UP * (y - 0.09), 0.02, BOLT, 6)
				if i < nc:
					m.ball(d + UP * (y + 0.09), 0.02, BOLT, 6)
	# Soldaduras verticales alternadas.
	for i in nc:
		for j in 6:
			var a := TAU * (j + 0.5 * (i % 2)) / 6.0 + 0.35
			var d := Vector3(cos(a), 0, sin(a))
			m.rbox(ModelKit.wall_xf(d * (R + 0.012) + UP * (y0 + (i + 0.5) * ch), d), Vector3(0.035, ch - 0.07, 0.02), 0.008, METAL_BAND, 1)
	# Cabeza abombada.
	var hp := []
	for i in 11:
		var a := PI * 0.5 * i / 10.0
		hp.append(Vector2(R * cos(a), top + head * sin(a)))
	m.lathe(Transform3D.IDENTITY, hp, METAL.lightened(0.03), 56, true)
	for i in 12:
		var a := TAU * i / 12.0
		var pts := []
		for j in 7:
			var b := PI * 0.5 * (j * 0.9 / 6.0)
			pts.append(Vector3(cos(a) * (R + 0.004) * cos(b), top + (head + 0.004) * sin(b), sin(a) * (R + 0.004) * cos(b)))
		for j in 6:
			m.tube(pts[j], pts[j + 1], 0.012, METAL_BAND, 5)
	# Boca de hombre, venteo y baliza.
	var ty := top + head
	m.lathe(_at(Vector3(0.45, ty - 0.16, -0.2)), [Vector2(0.3, 0.0), Vector2(0.3, 0.2), Vector2(0.36, 0.2), Vector2(0.36, 0.26), Vector2(0.1, 0.3), Vector2(0, 0.3)], METAL_DARK, 24)
	if MeshKit.fine():
		for i in 12:
			var a := TAU * i / 12.0
			m.tube(Vector3(0.45 + cos(a) * 0.33, ty + 0.08, -0.2 + sin(a) * 0.33), Vector3(0.45 + cos(a) * 0.33, ty + 0.125, -0.2 + sin(a) * 0.33), 0.018, BOLT, 6)
	m.pipe([Vector3(0.36, ty + 0.13, -0.2), Vector3(0.36, ty + 0.2, -0.2), Vector3(0.54, ty + 0.2, -0.2), Vector3(0.54, ty + 0.13, -0.2)], 0.014, METAL, 6)
	m.tube(Vector3(-0.2, ty - 0.05, 0.1), Vector3(-0.2, ty + 0.6, 0.1), 0.25, METAL_DARK, 20, 0.03)
	m.ring(_at(Vector3(-0.2, ty + 0.12, 0.1)), 0.255, 0.025, METAL_BAND, 20, 6)
	m.lathe(_at(Vector3(-0.2, ty + 0.66, 0.1)), [Vector2(0.36, 0.0), Vector2(0.0, 0.16)], METAL_BAND, 20)
	for i in 4:
		var a := TAU * i / 4.0
		m.tube(Vector3(-0.2 + cos(a) * 0.22, ty + 0.58, 0.1 + sin(a) * 0.22), Vector3(-0.2 + cos(a) * 0.26, ty + 0.68, 0.1 + sin(a) * 0.26), 0.014, BOLT, 5)
	m.tube(Vector3(-0.3, ty - 0.1, -0.7), Vector3(-0.3, ty + 0.4, -0.7), 0.02, BOLT, 6)
	k.luz(RED_LED, 3.0).ball(Vector3(-0.3, ty + 0.45, -0.7), 0.07, RED_LED, 10)
	# Barandilla superior.
	var rr := 1.22
	var ry := top + head * sqrt(1.0 - pow(rr / R, 2.0))
	m.ring(_at(Vector3(0, ry + 1.0, 0)), rr, 0.026, PAINT, 44, 6)
	m.ring(_at(Vector3(0, ry + 0.55, 0)), rr, 0.018, PAINT, 44, 5)
	m.ring(_at(Vector3(0, ry + 0.1, 0)), rr, 0.03, PAINT.darkened(0.15), 44, 5)
	for i in 14:
		var a := TAU * i / 14.0
		m.tube(Vector3(cos(a) * rr, ry - 0.04, sin(a) * rr), Vector3(cos(a) * rr, ry + 1.0, sin(a) * rr), 0.022, PAINT, 6)
	# Escalera con jaula.
	var ld := Vector3(-0.72, 0, 0.69).normalized()
	_ladder(m, ld * (R + 0.02) + UP * 0.15, top + 0.25, ld, 2.2)
	var lside := UP.cross(ld)
	for s: float in [-1.0, 1.0]:
		var lp := ld * (R + 0.18) + lside * s * 0.22
		m.pipe([lp + UP * (top + 0.38), lp + UP * (top + 1.25), ld * rr + lside * s * 0.22 + UP * (ry + 1.0)], 0.026, PAINT, 8)
	# Indicador luminoso de nivel (frente +Z).
	var gh := height * 0.5
	var gy := height * 0.4
	var gx := ModelKit.wall_xf(Vector3(0, gy, R - 0.01), Vector3(0, 0, 1))
	m.rbox(gx * _at(Vector3(0, 0, 0.05)), Vector3(0.62, gh + 0.3, 0.12), 0.03, METAL_BAND)
	k.luz(GLOW, 2.2).rbox(gx * _at(Vector3(0, 0, 0.115)), Vector3(0.3, gh, 0.03), 0.01, GLOW, 1)
	var nt := int(gh / 0.1)
	for i in nt + 1:
		var yy := -gh * 0.5 + i * gh / nt
		var long := i % 5 == 0
		for s: float in [-1.0, 1.0]:
			m.rbox(gx * _at(Vector3(s * (0.2 + (0.035 if long else 0.02)), yy, 0.113)), Vector3(0.07 if long else 0.04, 0.012, 0.012), 0.003, METAL, 1)
	for i in 4:
		m.rbox(gx * _at(Vector3(0, -gh * 0.5 + (i + 1) * gh / 5.0, 0.135)), Vector3(0.34, 0.03, 0.02), 0.006, METAL_DARK, 1)
	for s: float in [-1.0, 1.0]:
		m.tube(gx * Vector3(0, s * (gh * 0.5 + 0.08), 0.0), gx * Vector3(0, s * (gh * 0.5 + 0.08), 0.2), 0.05, METAL_DARK, 10, 0.01)
		_rivets(m, gx * Vector3(s * 0.28, -gh * 0.5 - 0.1, 0.11), gx * Vector3(s * 0.28, gh * 0.5 + 0.1, 0.11), int(gh / 0.18), 0.016, METAL)
	# Manómetro sobre el indicador.
	var mg := gx * Vector3(0, gh * 0.5 + 0.42, 0.02)
	m.tube(mg, mg + Vector3(0, 0, 0.1), 0.16, METAL_BAND, 20, 0.015)
	k.mate.tube(mg + Vector3(0, 0, 0.1), mg + Vector3(0, 0, 0.108), 0.135, Color(0.93, 0.93, 0.88), 20)
	m.rbox(_at(mg + Vector3(0.02, 0.03, 0.112), Vector3(0, 0, -40)), Vector3(0.016, 0.12, 0.006), 0.002, ACCENT, 1)
	m.ball(mg + Vector3(0, 0, 0.112), 0.02, BOLT, 8)
	# Salida inferior con válvula.
	var va := deg_to_rad(-20.0)
	var vd := Vector3(cos(va), 0, sin(va))
	_fpipe(m, [vd * (R - 0.05) + UP * 0.95, vd * (R + 0.75) + UP * 0.95, vd * (R + 0.75) + UP * 0.12], 0.11, PIPE, 14)
	_valve(m, vd * (R + 0.38) + UP * 0.95, vd, 0.11)
	m.tube(vd * (R + 0.75) + UP * 0.1, vd * (R + 0.75) + UP * 0.17, 0.22, METAL_BAND, 16, 0.01)
	# Tubería de llenado que sube hasta la cabeza.
	var fa := deg_to_rad(205.0)
	var fd := Vector3(cos(fa), 0, sin(fa))
	_fpipe(m, [fd * (R + 0.2) + UP * 0.16, fd * (R + 0.2) + UP * (top + 0.5), fd * 0.85 + UP * (top + head + 0.15), fd * 0.85 + UP * (top + head * 0.75)], 0.08, PIPE.darkened(0.1), 12)
	for i in nc:
		var y := y0 + (i + 0.5) * ch
		m.rbox(ModelKit.wall_xf(fd * (R + 0.1) + UP * y, fd), Vector3(0.26, 0.05, 0.2), 0.01, METAL_BAND, 1)
	_valve(m, fd * (R + 0.2) + UP * 1.25, UP, 0.08, fd, PAINT)
	# Placa y rombo de aviso.
	var pa := deg_to_rad(55.0)
	var pdv := Vector3(cos(pa), 0, sin(pa))
	m.rbox(ModelKit.wall_xf(pdv * (R + 0.02) + UP * 1.9, pdv), Vector3(0.5, 0.32, 0.02), 0.008, METAL_DARK, 1)
	_rivets(m, pdv * (R + 0.03) + UP * 2.03 - UP.cross(pdv) * 0.22, pdv * (R + 0.03) + UP * 2.03 + UP.cross(pdv) * 0.22, 2, 0.014, METAL)
	m.rbox(ModelKit.wall_xf(pdv * (R + 0.02) + UP * 2.6, pdv) * _at(Vector3.ZERO, Vector3(0, 0, 45)), Vector3(0.4, 0.4, 0.02), 0.008, PAINT, 1)
	m.rbox(ModelKit.wall_xf(pdv * (R + 0.03) + UP * 2.6, pdv) * _at(Vector3.ZERO, Vector3(0, 0, 45)), Vector3(0.12, 0.12, 0.02), 0.004, BLACK, 1)
	return k.build("Deposito")


# ================================================================ MÁQUINA

## Unidad pequeña (generador o compresor) con rejilla de lamas, ventilador, panel y patines.
static func machine() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var body := Color(0.7, 0.73, 0.76)
	var fz := Vector3(0, 0, 1)
	# Patines y bastidor.
	for sz: float in [-1.0, 1.0]:
		m.rbox(_at(Vector3(0, 0.07, sz * 0.68)), Vector3(2.2, 0.14, 0.2), 0.03, METAL_BAND)
		for sx: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(sx * 1.17, 0.13, sz * 0.68), Vector3(0, 0, sx * 38.0)), Vector3(0.34, 0.12, 0.2), 0.03, METAL_BAND)
			m.tube(Vector3(sx * 1.25, 0.2, sz * 0.68 - 0.12), Vector3(sx * 1.25, 0.2, sz * 0.68 + 0.12), 0.035, BOLT, 8)
		_rivets(m, Vector3(-1.0, 0.09, sz * 0.785), Vector3(1.0, 0.09, sz * 0.785), 12, 0.02, METAL_DARK)
	for x: float in [-0.8, 0.0, 0.8]:
		m.rbox(_at(Vector3(x, 0.17, 0)), Vector3(0.14, 0.1, 1.5), 0.02, METAL_DARK)
	m.rbox(_at(Vector3(0, 0.25, 0)), Vector3(2.1, 0.1, 1.7), 0.025, METAL_BAND)
	_rivets(m, Vector3(-1.0, 0.25, 0.855), Vector3(1.0, 0.25, 0.855), 16, 0.018, METAL_DARK)
	_rivets(m, Vector3(-1.0, 0.25, -0.855), Vector3(1.0, 0.25, -0.855), 16, 0.018, METAL_DARK)
	# Carcasa con paneles.
	m.rbox(_at(Vector3(0, 0.95, 0)), Vector3(2.0, 1.3, 1.6), 0.07, body, 3)
	m.rbox(_at(Vector3(0, 1.585, 0)), Vector3(1.9, 0.05, 1.5), 0.02, body.darkened(0.12))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(sx * 0.97, 0.95, sz * 0.77)), Vector3(0.1, 1.24, 0.1), 0.03, METAL_DARK)
			# Cáncamos de izado.
			m.ring(_at(Vector3(sx * 0.82, 1.68, sz * 0.62), Vector3(90, 45.0 * sx * sz, 0)), 0.06, 0.02, METAL_DARK, 12, 6)
			m.tube(Vector3(sx * 0.82, 1.6, sz * 0.62), Vector3(sx * 0.82, 1.63, sz * 0.62), 0.05, METAL_BAND, 8)
	# Frente: rejilla de lamas.
	var front := ModelKit.wall_xf(Vector3(-0.22, 0.95, 0.8), fz)
	_louvre(m, front, 1.3, 0.95, 16)
	for i in 2:
		m.rbox(front * _at(Vector3(-0.3 + i * 0.6, 0, 0.075)), Vector3(0.03, 0.98, 0.02), 0.006, METAL_BAND, 1)
	# Panel de mandos.
	var pn := ModelKit.wall_xf(Vector3(0.72, 0.98, 0.8), fz)
	m.rbox(pn * _at(Vector3(0, 0, 0.02)), Vector3(0.42, 1.05, 0.06), 0.02, METAL_BAND)
	m.rbox(pn * _at(Vector3(0, 0.42, 0.055)), Vector3(0.34, 0.24, 0.03), 0.01, BLACK, 1)
	k.luz(GLOW, 2.5).rbox(pn * _at(Vector3(0, 0.42, 0.072)), Vector3(0.3, 0.2, 0.012), 0.006, GLOW, 1)
	var leds := [GREEN_LED, GREEN_LED, WARM, RED_LED]
	for i in 4:
		var lc: Color = leds[i]
		m.tube(pn * Vector3(-0.12 + i * 0.08, 0.2, 0.04), pn * Vector3(-0.12 + i * 0.08, 0.2, 0.062), 0.028, BOLT, 10)
		k.luz(lc, 2.5).ball(pn * Vector3(-0.12 + i * 0.08, 0.2, 0.064), 0.02, lc, 8)
	for i in 3:
		for j in 2:
			m.tube(pn * Vector3(-0.1 + i * 0.1, 0.06 - j * 0.1, 0.04), pn * Vector3(-0.1 + i * 0.1, 0.06 - j * 0.1, 0.07), 0.024, METAL, 10, 0.006)
			m.rbox(pn * _at(Vector3(-0.1 + i * 0.1, 0.06 - j * 0.1, 0.075), Vector3(0, 0, 20.0 + i * 50.0 - j * 35.0)), Vector3(0.008, 0.04, 0.008), 0.002, BOLT, 1)
	m.tube(pn * Vector3(-0.08, -0.22, 0.04), pn * Vector3(-0.08, -0.22, 0.075), 0.05, PAINT, 14, 0.008)
	m.lathe(pn * _at(Vector3(-0.08, -0.22, 0.075), Vector3(90, 0, 0)), [Vector2(0.02, 0.0), Vector2(0.045, 0.012), Vector2(0.04, 0.035), Vector2(0.0, 0.045)], ACCENT, 14, true)
	m.rbox(pn * _at(Vector3(0.09, -0.22, 0.06)), Vector3(0.07, 0.11, 0.03), 0.008, BLACK, 1)
	m.rbox(pn * _at(Vector3(0.09, -0.2, 0.085), Vector3(25, 0, 0)), Vector3(0.03, 0.07, 0.02), 0.006, METAL, 1)
	m.rbox(pn * _at(Vector3(0, -0.4, 0.055)), Vector3(0.3, 0.12, 0.012), 0.004, PAINT, 1)
	for i in 5:
		m.rbox(pn * _at(Vector3(-0.12 + i * 0.06, -0.4, 0.062), Vector3(0, 0, 30)), Vector3(0.025, 0.16, 0.006), 0.002, BLACK, 1)
	_rivets(m, pn * Vector3(-0.19, 0.5, 0.05), pn * Vector3(-0.19, -0.5, 0.05), 6, 0.012, METAL)
	_rivets(m, pn * Vector3(0.19, 0.5, 0.05), pn * Vector3(0.19, -0.5, 0.05), 6, 0.012, METAL)
	# Ventilador superior con rejilla.
	var fc := Vector3(-0.3, 1.6, 0)
	m.lathe(_at(fc), [Vector2(0.5, 0.0), Vector2(0.5, 0.04), Vector2(0.44, 0.06), Vector2(0.44, 0.22), Vector2(0.47, 0.25), Vector2(0.4, 0.25), Vector2(0.38, 0.05), Vector2(0.0, 0.05)], METAL_DARK, 32,
		false, [METAL_DARK, METAL_DARK, METAL_DARK, METAL_BAND, METAL_BAND, BLACK, BLACK])
	for i in 7:
		m.rbox(_at(fc + UP * 0.13, Vector3(0, i * 360.0 / 7.0, 0)) * _at(Vector3(0.2, 0, 0), Vector3(28, 0, 0)), Vector3(0.34, 0.012, 0.15), 0.005, METAL, 1)
	m.lathe(_at(fc + UP * 0.07), [Vector2(0.09, 0.0), Vector2(0.09, 0.09), Vector2(0.05, 0.13), Vector2(0.0, 0.13)], METAL_BAND, 14)
	for r: float in [0.1, 0.2, 0.3, 0.4]:
		m.ring(_at(fc + UP * 0.255), r, 0.008, BOLT, 32, 4)
	for i in 12:
		var a := TAU * i / 12.0
		m.tube(fc + UP * 0.255, fc + Vector3(cos(a) * 0.46, 0.255, sin(a) * 0.46), 0.007, BOLT, 4)
	if MeshKit.fine():
		for i in 12:
			var a := TAU * (i + 0.5) / 12.0
			m.ball(fc + Vector3(cos(a) * 0.47, 0.045, sin(a) * 0.47), 0.016, BOLT, 6)
	# Escape con sombrerete.
	m.pipe([Vector3(0.62, 1.55, -0.42), Vector3(0.62, 2.0, -0.42), Vector3(0.74, 2.14, -0.42)], 0.07, METAL_DARK, 12)
	m.ring(_at(Vector3(0.62, 1.63, -0.42)), 0.075, 0.025, METAL_BAND, 12, 6)
	m.tube(Vector3(0.74, 2.14, -0.42), Vector3(0.82, 2.23, -0.42), 0.085, BOLT, 12, 0.01)
	for i in 5:
		m.ring(_at(Vector3(0.62, 1.72 + i * 0.05, -0.42)), 0.073, 0.008, BOLT, 12, 4)
	# Tapón de combustible y tapa de servicio.
	m.tube(Vector3(0.6, 1.6, 0.4), Vector3(0.6, 1.67, 0.4), 0.08, ACCENT, 14, 0.015)
	m.rbox(_at(Vector3(0.6, 1.68, 0.4)), Vector3(0.12, 0.02, 0.03), 0.006, BOLT, 1)
	m.rbox(_at(Vector3(0.45, 1.615, -0.05)), Vector3(0.5, 0.02, 0.36), 0.008, body.lightened(0.05), 1)
	_rivets(m, Vector3(0.24, 1.625, 0.1), Vector3(0.66, 1.625, 0.1), 4, 0.012)
	# Laterales: branquias de ventilación y puerta de servicio.
	var lf := ModelKit.wall_xf(Vector3(-1.0, 0.95, 0), Vector3(-1, 0, 0))
	m.rbox(lf * _at(Vector3(0, 0, 0.012)), Vector3(1.2, 0.95, 0.03), 0.012, body.darkened(0.06))
	for r in 3:
		for c in 9:
			m.rbox(lf * _at(Vector3(-0.48 + c * 0.12, -0.28 + r * 0.28, 0.03)), Vector3(0.06, 0.2, 0.02), 0.01, BLACK, 1)
			m.rbox(lf * _at(Vector3(-0.455 + c * 0.12, -0.28 + r * 0.28, 0.04), Vector3(0, 35, 0)), Vector3(0.06, 0.2, 0.008), 0.003, body.darkened(0.1), 1)
	_rivets(m, lf * Vector3(-0.57, 0.44, 0.03), lf * Vector3(0.57, 0.44, 0.03), 10, 0.014)
	_rivets(m, lf * Vector3(-0.57, -0.44, 0.03), lf * Vector3(0.57, -0.44, 0.03), 10, 0.014)
	var bk := ModelKit.wall_xf(Vector3(0, 0.95, -0.8), Vector3(0, 0, -1))
	for s: float in [-1.0, 1.0]:
		m.rbox(bk * _at(Vector3(s * 0.46, 0, 0.012)), Vector3(0.86, 1.05, 0.03), 0.015, m.vary(body, 0.03))
		m.rbox(bk * _at(Vector3(s * 0.46, -0.1, 0.03)), Vector3(0.6, 0.5, 0.012), 0.008, body.darkened(0.08), 1)
		m.pipe([bk * Vector3(s * 0.1, -0.08, 0.03), bk * Vector3(s * 0.1, -0.08, 0.08), bk * Vector3(s * 0.1, 0.12, 0.08), bk * Vector3(s * 0.1, 0.12, 0.03)], 0.014, BOLT, 6)
		for y: float in [-0.35, 0.35]:
			m.tube(bk * Vector3(s * 0.87, y - 0.06, 0.035), bk * Vector3(s * 0.87, y + 0.06, 0.035), 0.02, BOLT, 6)
		_rivets(m, bk * Vector3(s * 0.46 - 0.38, 0.47, 0.028), bk * Vector3(s * 0.46 + 0.38, 0.47, 0.028), 7, 0.013)
		_rivets(m, bk * Vector3(s * 0.46 - 0.38, -0.47, 0.028), bk * Vector3(s * 0.46 + 0.38, -0.47, 0.028), 7, 0.013)
	m.rbox(bk * _at(Vector3(0.46, 0.3, 0.032)), Vector3(0.3, 0.2, 0.006), 0.003, PAINT, 1)
	# Lado derecho: caja de bornes, cables y asa.
	var rt := ModelKit.wall_xf(Vector3(1.0, 0.95, 0), Vector3(1, 0, 0))
	m.rbox(rt * _at(Vector3(0, 0, 0.012)), Vector3(1.2, 0.95, 0.03), 0.012, body.darkened(0.06))
	m.rbox(rt * _at(Vector3(0.25, -0.15, 0.08)), Vector3(0.4, 0.45, 0.14), 0.025, METAL_DARK)
	m.rbox(rt * _at(Vector3(0.25, -0.15, 0.155)), Vector3(0.32, 0.37, 0.02), 0.008, METAL_BAND, 1)
	_rivets(m, rt * Vector3(0.1, 0.02, 0.165), rt * Vector3(0.4, 0.02, 0.165), 2, 0.014, METAL)
	_rivets(m, rt * Vector3(0.1, -0.32, 0.165), rt * Vector3(0.4, -0.32, 0.165), 2, 0.014, METAL)
	var cab := [BLACK, ACCENT.darkened(0.2), PAINT.darkened(0.1)]
	for i in 3:
		var cz := -0.37 + i * 0.12
		var cc: Color = cab[i]
		m.lathe(MeshKit.along(Vector3(1.03, 0.52, cz), Vector3(1.12, 0.52, cz)), [Vector2(0.05, 0.0), Vector2(0.05, 0.05), Vector2(0.035, 0.09), Vector2(0.0, 0.09)], METAL_BAND, 10)
		m.pipe([Vector3(1.08, 0.52, cz), Vector3(1.26, 0.5, cz), Vector3(1.36, 0.3, cz), Vector3(1.42, 0.06, cz - 0.02), Vector3(1.6, 0.03, cz - 0.08 - i * 0.03), Vector3(1.85 + i * 0.05, 0.03, cz - 0.22 - i * 0.08), Vector3(2.05 + i * 0.08, 0.03, cz - 0.5 - i * 0.1)], 0.028, cc, 8)
	m.pipe([rt * Vector3(-0.4, 0.1, 0.03), rt * Vector3(-0.4, 0.1, 0.1), rt * Vector3(-0.1, 0.1, 0.1), rt * Vector3(-0.1, 0.1, 0.03)], 0.018, BOLT, 8)
	_rivets(m, rt * Vector3(-0.57, 0.44, 0.03), rt * Vector3(0.57, 0.44, 0.03), 10, 0.014)
	_rivets(m, rt * Vector3(-0.57, -0.44, 0.03), rt * Vector3(0.57, -0.44, 0.03), 10, 0.014)
	# Defensa tubular en el lado de las branquias y remaches de postes y tapa.
	for sz: float in [-1.0, 1.0]:
		m.pipe([Vector3(-1.0, 0.36, sz * 0.6), Vector3(-1.14, 0.36, sz * 0.6), Vector3(-1.14, 1.5, sz * 0.6), Vector3(-1.0, 1.5, sz * 0.6)], 0.028, PAINT, 10)
	for y: float in [0.6, 1.25]:
		m.tube(Vector3(-1.14, y, -0.6), Vector3(-1.14, y, 0.6), 0.022, PAINT, 8)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_rivets(m, Vector3(sx * 0.97, 0.42, sz * 0.825), Vector3(sx * 0.97, 1.5, sz * 0.825), 10, 0.014)
			_rivets(m, Vector3(sx * 1.025, 0.42, sz * 0.77), Vector3(sx * 1.025, 1.5, sz * 0.77), 10, 0.014)
		_rivets(m, Vector3(sx * 0.9, 1.612, -0.7), Vector3(sx * 0.9, 1.612, 0.7), 14, 0.013)
	for sz: float in [-1.0, 1.0]:
		_rivets(m, Vector3(-0.85, 1.612, sz * 0.7), Vector3(0.85, 1.612, sz * 0.7), 18, 0.013)
	# Filtro y batería en la trasera.
	m.tube(Vector3(-0.5, 1.6, -0.5), Vector3(-0.5, 1.82, -0.5), 0.11, ACCENT.darkened(0.1), 16, 0.02)
	m.ring(_at(Vector3(-0.5, 1.66, -0.5)), 0.112, 0.012, BOLT, 16, 4)
	m.rbox(_at(Vector3(0.1, 1.66, -0.55)), Vector3(0.34, 0.14, 0.2), 0.02, BLACK)
	for sx: float in [-1.0, 1.0]:
		m.tube(Vector3(0.1 + sx * 0.1, 1.73, -0.55), Vector3(0.1 + sx * 0.1, 1.77, -0.55), 0.02, PAINT if sx > 0.0 else ACCENT, 8)
	m.pipe([Vector3(0.2, 1.77, -0.55), Vector3(0.36, 1.8, -0.5), Vector3(0.5, 1.64, -0.42)], 0.012, ACCENT, 6)
	# Remaches de las aristas de la carcasa.
	for sz: float in [-1.0, 1.0]:
		_rivets(m, Vector3(-0.9, 1.52, sz * 0.805), Vector3(0.9, 1.52, sz * 0.805), 18, 0.015)
		_rivets(m, Vector3(-0.9, 0.38, sz * 0.805), Vector3(0.9, 0.38, sz * 0.805), 18, 0.015)
	return k.build("Maquina")


# ================================================================ CENTRO DE REPARTO

## Transformación de una cara inclinada de un prisma de n lados: X tangente, Y pendiente arriba, Z fuera.
static func _face_xf(s: int, n: int, r0: float, y0: float, r1: float, y1: float) -> Transform3D:
	var a := TAU * s / n
	var d := Vector3(cos(a), 0, sin(a))
	var ap := cos(PI / n)
	var p0 := d * r0 * ap + UP * y0
	var p1 := d * r1 * ap + UP * y1
	var yv := (p1 - p0).normalized()
	var t := UP.cross(d)
	return Transform3D(Basis(t, yv, t.cross(yv)), (p0 + p1) * 0.5)


## Centro de reparto: torreta octogonal con compuertas, paneles, antenas y luz en lo alto.
static func hub() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var N := 8
	var body := METAL
	# Cuerpo facetado.
	_ngon(m, Transform3D.IDENTITY, [Vector2(0, 0), Vector2(2.46, 0), Vector2(2.46, 0.18), Vector2(2.36, 0.25), Vector2(2.3, 0.25)], N, METAL_BAND)
	_ngon(m, Transform3D.IDENTITY, [Vector2(2.26, 0.25), Vector2(1.98, 1.6), Vector2(1.3, 2.4), Vector2(0, 2.4)], N, body.darkened(0.2), [body.darkened(0.25), METAL_DARK.darkened(0.2), METAL_DARK])
	var side_l := 2.0 * sin(PI / N)
	var lo_len := 0.0
	for s in N:
		var a := TAU * s / N
		var d := Vector3(cos(a), 0, sin(a))
		var fx := _face_xf(s, N, 2.28, 0.25, 2.0, 1.6)
		lo_len = 1.38
		var wlo := side_l * 2.28
		var whi := side_l * 2.0
		var wm := (wlo + whi) * 0.5
		# Zócalo por cara.
		var zx := _face_xf(s, N, 2.46, 0.0, 2.46, 0.18)
		m.rbox(zx * _at(Vector3(0, 0, 0.0)), Vector3(side_l * 2.46 - 0.14, 0.15, 0.05), 0.015, m.vary(METAL_BAND, 0.02))
		_rivets(m, zx * Vector3(-wlo * 0.45, 0, 0.03), zx * Vector3(wlo * 0.45, 0, 0.03), 8, 0.02, METAL_DARK)
		# Arista vertical reforzada.
		var av := TAU * (s + 0.5) / N
		var dv := Vector3(cos(av), 0, sin(av))
		var e0 := dv * 2.29 + UP * 0.25
		var e1 := dv * 2.01 + UP * 1.6
		var e2 := dv * 1.32 + UP * 2.4
		m.tube(e0, e1, 0.07, METAL_DARK, 10, 0.015)
		m.tube(e1, e2, 0.06, METAL_BAND, 10, 0.015)
		m.ball(e1, 0.085, METAL_BAND, 10)
		m.ball(e0, 0.09, METAL_BAND, 10)
		if MeshKit.fine():
			for j in 7:
				var ep := e0.lerp(e1, (j + 0.5) / 7.0)
				m.ball(ep + dv * 0.065, 0.02, BOLT, 6)
		# Panel de la cara.
		m.rbox(fx * _at(Vector3(0, 0, 0.012)), Vector3(wm - 0.26, lo_len - 0.1, 0.05), 0.02, m.vary(body, 0.03))
		if s % 2 == 0:
			# Compuerta de dos hojas con franja de aviso y luz.
			m.rbox(fx * _at(Vector3(0, -0.12, 0.05)), Vector3(1.1, 1.0, 0.07), 0.02, METAL_BAND)
			m.rbox(fx * _at(Vector3(0, -0.12, 0.075)), Vector3(0.96, 0.86, 0.04), 0.006, BLACK, 1)
			for h in 2:
				var hs := -1.0 if h == 0 else 1.0
				for j in 5:
					m.rbox(fx * _at(Vector3(hs * 0.24, -0.48 + (j + 0.5) * 0.144, 0.095)), Vector3(0.46, 0.134, 0.035), 0.012, m.vary(METAL_DARK.lightened(0.1), 0.03))
				m.rbox(fx * _at(Vector3(hs * 0.06, -0.12, 0.118)), Vector3(0.025, 0.2, 0.02), 0.006, METAL, 1)
				for j in 4:
					m.rbox(fx * _at(Vector3(hs * (0.07 + j * 0.115), 0.275, 0.116), Vector3(0, 0, 0)), Vector3(0.058, 0.06, 0.008), 0.002, PAINT if j % 2 == 0 else BLACK, 1)
			k.luz(GLOW, 2.2).rbox(fx * _at(Vector3(0, 0.5, 0.05)), Vector3(0.8, 0.09, 0.03), 0.008, GLOW, 1)
			m.rbox(fx * _at(Vector3(0, 0.5, 0.04)), Vector3(0.9, 0.15, 0.03), 0.01, METAL_BAND, 1)
			_rivets(m, fx * Vector3(-0.52, -0.58, 0.085), fx * Vector3(-0.52, 0.34, 0.085), 7, 0.016)
			_rivets(m, fx * Vector3(0.52, -0.58, 0.085), fx * Vector3(0.52, 0.34, 0.085), 7, 0.016)
			# Rampa.
			m.rbox(_at(d * 2.62 + UP * 0.1, Vector3(0, -rad_to_deg(a) + 90.0, 0)) * _at(Vector3.ZERO, Vector3(16, 0, 0)), Vector3(1.0, 0.04, 0.62), 0.01, METAL_DARK)
			for j in 5:
				m.rbox(_at(d * 2.62 + UP * 0.1, Vector3(0, -rad_to_deg(a) + 90.0, 0)) * _at(Vector3.ZERO, Vector3(16, 0, 0)) * _at(Vector3(0, 0.024, -0.24 + j * 0.12)), Vector3(0.9, 0.012, 0.025), 0.004, PAINT if j % 2 == 0 else METAL_BAND, 1)
		else:
			# Cara técnica: rejilla, cuadro y ventanillo.
			_louvre(m, fx * _at(Vector3(-0.28, -0.25, 0.04)), 0.5, 0.5, 7)
			m.rbox(fx * _at(Vector3(0.36, -0.22, 0.09)), Vector3(0.4, 0.6, 0.12), 0.02, Color(0.62, 0.65, 0.66))
			m.rbox(fx * _at(Vector3(0.36, -0.22, 0.155)), Vector3(0.32, 0.52, 0.015), 0.008, Color(0.7, 0.72, 0.73), 1)
			m.rbox(fx * _at(Vector3(0.47, -0.22, 0.17)), Vector3(0.02, 0.12, 0.02), 0.005, BOLT, 1)
			k.luz(GREEN_LED, 2.5).ball(fx * Vector3(0.28, -0.02, 0.165), 0.02, GREEN_LED, 8)
			k.luz(WARM, 2.5).ball(fx * Vector3(0.34, -0.02, 0.165), 0.02, WARM, 8)
			k.luz(WARM, 1.8).rbox(fx * _at(Vector3(0, 0.38, 0.04)), Vector3(0.9, 0.2, 0.02), 0.008, WARM, 1)
			for sgn: float in [-1.0, 1.0]:
				m.rbox(fx * _at(Vector3(0, 0.38 + sgn * 0.12, 0.05)), Vector3(1.0, 0.05, 0.05), 0.012, METAL_BAND, 1)
				m.rbox(fx * _at(Vector3(sgn * 0.475, 0.38, 0.05)), Vector3(0.05, 0.2, 0.05), 0.012, METAL_BAND, 1)
			for j in 2:
				m.rbox(fx * _at(Vector3(-0.15 + j * 0.3, 0.38, 0.052)), Vector3(0.025, 0.2, 0.03), 0.006, METAL_BAND, 1)
			m.pipe([fx * Vector3(0.36, 0.08, 0.1), fx * Vector3(0.36, 0.2, 0.1), fx * Vector3(0.6, 0.2, 0.08), fx * Vector3(0.6, -0.6, 0.08)], 0.022, METAL_DARK, 8)
			_rivets(m, fx * Vector3(-wm * 0.5 + 0.2, -0.6, 0.04), fx * Vector3(wm * 0.5 - 0.2, -0.6, 0.04), 9, 0.016)
		_rivets(m, fx * Vector3(-wm * 0.5 + 0.2, 0.62, 0.04), fx * Vector3(wm * 0.5 - 0.2, 0.62, 0.04), 9, 0.016)
		# Faldón superior inclinado: panel con ventanillo luminoso.
		var ux := _face_xf(s, N, 2.0, 1.6, 1.3, 2.4)
		var ul := 1.02
		m.rbox(ux * _at(Vector3(0, 0, 0.01)), Vector3((side_l * 1.65) - 0.2, ul - 0.14, 0.04), 0.015, m.vary(METAL_DARK, 0.03))
		if s % 2 == 1:
			k.luz(GLOW, 1.8).rbox(ux * _at(Vector3(0, -0.05, 0.03)), Vector3(0.62, 0.22, 0.02), 0.008, GLOW, 1)
			for sgn: float in [-1.0, 1.0]:
				m.rbox(ux * _at(Vector3(0, -0.05 + sgn * 0.13, 0.035)), Vector3(0.74, 0.045, 0.04), 0.01, METAL_BAND, 1)
				m.rbox(ux * _at(Vector3(sgn * 0.35, -0.05, 0.035)), Vector3(0.045, 0.22, 0.04), 0.01, METAL_BAND, 1)
		else:
			for j in 4:
				m.rbox(ux * _at(Vector3(0, -0.22 + j * 0.13, 0.035), Vector3(-30, 0, 0)), Vector3(0.7 - j * 0.07, 0.012, 0.09), 0.004, METAL_BAND, 1)
		_rivets(m, ux * Vector3(-0.5, -0.38, 0.03), ux * Vector3(0.5, -0.38, 0.03), 7, 0.015)
		_rivets(m, ux * Vector3(-0.3, 0.38, 0.03), ux * Vector3(0.3, 0.38, 0.03), 5, 0.015)
	# Cornisa entre cuerpo y faldón, y anillo de cubierta.
	_ngon(m, Transform3D.IDENTITY, [Vector2(2.04, 1.52), Vector2(2.1, 1.56), Vector2(2.1, 1.64), Vector2(2.02, 1.68)], N, METAL_BAND)
	_ngon(m, Transform3D.IDENTITY, [Vector2(1.36, 2.34), Vector2(1.4, 2.38), Vector2(1.4, 2.46), Vector2(1.3, 2.48), Vector2(0, 2.48)], N, METAL_BAND)
	# Luz superior con jaula.
	m.lathe(_at(Vector3(0, 2.48, 0)), [Vector2(0.62, 0.0), Vector2(0.62, 0.06), Vector2(0.5, 0.1), Vector2(0.46, 0.2), Vector2(0.4, 0.2)], METAL_DARK, 28)
	k.luz(GLOW, 3.0).ball(Vector3(0, 2.7, 0), 0.5, GLOW, 28)
	for i in 8:
		var a := TAU * i / 8.0
		var pts := []
		for j in 7:
			var b := deg_to_rad(-12.0 + j * 17.0)
			pts.append(Vector3(cos(a) * cos(b) * 0.53, 2.7 + sin(b) * 0.53, sin(a) * cos(b) * 0.53))
		for j in 6:
			m.tube(pts[j], pts[j + 1], 0.014, METAL_BAND, 5)
	m.ring(_at(Vector3(0, 2.7 + 0.53 * sin(deg_to_rad(30.0)), 0)), 0.53 * cos(deg_to_rad(30.0)), 0.012, METAL_BAND, 28, 5)
	m.ring(_at(Vector3(0, 2.7 + 0.53 * sin(deg_to_rad(62.0)), 0)), 0.53 * cos(deg_to_rad(62.0)), 0.012, METAL_BAND, 28, 5)
	m.lathe(_at(Vector3(0, 3.19, 0)), [Vector2(0.1, 0.0), Vector2(0.1, 0.04), Vector2(0.03, 0.08), Vector2(0.0, 0.08)], METAL_BAND, 12)
	# Antenas y equipos de cubierta.
	var ap1 := Vector3(0.95, 2.48, 0.25)
	m.tube(ap1, ap1 + UP * 1.5, 0.025, METAL_DARK, 8)
	m.tube(ap1, ap1 + UP * 0.12, 0.07, METAL_BAND, 10, 0.01)
	for i in 4:
		m.tube(ap1 + Vector3(-0.2 + i * 0.03, 0.75 + i * 0.2, 0), ap1 + Vector3(0.2 - i * 0.03, 0.75 + i * 0.2, 0), 0.012, METAL, 5)
	k.luz(RED_LED, 3.0).ball(ap1 + UP * 1.53, 0.045, RED_LED, 8)
	var ap2 := Vector3(-0.9, 2.48, -0.45)
	m.tube(ap2, ap2 + UP * 0.6, 0.03, METAL_DARK, 8)
	var dish := _at(ap2 + UP * 0.62, Vector3(35, 40, 0))
	var dp := []
	for i in 8:
		var r := 0.36 * i / 7.0
		dp.append(Vector2(r, 0.16 * pow(r / 0.36, 2.0)))
	for i in 8:
		var r := 0.35 * (7 - i) / 7.0
		dp.append(Vector2(r, 0.16 * pow(r / 0.36, 2.0) + 0.02))
	m.lathe(dish, dp, METAL, 24, true)
	m.ring(dish * _at(Vector3(0, 0.17, 0)), 0.36, 0.014, METAL_DARK, 24, 5)
	for i in 3:
		var a := TAU * i / 3.0
		m.tube(dish * Vector3(cos(a) * 0.32, 0.14, sin(a) * 0.32), dish * Vector3(0, 0.38, 0), 0.008, METAL_DARK, 5)
	m.ball(dish * Vector3(0, 0.38, 0), 0.035, METAL_DARK, 8)
	for p: Vector3 in [Vector3(-0.5, 2.48, 0.9), Vector3(0.3, 2.48, -1.0)]:
		m.tube(p, p + UP * 0.95, 0.012, BOLT, 5)
		m.tube(p, p + UP * 0.1, 0.04, METAL_BAND, 8, 0.008)
		m.ball(p + UP * 0.95, 0.022, BOLT, 6)
	m.rbox(_at(Vector3(0.75, 2.6, -0.6), Vector3(0, 35, 0)), Vector3(0.5, 0.24, 0.36), 0.03, METAL)
	for i in 5:
		m.rbox(_at(Vector3(0.75, 2.6, -0.6), Vector3(0, 35, 0)) * _at(Vector3(-0.16 + i * 0.08, 0.0, 0.185)), Vector3(0.04, 0.16, 0.012), 0.004, BLACK, 1)
	m.pipe([Vector3(0.55, 2.52, -0.5), Vector3(0.3, 2.52, -0.3), Vector3(0.3, 2.52, 0.3), Vector3(0.9, 2.52, 0.3)], 0.02, BLACK, 6)
	return k.build("Centro")


# ================================================================ CINTA TRANSPORTADORA

## Cinta transportadora entre puntos, con rodillos, patas, barandillas y cajas encima.
static func conveyor(points: Array) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var belt := Color(0.2, 0.2, 0.23)
	var crate_i := 0
	for i in points.size() - 1:
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var L := a.distance_to(b)
		var fwd := (b - a) / L
		var side := UP.cross(fwd).normalized()
		var xf := Transform3D(Basis(side, UP, fwd), a)
		# Largueros con remaches.
		for s: float in [-1.0, 1.0]:
			m.rbox(xf * _at(Vector3(s * 0.57, 0.4, L * 0.5)), Vector3(0.06, 0.2, L), 0.015, METAL_DARK)
			m.rbox(xf * _at(Vector3(s * 0.6, 0.49, L * 0.5)), Vector3(0.1, 0.03, L), 0.01, METAL_BAND, 1)
			m.rbox(xf * _at(Vector3(s * 0.6, 0.31, L * 0.5)), Vector3(0.1, 0.03, L), 0.01, METAL_BAND, 1)
			_rivets(m, xf * Vector3(s * 0.602, 0.4, 0.1), xf * Vector3(s * 0.602, 0.4, L - 0.1), int(L / 0.14), 0.016)
			# Guía lateral / barandilla baja.
			m.tube(xf * Vector3(s * 0.6, 0.78, 0.15), xf * Vector3(s * 0.6, 0.78, L - 0.15), 0.022, PAINT, 8, 0.006)
			m.tube(xf * Vector3(s * 0.6, 0.64, 0.15), xf * Vector3(s * 0.6, 0.64, L - 0.15), 0.014, PAINT, 6)
			var np := maxi(int(L / 0.7), 2)
			for j in np:
				var pz := lerpf(0.2, L - 0.2, float(j) / (np - 1))
				m.tube(xf * Vector3(s * 0.6, 0.5, pz), xf * Vector3(s * 0.6, 0.78, pz), 0.018, PAINT, 6)
				m.ball(xf * Vector3(s * 0.6, 0.78, pz), 0.028, PAINT, 8)
		# Patas con pies y arriostrado.
		var nl := maxi(int(L / 1.1) + 1, 2)
		for j in nl:
			var lz := lerpf(0.3, L - 0.3, float(j) / (nl - 1))
			for s: float in [-1.0, 1.0]:
				m.rbox(xf * _at(Vector3(s * 0.52, 0.17, lz)), Vector3(0.07, 0.3, 0.07), 0.015, METAL_DARK)
				m.rbox(xf * _at(Vector3(s * 0.52, 0.015, lz)), Vector3(0.18, 0.03, 0.18), 0.008, METAL_BAND, 1)
				if MeshKit.fine():
					for bz: float in [-1.0, 1.0]:
						m.tube(xf * Vector3(s * 0.52 + s * 0.06, 0.03, lz + bz * 0.06), xf * Vector3(s * 0.52 + s * 0.06, 0.05, lz + bz * 0.06), 0.014, BOLT, 6)
			m.tube(xf * Vector3(-0.52, 0.12, lz), xf * Vector3(0.52, 0.12, lz), 0.02, METAL_DARK, 6)
			m.tube(xf * Vector3(-0.5, 0.06, lz), xf * Vector3(0.5, 0.3, lz), 0.012, METAL_BAND, 5)
		# Rodillos con ejes.
		var nr := maxi(int(L / float(MeshKit.pick(0.4, 0.25, 0.19))), 2)
		for j in nr:
			var rz := (j + 0.5) * L / nr
			m.tube(xf * Vector3(-0.53, 0.44, rz), xf * Vector3(0.53, 0.44, rz), 0.062, m.vary(METAL, 0.03), 12, 0.012)
			if MeshKit.medium():
				for s: float in [-1.0, 1.0]:
					m.tube(xf * Vector3(s * 0.53, 0.44, rz), xf * Vector3(s * 0.615, 0.44, rz), 0.018, BOLT, 6)
		# Banda por tramos (lona con listones) y retorno.
		var nb := maxi(int(L / float(MeshKit.pick(0.5, 0.25, 0.16))), 2)
		for j in nb:
			var bz := (j + 0.5) * L / nb
			k.mate.rbox(xf * _at(Vector3(0, 0.526, bz)), Vector3(1.0, 0.045, L / nb - 0.006), 0.012, k.mate.vary(belt, 0.015), 1)
			if j % 4 == 0:
				k.mate.rbox(xf * _at(Vector3(0, 0.556, bz)), Vector3(0.9, 0.02, 0.03), 0.006, belt.lightened(0.12), 1)
		k.mate.rbox(xf * _at(Vector3(0, 0.34, L * 0.5)), Vector3(1.0, 0.025, L), 0.008, belt.darkened(0.2), 1)
		# Tambores de cabeza y cola.
		for ez: float in [0.0, L]:
			m.tube(xf * Vector3(-0.56, 0.43, ez), xf * Vector3(0.56, 0.43, ez), 0.12, METAL_BAND, 16, 0.02)
			for s: float in [-1.0, 1.0]:
				m.rbox(xf * _at(Vector3(s * 0.6, 0.43, ez)), Vector3(0.06, 0.22, 0.26), 0.02, METAL_DARK)
				m.tube(xf * Vector3(s * 0.62, 0.43, ez), xf * Vector3(s * 0.66, 0.43, ez), 0.045, BOLT, 10, 0.008)
		# Motor en el arranque de cada tramo.
		var mx := xf * _at(Vector3(0.84, 0, 0.32))
		m.rbox(mx * _at(Vector3(0, 0.3, 0)), Vector3(0.34, 0.36, 0.42), 0.03, Color(0.3, 0.45, 0.55))
		m.tube(mx * Vector3(0, 0.3, 0.2), mx * Vector3(0, 0.3, 0.5), 0.14, Color(0.3, 0.45, 0.55), 16, 0.02)
		for j in 6:
			m.ring(MeshKit.along(mx * Vector3(0, 0.3, 0.24 + j * 0.04), mx * Vector3(0, 0.3, 1.0)), 0.143, 0.01, Color(0.26, 0.4, 0.5), 16, 4)
		m.rbox(mx * _at(Vector3(0, 0.06, 0.1)), Vector3(0.4, 0.12, 0.7), 0.015, METAL_BAND)
		m.rbox(mx * _at(Vector3(-0.19, 0.42, -0.18)), Vector3(0.1, 0.12, 0.1), 0.01, METAL_BAND, 1)
		k.luz(GREEN_LED, 2.5).ball(mx * Vector3(0.08, 0.5, 0.0), 0.03, GREEN_LED, 8)
		m.rbox(mx * _at(Vector3(-0.08, 0.5, 0.0)), Vector3(0.1, 0.05, 0.14), 0.01, BLACK, 1)
		m.pipe([mx * Vector3(0.1, 0.2, -0.2), mx * Vector3(0.1, 0.2, -0.32), mx * Vector3(0.1, 0.03, -0.38), mx * Vector3(0.3, 0.03, -0.7)], 0.02, BLACK, 6)
		# Cajas sobre la banda.
		var ts := [0.5, 0.2, 0.82]
		for j in 3:
			var t: float = ts[j]
			if j > 0 and L < 2.2:
				continue
			var sz := 0.45 if j == 0 else (0.36 if j == 1 else 0.4)
			var rot := 0.0 if j == 0 else (14.0 if j == 1 else -9.0)
			var off := 0.0 if j == 0 else (0.12 if j == 1 else -0.1)
			_crate(k, xf * _at(Vector3(off, 0.55, t * L), Vector3(0, rot, 0)), sz, (crate_i + j) % 3 == 2)
		crate_i += 1
	# Mesas de transferencia en los quiebros.
	for i in range(1, points.size() - 1):
		var p: Vector3 = points[i]
		m.lathe(_at(p), [Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.5, 0.06), Vector2(0.2, 0.1), Vector2(0.2, 0.3), Vector2(0.74, 0.38), Vector2(0.78, 0.42), Vector2(0.78, 0.54), Vector2(0.72, 0.565), Vector2(0.0, 0.565)], METAL_DARK, 32,
			false, [METAL_BAND, METAL_BAND, METAL_BAND, METAL_DARK, METAL_DARK, METAL_BAND, PAINT, METAL_BAND, METAL_DARK])
		for r: float in [0.25, 0.48, 0.66]:
			var nbb := int(r * 22.0)
			for j in nbb:
				var a := TAU * j / nbb + r * 3.0
				m.ball(p + Vector3(cos(a) * r, 0.565, sin(a) * r), 0.035, METAL, 8)
		m.ball(p + UP * 0.565, 0.05, METAL, 8)
		if MeshKit.fine():
			for j in 20:
				var a := TAU * j / 20.0
				m.ball(p + Vector3(cos(a) * 0.785, 0.48, sin(a) * 0.785), 0.016, BOLT, 6)
	return k.build("Cinta")


# ================================================================ PANELES SOLARES

## Campo de paneles solares inclinados con células, marco, soporte articulado y cableado.
static func solar_array(rows := 2, cols := 4) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var ncx := int(MeshKit.pick(2, 4, 4))
	var ncz := int(MeshKit.pick(2, 3, 3))
	for r in rows:
		for c in cols:
			var p := Vector3(c * 2.3, 0, r * 2.6)
			# Zapata y poste.
			k.mate.rbox(_at(p + UP * 0.04), Vector3(0.6, 0.08, 0.6), 0.02, CONCRETE)
			m.tube(p + UP * 0.08, p + UP * 0.12, 0.2, METAL_BAND, 16, 0.01)
			if MeshKit.fine():
				for i in 6:
					var a := TAU * i / 6.0
					m.tube(p + Vector3(cos(a) * 0.15, 0.12, sin(a) * 0.15), p + Vector3(cos(a) * 0.15, 0.15, sin(a) * 0.15), 0.02, BOLT, 6)
			m.tube(p + UP * 0.1, p + UP * 0.95, 0.075, METAL, 14, 0.01)
			for i in 4:
				var a := TAU * i / 4.0 + PI * 0.25
				var d := Vector3(cos(a), 0, sin(a))
				m.rbox(Transform3D(Basis(d, UP, d.cross(UP)), p + d * 0.12 + UP * 0.2) * _at(Vector3.ZERO, Vector3(0, 0, 0)), Vector3(0.12, 0.2, 0.015), 0.005, METAL_DARK, 1)
			m.ring(_at(p + UP * 0.6), 0.078, 0.014, METAL_DARK, 14, 5)
			# Articulación: horquilla, eje y actuador.
			var head := p + UP * 0.98
			m.rbox(_at(head + UP * -0.02), Vector3(0.36, 0.06, 0.16), 0.015, METAL_DARK)
			for s: float in [-1.0, 1.0]:
				m.rbox(_at(head + Vector3(s * 0.15, 0.05, 0)), Vector3(0.04, 0.2, 0.14), 0.015, METAL_DARK)
			m.tube(head + Vector3(-0.22, 0.07, 0), head + Vector3(0.22, 0.07, 0), 0.035, BOLT, 12, 0.008)
			var tilt := _at(p + Vector3(0, 1.05, 0), Vector3(32, 0, 0))
			m.tube(p + Vector3(0, 0.45, 0.07), tilt * Vector3(0, -0.07, 0.5), 0.03, METAL_BAND, 10)
			m.tube(p + Vector3(0, 0.45, 0.07), (p + Vector3(0, 0.45, 0.07)).lerp(tilt * Vector3(0, -0.07, 0.5), 0.55), 0.045, METAL_DARK, 10, 0.008)
			m.ball(p + Vector3(0, 0.45, 0.07), 0.05, BOLT, 8)
			m.ball(tilt * Vector3(0, -0.07, 0.5), 0.04, BOLT, 8)
			# Bastidor trasero.
			m.rbox(tilt * _at(Vector3(0, -0.085, 0)), Vector3(0.1, 0.07, 1.6), 0.015, METAL_DARK)
			for z: float in [-0.55, 0.55]:
				m.rbox(tilt * _at(Vector3(0, -0.075, z)), Vector3(1.9, 0.05, 0.07), 0.012, METAL_DARK)
			# Tablero, marco y células.
			m.rbox(tilt, Vector3(2.0, 0.07, 1.7), 0.012, METAL_BAND, 1)
			for s: float in [-1.0, 1.0]:
				m.rbox(tilt * _at(Vector3(0, 0.03, s * 0.86)), Vector3(2.08, 0.07, 0.07), 0.018, METAL)
				m.rbox(tilt * _at(Vector3(s * 1.005, 0.03, 0)), Vector3(0.07, 0.07, 1.65), 0.018, METAL)
				_rivets(m, tilt * Vector3(-0.95, 0.066, s * 0.86), tilt * Vector3(0.95, 0.066, s * 0.86), 8, 0.012)
			m.rbox(tilt * _at(Vector3(0, 0.045, 0)), Vector3(0.035, 0.035, 1.65), 0.008, METAL, 1)
			m.rbox(tilt * _at(Vector3(0, 0.045, 0)), Vector3(1.94, 0.035, 0.035), 0.008, METAL, 1)
			for half in 2:
				for row in 2:
					for cx in ncx:
						for cz in ncz:
							var px := (-0.97 + 0.02 if half == 0 else 0.02) + (cx + 0.5) * 0.95 / ncx
							var pz := (-0.825 + 0.02 if row == 0 else 0.02) + (cz + 0.5) * 0.804 / ncz
							m.rbox(tilt * _at(Vector3(px, 0.04, pz)), Vector3(0.95 / ncx - 0.0155, 0.02, 0.804 / ncz - 0.016), 0.008, m.vary(BaseModels.SOLAR, 0.03), 1)
			if MeshKit.medium():
				for half in 2:
					for cx in 4:
						var bx := (-0.95 if half == 0 else 0.02) + (cx + 0.5) * 0.2375
						for bl: float in [-0.055, 0.055]:
							m.rbox(tilt * _at(Vector3(bx + bl, 0.0505, 0)), Vector3(0.007, 0.003, 1.62), 0.001, Color(0.45, 0.55, 0.7), 1)
			# Caja de conexiones y cable.
			m.rbox(tilt * _at(Vector3(0.5, -0.09, -0.2)), Vector3(0.26, 0.09, 0.18), 0.015, BLACK)
			var jb := tilt * Vector3(0.5, -0.12, -0.2)
			m.pipe([jb, tilt * Vector3(0.14, -0.14, -0.1), p + Vector3(0.1, 0.9, 0.0), p + Vector3(0.1, 0.16, 0.0), p + Vector3(0.24, 0.1, 0.0), p + Vector3(0.36, 0.03, 0.1)], 0.016, BLACK, 6)
			for y: float in [0.35, 0.75]:
				m.ring(_at(p + UP * y), 0.085, 0.012, BLACK, 14, 4)
			if c < cols - 1:
				m.pipe([p + Vector3(0.36, 0.03, 0.1), p + Vector3(1.1, 0.03, 0.22), p + Vector3(1.95, 0.03, 0.1), p + Vector3(2.3 - 0.3, 0.03, -0.05)], 0.016, BLACK, 6)
	# Canalización entre filas y caja del inversor.
	for r in rows - 1:
		m.pipe([Vector3(-0.3, 0.03, r * 2.6 - 0.05), Vector3(-0.5, 0.03, r * 2.6 + 1.3), Vector3(-0.3, 0.03, (r + 1) * 2.6 - 0.05)], 0.02, BLACK, 6)
	k.mate.rbox(_at(Vector3(-0.75, 0.04, 0.0)), Vector3(0.6, 0.08, 0.5), 0.02, CONCRETE)
	m.rbox(_at(Vector3(-0.75, 0.42, 0.0)), Vector3(0.46, 0.68, 0.34), 0.03, Color(0.62, 0.65, 0.66))
	m.rbox(_at(Vector3(-0.75, 0.42, 0.175)), Vector3(0.38, 0.58, 0.02), 0.01, Color(0.7, 0.72, 0.73), 1)
	k.luz(GREEN_LED, 2.5).ball(Vector3(-0.62, 0.64, 0.19), 0.02, GREEN_LED, 8)
	k.luz(GLOW, 2.0).rbox(_at(Vector3(-0.8, 0.6, 0.187)), Vector3(0.16, 0.08, 0.01), 0.004, GLOW, 1)
	m.rbox(_at(Vector3(-0.75, 0.78, 0.02)), Vector3(0.52, 0.03, 0.42), 0.01, METAL_DARK, 1)
	m.pipe([Vector3(-0.6, 0.1, 0.0), Vector3(-0.45, 0.03, -0.03), Vector3(-0.3, 0.03, -0.05), Vector3(0.36, 0.03, 0.1)], 0.02, BLACK, 6)
	return k.build("PanelesSolares")


# ================================================================ CONTENEDOR

## Contenedor metálico ondulado con puertas, cierres, bisagras, esquineros y luz.
static func storage_box() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var col := CONTAINER
	var fz := Vector3(0, 0, 1)
	m.rbox(_at(Vector3(0, 0.9, 0)), Vector3(2.3, 1.62, 1.4), 0.01, col.darkened(0.3), 1)
	# Chapa ondulada en laterales y trasera.
	var top := func(_x: float) -> float: return 1.74
	_corrugated(m, Vector3(0, 0, -0.71), Vector3(0, 0, -1), 2.24, 0.14, top, col, 0.1, 0.07)
	_corrugated(m, Vector3(1.16, 0, 0), Vector3(1, 0, 0), 1.34, 0.14, top, col, 0.1, 0.07)
	_corrugated(m, Vector3(-1.16, 0, 0), Vector3(-1, 0, 0), 1.34, 0.14, top, col, 0.1, 0.07)
	# Techo con nervios.
	m.rbox(_at(Vector3(0, 1.76, 0)), Vector3(2.36, 0.05, 1.46), 0.015, col.darkened(0.12), 1)
	var nrib := int(MeshKit.pick(8, 12, 17))
	for i in nrib:
		m.rbox(_at(Vector3(-1.08 + i * 2.16 / (nrib - 1), 1.795, 0)), Vector3(0.07, 0.04, 1.36), 0.018, m.vary(col, 0.02))
	# Largueros superiores e inferiores, postes y esquineros.
	for y: float in [0.08, 1.82]:
		for sz: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(0, y, sz * 0.75)), Vector3(2.5, 0.16, 0.1), 0.02, METAL_BAND)
			_rivets(m, Vector3(-1.1, y, sz * 0.803), Vector3(1.1, y, sz * 0.803), 18, 0.016, METAL_DARK)
		for sx: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(sx * 1.2, y, 0)), Vector3(0.1, 0.16, 1.6), 0.02, METAL_BAND)
			_rivets(m, Vector3(sx * 1.253, y, -0.6), Vector3(sx * 1.253, y, 0.6), 10, 0.016, METAL_DARK)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(sx * 1.2, 0.95, sz * 0.75)), Vector3(0.11, 1.6, 0.11), 0.025, col.darkened(0.18))
			for y: float in [0.09, 1.81]:
				var cp := Vector3(sx * 1.2, y, sz * 0.75)
				m.rbox(_at(cp), Vector3(0.17, 0.19, 0.17), 0.025, METAL_DARK, 3)
				m.rbox(_at(cp + Vector3(sx * 0.082, 0, 0)), Vector3(0.012, 0.09, 0.06), 0.004, BLACK, 1)
				m.rbox(_at(cp + Vector3(0, 0, sz * 0.082)), Vector3(0.06, 0.09, 0.012), 0.004, BLACK, 1)
	# Huecos para horquillas y patas.
	for x: float in [-0.5, 0.5]:
		for sz: float in [-1.0, 1.0]:
			m.rbox(_at(Vector3(x, 0.075, sz * 0.797)), Vector3(0.34, 0.09, 0.012), 0.004, BLACK, 1)
	# Puertas (frente +Z).
	var fr := ModelKit.wall_xf(Vector3(0, 0, 0.74), fz)
	m.rbox(fr * _at(Vector3(0, 0.92, -0.01)), Vector3(2.26, 1.56, 0.04), 0.01, BLACK, 1)
	for s: float in [-1.0, 1.0]:
		var dx := fr * _at(Vector3(s * 0.55, 0.9, 0.03))
		var dc := Color(0.36, 0.58, 0.7)
		m.rbox(dx, Vector3(1.06, 1.4, 0.06), 0.02, dc)
		for i in 6:
			m.rbox(dx * _at(Vector3(0, -0.525 + i * 0.21, 0.03)), Vector3(0.92, 0.13, 0.03), 0.014, m.vary(dc.darkened(0.06), 0.02))
		for e: float in [-1.0, 1.0]:
			m.rbox(dx * _at(Vector3(e * 0.5, 0, 0.035)), Vector3(0.06, 1.4, 0.03), 0.01, dc.darkened(0.15), 1)
			m.rbox(dx * _at(Vector3(0, e * 0.67, 0.035)), Vector3(1.06, 0.06, 0.03), 0.01, dc.darkened(0.15), 1)
			_rivets(m, dx * Vector3(e * 0.5, -0.63, 0.05), dx * Vector3(e * 0.5, 0.63, 0.05), 10, 0.012)
		# Barras de cierre con levas y manetas.
		for bx: float in [-0.24, 0.2]:
			var rx: float = s * bx
			m.tube(dx * Vector3(rx, -0.7, 0.075), dx * Vector3(rx, 0.7, 0.075), 0.02, METAL, 8)
			for e: float in [-1.0, 1.0]:
				m.rbox(dx * _at(Vector3(rx, e * 0.68, 0.07)), Vector3(0.09, 0.07, 0.06), 0.012, METAL_DARK, 1)
				m.rbox(dx * _at(Vector3(rx, e * 0.36, 0.06)), Vector3(0.07, 0.05, 0.04), 0.01, METAL_DARK, 1)
			m.rbox(dx * _at(Vector3(rx + s * 0.11, -0.1, 0.085)), Vector3(0.26, 0.035, 0.018), 0.006, METAL, 1)
			m.rbox(dx * _at(Vector3(rx + s * 0.2, -0.1, 0.07)), Vector3(0.06, 0.08, 0.04), 0.01, METAL_DARK, 1)
		# Bisagras en el canto exterior.
		for hy: float in [-0.55, -0.19, 0.19, 0.55]:
			m.tube(dx * Vector3(s * 0.54, hy - 0.06, 0.05), dx * Vector3(s * 0.54, hy + 0.06, 0.05), 0.024, METAL_DARK, 8, 0.005)
			m.rbox(dx * _at(Vector3(s * 0.46, hy, 0.052)), Vector3(0.14, 0.06, 0.012), 0.004, METAL_DARK, 1)
	m.rbox(fr * _at(Vector3(0, 0.9, 0.065)), Vector3(0.03, 1.4, 0.02), 0.006, BLACK, 1)
	# Asa central (como la antigua) y placa.
	m.rbox(fr * _at(Vector3(0.53, 1.3, 0.065)), Vector3(0.22, 0.13, 0.008), 0.003, Color(0.92, 0.92, 0.88), 1)
	m.rbox(fr * _at(Vector3(-0.53, 1.3, 0.065)), Vector3(0.18, 0.18, 0.008), 0.003, PAINT, 1)
	# Luz sobre las puertas.
	m.rbox(fr * _at(Vector3(0, 1.675, 0.03)), Vector3(0.62, 0.11, 0.06), 0.015, METAL_BAND)
	k.luz(GLOW, 2.0).rbox(fr * _at(Vector3(0, 1.675, 0.062)), Vector3(0.5, 0.065, 0.02), 0.008, GLOW, 1)
	return k.build("Almacen")


# ================================================================ INVERNADERO

static func _plant(k: ModelKit, pos: Vector3, h: float, kind: int, rng: RandomNumberGenerator, seed_value: int) -> void:
	var m: MeshKit = k.mate
	var leaf := BaseModels.LEAF.lerp(BaseModels.LEAF_LIGHT, rng.randf())
	match kind:
		0:
			# Arbusto de bolas facetadas con frutos.
			var nb := int(MeshKit.pick(3, 5, 7))
			for i in nb:
				var a := TAU * i / nb + rng.randf()
				var rr := h * rng.randf_range(0.32, 0.5)
				var o := Vector3(cos(a) * h * 0.33, h * rng.randf_range(0.3, 0.75), sin(a) * h * 0.33) if i > 0 else Vector3(0, h * 0.6, 0)
				m.rock(Transform3D(Basis.from_scale(Vector3(1, 0.85, 1)), pos + o), rr if i > 0 else h * 0.55, 0.3, seed_value + i, leaf.lerp(BaseModels.LEAF_LIGHT, rng.randf() * 0.4), 2, 0.05)
			m.tube(pos, pos + UP * h * 0.4, 0.05, BaseModels.WOOD, 6)
			for i in 6:
				var a := rng.randf() * TAU
				var b := rng.randf_range(0.1, 1.0)
				m.ball(pos + Vector3(cos(a) * cos(b) * h * 0.62, h * 0.6 + sin(b) * h * 0.5, sin(a) * cos(b) * h * 0.62), 0.09, Color(0.9, 0.3, 0.2), 8)
		1:
			# Planta de hoja ancha.
			m.tube(pos, pos + UP * h * 0.7, 0.035, leaf.darkened(0.2), 6)
			var nl := int(MeshKit.pick(6, 9, 13))
			for i in nl:
				var a := i * 2.4 + rng.randf() * 0.3
				var t := float(i) / nl
				var ly := h * lerpf(0.2, 0.95, t)
				var ll := h * lerpf(0.75, 0.35, t)
				var pitch := lerpf(-12.0, 40.0, t)
				var lx := _at(pos + UP * ly, Vector3(0, rad_to_deg(a), 0)) * _at(Vector3.ZERO, Vector3(0, 0, pitch)) * Transform3D(Basis.from_scale(Vector3(ll * 0.5, 0.03, ll * 0.24)), Vector3(ll * 0.5, 0, 0))
				var lp := []
				for j in 6:
					var b := -PI * 0.5 + PI * j / 5.0
					lp.append(Vector2(cos(b), sin(b)))
				m.lathe(lx, lp, m.vary(leaf, 0.06), 10, true)
				m.tube(pos + UP * ly * 0.9, lx * Vector3(-0.2, 0, 0), 0.015, leaf.darkened(0.2), 5)
		2:
			# Planta alta de tallo con penacho de hojas largas.
			var th := h * 1.5
			for i in 5:
				m.tube(pos + UP * th * i / 5.0, pos + UP * th * (i + 1) / 5.0, 0.06 - i * 0.006, BaseModels.WOOD.lerp(leaf, 0.3 + i * 0.1), 8, 0.01)
			var nl := int(MeshKit.pick(5, 7, 10))
			for i in nl:
				var a := TAU * i / nl + rng.randf() * 0.4
				var d := Vector3(cos(a), 0, sin(a))
				var droop := rng.randf_range(0.5, 1.0)
				var prev := pos + UP * th
				var c := m.vary(leaf, 0.06)
				for j in 5:
					var t0 := (j + 1) / 5.0
					var nxt := pos + UP * (th + h * 0.35 * sin(t0 * PI * 0.8) - h * 0.5 * droop * t0 * t0) + d * h * 0.85 * t0
					var w := h * 0.12 * sin((j + 0.6) / 5.4 * PI)
					var lx := MeshKit.along(prev, nxt)
					m.rbox(lx * _at(Vector3(0, prev.distance_to(nxt) * 0.5, 0)), Vector3(maxf(w, 0.03), prev.distance_to(nxt) * 1.08, 0.02), 0.008, c, 1)
					prev = nxt
			m.rock(_at(pos + UP * th), h * 0.14, 0.2, seed_value, leaf.darkened(0.1), 1)
		_:
			# Mata de helechos y flores.
			var nf := int(MeshKit.pick(7, 11, 16))
			for i in nf:
				var a := TAU * i / nf + rng.randf() * 0.5
				var tl := rng.randf_range(35.0, 70.0)
				var ll := h * rng.randf_range(0.6, 1.0)
				var lx := _at(pos + UP * 0.02, Vector3(0, rad_to_deg(a), 0)) * _at(Vector3.ZERO, Vector3(0, 0, tl))
				m.rbox(lx * _at(Vector3(ll * 0.25, 0, 0)), Vector3(ll * 0.5, 0.018, h * 0.13), 0.008, m.vary(leaf, 0.07), 1)
				m.rbox(lx * _at(Vector3(ll * 0.5, 0, 0), Vector3(0, 0, -22)) * _at(Vector3(ll * 0.22, 0, 0)), Vector3(ll * 0.46, 0.016, h * 0.09), 0.007, m.vary(leaf.lightened(0.08), 0.07), 1)
			var fc := [Color(0.95, 0.8, 0.3), Color(0.9, 0.45, 0.7), Color(0.95, 0.95, 0.9)]
			for i in 4:
				var a := rng.randf() * TAU
				var fp := pos + Vector3(cos(a) * h * 0.25, h * rng.randf_range(0.7, 1.0), sin(a) * h * 0.25)
				m.tube(pos, fp, 0.012, leaf.darkened(0.2), 5)
				var fcol: Color = fc[(seed_value + i) % 3]
				m.ball(fp, 0.07, fcol, 8, Vector3(1, 0.6, 1))
				m.ball(fp + UP * 0.03, 0.03, Color(0.95, 0.7, 0.2), 6)


## Invernadero geodésico: armazón de barras con nudos, cristal por paneles, zócalo, esclusa y plantas.
static func dome(radius := 4.5, seed_value := 1) -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var R := radius
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value

	# ---- Base con zócalo por paneles.
	k.mate.lathe(Transform3D.IDENTITY, [Vector2(0, 0), Vector2(R * 1.08 + 0.12, 0), Vector2(R * 1.08 + 0.12, 0.08), Vector2(R * 1.08 + 0.04, 0.12), Vector2(R, 0.12)], CONCRETE, 64)
	m.lathe(Transform3D.IDENTITY, [Vector2(R * 1.08, 0.1), Vector2(R * 1.08, 0.2), Vector2(R * 1.045, 0.24), Vector2(R * 1.035, 0.56), Vector2(R * 1.065, 0.6), Vector2(R * 1.065, 0.7), Vector2(R * 1.03, 0.74),
		Vector2(R * 0.97, 0.74), Vector2(R * 0.95, 0.7), Vector2(R * 0.95, 0.6)], METAL_DARK, 64, false,
		[METAL_BAND, METAL_BAND, METAL_DARK.darkened(0.15), METAL_BAND, METAL_BAND, METAL_BAND, METAL_BAND, METAL_BAND, METAL_DARK])
	var np := 36
	for i in np:
		var a := TAU * (i + 0.5) / np
		var d := Vector3(cos(a), 0, sin(a))
		if d.z > 0.975:
			continue
		var px := ModelKit.wall_xf(d * (R * 1.04 * cos(PI / np)) + UP * 0.4, d)
		var pw := TAU * R * 1.04 / np
		m.rbox(px * _at(Vector3(0, 0, 0.0)), Vector3(pw - 0.07, 0.28, 0.05), 0.018, m.vary(METAL_DARK.lightened(0.08), 0.03))
		_rivets(m, px * Vector3(-pw * 0.4, 0.11, 0.028), px * Vector3(pw * 0.4, 0.11, 0.028), 4, 0.014)
		_rivets(m, px * Vector3(-pw * 0.4, -0.11, 0.028), px * Vector3(pw * 0.4, -0.11, 0.028), 4, 0.014)
		if i % 6 == 2:
			k.luz(GLOW, 2.0).rbox(px * _at(Vector3(0, 0, 0.03)), Vector3(pw * 0.5, 0.06, 0.012), 0.004, GLOW, 1)
		elif i % 6 == 5:
			for j in 4:
				m.rbox(px * _at(Vector3(0, -0.07 + j * 0.045, 0.03), Vector3(-30, 0, 0)), Vector3(pw * 0.55, 0.01, 0.04), 0.003, BLACK, 1)
		# Contrafuerte entre paneles.
		var ab := TAU * float(i) / np
		var db := Vector3(cos(ab), 0, sin(ab))
		if db.z < 0.96:
			m.rbox(ModelKit.wall_xf(db * R * 1.045 + UP * 0.4, db), Vector3(0.07, 0.5, 0.1), 0.02, METAL_BAND)
	if MeshKit.fine():
		for i in 120:
			var a := TAU * i / 120.0
			m.ball(Vector3(cos(a) * R * 1.066, 0.65, sin(a) * R * 1.066), 0.018, BOLT, 6)
	# Tubería de riego perimetral exterior.

	# ---- Tierra, caminos y riego.
	var mt: MeshKit = k.mate
	mt.lathe(Transform3D.IDENTITY, [Vector2(R * 0.95, 0.68), Vector2(R * 0.8, 0.76), Vector2(R * 0.3, 0.8), Vector2(0, 0.8)], BaseModels.SOIL, 48, true)
	# Losas del camino desde la esclusa al centro.
	var nsl := int(R * 0.86 / 0.42)
	for i in nsl:
		var zz := R * 0.9 - (i + 0.5) * 0.42
		mt.rbox(_at(Vector3(mt.rand(-0.03, 0.03), 0.79 - maxf(zz - R * 0.8, 0.0) * 0.5, zz), Vector3(0, mt.rand(-4, 4), 0)), Vector3(0.9, 0.06, 0.38), 0.02, mt.vary(BaseModels.ROCK, 0.05))
	mt.lathe(_at(Vector3(0, 0.78, 0)), [Vector2(0.75, 0.0), Vector2(0.75, 0.05), Vector2(0.7, 0.07), Vector2(0, 0.07)], BaseModels.ROCK, 24)
	# Mástil central de riego con lámparas de cultivo.
	var mh := R * 0.62
	m.tube(Vector3(0, 0.8, 0), Vector3(0, 0.8 + mh, 0), 0.05, METAL, 10, 0.01)
	m.lathe(_at(Vector3(0, 0.84, 0)), [Vector2(0.22, 0.0), Vector2(0.22, 0.05), Vector2(0.08, 0.2), Vector2(0.05, 0.2)], METAL_DARK, 16)
	m.ring(_at(Vector3(0, 0.8 + mh, 0)), R * 0.2, 0.03, METAL, 28, 6)
	for i in 6:
		var a := TAU * i / 6.0
		var d := Vector3(cos(a), 0, sin(a))
		m.tube(Vector3(0, 0.8 + mh, 0), Vector3(0, 0.8 + mh, 0) + d * R * 0.2, 0.018, METAL_DARK, 6)
		var lp := Vector3(0, 0.8 + mh - 0.1, 0) + d * R * 0.2
		m.lathe(_at(lp), [Vector2(0.03, 0.1), Vector2(0.14, 0.0), Vector2(0.12, -0.01), Vector2(0.0, 0.06)], METAL_DARK, 12)
		k.luz(WARM, 2.5).ball(lp + UP * -0.0, 0.07, WARM, 10, Vector3(1, 0.6, 1))
	m.ball(Vector3(0, 0.8 + mh + 0.04, 0), 0.08, METAL_DARK, 10)
	# Anillo de riego con aspersores.
	m.ring(_at(Vector3(0, 0.86, 0)), R * 0.84, 0.03, PIPE.darkened(0.1), 48, 6)
	for i in 10:
		var a := TAU * (i + 0.5) / 10.0
		var sp := Vector3(cos(a) * R * 0.84, 0.86, sin(a) * R * 0.84)
		m.tube(sp, sp + UP * 0.3, 0.018, METAL_DARK, 6)
		m.lathe(_at(sp + UP * 0.3), [Vector2(0.02, 0.0), Vector2(0.05, 0.03), Vector2(0.0, 0.06)], METAL, 8)

	# ---- Plantas frondosas.
	var count := int(MeshKit.pick(16, 22, 26))
	var placed := []
	var tries := 0
	while placed.size() < count and tries < 600:
		tries += 1
		var a := rng.randf() * TAU
		var dd := sqrt(rng.randf()) * R * 0.76
		var h := rng.randf_range(0.5, 1.2)
		var p := Vector3(cos(a) * dd, 0.78, sin(a) * dd)
		if dd < 1.1 or (absf(p.x) < 0.75 and p.z > 0.0):
			continue
		var ok := true
		for q: Vector3 in placed:
			if q.distance_to(p) < 0.75:
				ok = false
		if not ok:
			continue
		var kind := placed.size() % 4
		# Las altas, hacia el centro; cerca del cristal, más bajas.
		var room := sqrt(maxf(R * R - dd * dd, 0.0)) - 0.2
		if kind == 2:
			h = minf(h, room / 2.2)
		else:
			h = minf(h, room / 1.5)
		if h < 0.3:
			continue
		placed.append(p)
		_plant(k, p, h, kind, rng, seed_value * 31 + placed.size())
	for i in int(MeshKit.pick(10, 20, 32)):
		var a := rng.randf() * TAU
		var dd := sqrt(rng.randf()) * R * 0.86
		var p := Vector3(cos(a) * dd, 0.78, sin(a) * dd)
		if absf(p.x) < 0.6 and p.z > 0.0:
			continue
		mt.rock(Transform3D(Basis.from_scale(Vector3(1, 0.6, 1)), p), rng.randf_range(0.12, 0.26), 0.3, seed_value + 200 + i, BaseModels.LEAF.lerp(BaseModels.LEAF_LIGHT, rng.randf()).darkened(0.1), 1)

	# ---- Cristal y armazón geodésico (nodo "Cristal").
	var ks := ModelKit.new()
	var freq := int(MeshKit.pick(3, 4, 6))
	var t := (1.0 + sqrt(5.0)) / 2.0
	var iv := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
		Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var ifc := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	# Gira el icosaedro para dejar un vértice en el cénit.
	var tilt_b := Basis(Vector3(0, 0, 1), atan2(1.0, t))
	var edges := {}
	var nodes := {}
	for f in ifc:
		var A: Vector3 = tilt_b * (iv[f[0]] as Vector3).normalized()
		var B: Vector3 = tilt_b * (iv[f[1]] as Vector3).normalized()
		var C: Vector3 = tilt_b * (iv[f[2]] as Vector3).normalized()
		for i in freq:
			for j in freq - i:
				var tris := [[Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i, j + 1)]]
				if i + j < freq - 1:
					tris.append([Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)])
				for tr in tris:
					var pts := []
					var masks := []
					var above := false
					for q: Vector2i in tr:
						var v := (A * float(freq - q.x - q.y) + B * float(q.x) + C * float(q.y)).normalized()
						if v.y > 0.02:
							above = true
						else:
							v = Vector3(v.x, 0, v.z).normalized()
						pts.append(v * R)
						masks.append((1 if q.y == 0 else 0) | (2 if q.x == 0 else 0) | (4 if q.x + q.y == freq else 0))
					if not above:
						continue
					var pa: Vector3 = pts[0]
					var pb: Vector3 = pts[1]
					var pc: Vector3 = pts[2]
					var cen := (pa + pb + pc) / 3.0
					# Panel de cristal algo metido respecto a las barras (la esclusa tapa su zona).
					var nn := (pb - pa).cross(pc - pa).normalized()
					if nn.dot(cen) < 0.0:
						nn = -nn
					var g := BaseModels.GLASS
					var shade := ks.cristal.rand(-0.05, 0.05)
					var gc := Color(g.r + shade, g.g + shade, g.b + shade, g.a + ks.cristal.rand(-0.05, 0.07))
					ks.cristal.tri(pa.lerp(cen, 0.035), pb.lerp(cen, 0.035), pc.lerp(cen, 0.035), nn, nn, nn, gc)
					for e in 3:
						var ea: Vector3 = pts[e]
						var eb: Vector3 = pts[(e + 1) % 3]
						var ka := "%d,%d,%d" % [roundi(ea.x * 40), roundi(ea.y * 40), roundi(ea.z * 40)]
						var kb := "%d,%d,%d" % [roundi(eb.x * 40), roundi(eb.y * 40), roundi(eb.z * 40)]
						if ka == kb:
							continue
						var main: bool = (int(masks[e]) & int(masks[(e + 1) % 3])) != 0
						var key := ka + "|" + kb if ka < kb else kb + "|" + ka
						if not edges.has(key) or main:
							edges[key] = [ea, eb, main]
						nodes[ka] = ea
						nodes[kb] = eb
	var fm: MeshKit = ks.metal
	for e in edges.values():
		var ea: Vector3 = e[0]
		var eb: Vector3 = e[1]
		var main: bool = e[2]
		if main:
			fm.tube(ea, eb, R * 0.0125, METAL.darkened(0.12), 8)
		else:
			fm.tube(ea, eb, R * 0.008, METAL, 6)
	if MeshKit.medium():
		for p: Vector3 in nodes.values():
			fm.ball(p, R * 0.019, METAL_DARK, 8)
			if MeshKit.fine():
				fm.tube(p * 1.002, p * (1.0 + 0.03 / R * 1.2), R * 0.011, BOLT, 5)
	fm.ring(Transform3D.IDENTITY, R, R * 0.016, METAL_DARK, 64, 8)
	var shell := ks.build("Cristal")
	shell.position = Vector3(0, 0.7, 0)

	# ---- Esclusa de entrada (frente +Z).
	var az := R * 0.98
	var ex := _at(Vector3(0, 0, az))
	m.rbox(ex * _at(Vector3(0, 1.08, 0.02)), Vector3(1.62, 2.16, 1.0), 0.06, METAL, 3)
	mt.rbox(ex * _at(Vector3(0, 0.03, 0.75)), Vector3(2.0, 0.06, 1.0), 0.015, CONCRETE)
	# Costillas del túnel.
	for rz: float in [-0.38, 0.02, 0.44]:
		m.rbox(ex * _at(Vector3(0, 2.2, rz)), Vector3(1.86, 0.1, 0.12), 0.03, METAL_BAND)
		for s: float in [-1.0, 1.0]:
			m.rbox(ex * _at(Vector3(s * 0.88, 1.1, rz)), Vector3(0.1, 2.2, 0.12), 0.03, METAL_BAND)
			_rivets(m, ex * Vector3(s * 0.935, 0.15, rz), ex * Vector3(s * 0.935, 2.1, rz), 10, 0.016)
			m.rbox(ex * _at(Vector3(s * 0.88, 0.05, rz)), Vector3(0.2, 0.1, 0.2), 0.02, METAL_DARK)
		_rivets(m, ex * Vector3(-0.8, 2.255, rz), ex * Vector3(0.8, 2.255, rz), 9, 0.016)
	# Ojos de buey laterales y paneles.
	for s: float in [-1.0, 1.0]:
		var sx := ModelKit.wall_xf(ex * Vector3(s * 0.815, 1.3, 0.22), Vector3(s, 0, 0))
		m.ring(sx * _at(Vector3.ZERO, Vector3(90, 0, 0)), 0.17, 0.03, METAL_BAND, 20, 6)
		k.luz(WARM, 1.5).tube(sx * Vector3(0, 0, -0.01), sx * Vector3(0, 0, 0.012), 0.16, WARM, 20)
		if MeshKit.fine():
			for i in 8:
				var a := TAU * i / 8.0
				m.ball(sx * Vector3(cos(a) * 0.17, sin(a) * 0.17, 0.028), 0.012, BOLT, 6)
		m.rbox(sx * _at(Vector3(0, -0.6, 0.008)), Vector3(0.3, 0.5, 0.02), 0.01, METAL.darkened(0.1), 1)
		# Tubos de servicio.
		m.pipe([ex * Vector3(s * 0.86, 0.06, -0.2), ex * Vector3(s * 0.86, 1.9, -0.2), ex * Vector3(s * 0.7, 2.3, -0.2), ex * Vector3(s * 0.7, 2.3, -0.5)], 0.035, PIPE if s > 0.0 else PAINT, 8)
	# Techo: rejilla y baliza.
	m.rbox(ex * _at(Vector3(0, 2.2, 0.23)), Vector3(0.7, 0.06, 0.26), 0.015, METAL_DARK)
	for i in 6:
		m.rbox(ex * _at(Vector3(-0.25 + i * 0.1, 2.235, 0.23)), Vector3(0.03, 0.012, 0.2), 0.003, BLACK, 1)
	m.tube(ex * Vector3(0.6, 2.2, 0.23), ex * Vector3(0.6, 2.3, 0.23), 0.06, METAL_BAND, 10, 0.01)
	k.luz(PAINT, 2.5).ball(ex * Vector3(0.6, 2.34, 0.23), 0.06, PAINT, 10)
	# Marco de la puerta, hojas correderas con cristal, franja luminosa.
	var dz := 0.525
	m.rbox(ex * _at(Vector3(0, 1.0, dz - 0.02)), Vector3(1.3, 1.9, 0.06), 0.01, BLACK, 1)
	m.rbox(ex * _at(Vector3(0, 1.98, dz)), Vector3(1.5, 0.2, 0.12), 0.03, METAL_BAND)
	for s: float in [-1.0, 1.0]:
		m.rbox(ex * _at(Vector3(s * 0.69, 1.0, dz)), Vector3(0.14, 1.96, 0.12), 0.03, METAL_BAND)
		_rivets(m, ex * Vector3(s * 0.69, 0.15, dz + 0.062), ex * Vector3(s * 0.69, 1.85, dz + 0.062), 9, 0.014)
		var lf := ex * _at(Vector3(s * 0.31, 0.95, dz + 0.015))
		m.rbox(lf * _at(Vector3(0, -0.6, 0)), Vector3(0.6, 0.62, 0.06), 0.02, METAL)
		m.rbox(lf * _at(Vector3(0, -0.6, 0.032)), Vector3(0.46, 0.46, 0.012), 0.008, METAL.darkened(0.1), 1)
		m.rbox(lf * _at(Vector3(0, 0.86, 0)), Vector3(0.6, 0.14, 0.06), 0.02, METAL)
		for e: float in [-1.0, 1.0]:
			m.rbox(lf * _at(Vector3(e * 0.265, 0.25, 0)), Vector3(0.07, 1.1, 0.06), 0.02, METAL)
		k.cristal.rbox(lf * _at(Vector3(0, 0.25, 0)), Vector3(0.48, 1.1, 0.02), 0.004, BaseModels.GLASS.lightened(0.2), 1)
		m.rbox(lf * _at(Vector3(-s * 0.2, -0.1, 0.04)), Vector3(0.03, 0.34, 0.03), 0.008, METAL_DARK, 1)
		for j in 5:
			m.rbox(lf * _at(Vector3(-0.24 + j * 0.12, -0.86, 0.034)), Vector3(0.12, 0.08, 0.008), 0.002, PAINT if j % 2 == 0 else BLACK, 1)
	m.rbox(ex * _at(Vector3(0, 0.95, dz + 0.05)), Vector3(0.025, 1.84, 0.02), 0.005, BLACK, 1)
	k.luz(GLOW, 2.2).rbox(ex * _at(Vector3(0, 1.98, dz + 0.062)), Vector3(1.0, 0.07, 0.012), 0.004, GLOW, 1)
	# Teclado de acceso.
	m.rbox(ex * _at(Vector3(0.69, 1.2, dz + 0.075)), Vector3(0.11, 0.22, 0.04), 0.01, BLACK)
	k.luz(GREEN_LED, 2.5).rbox(ex * _at(Vector3(0.69, 1.27, dz + 0.097)), Vector3(0.07, 0.04, 0.008), 0.003, GREEN_LED, 1)
	for i in 3:
		for j in 3:
			m.rbox(ex * _at(Vector3(0.665 + i * 0.025, 1.21 - j * 0.03, dz + 0.097)), Vector3(0.018, 0.02, 0.008), 0.003, METAL, 1)
	# Rampa con franjas y pasamanos.
	m.rbox(ex * _at(Vector3(0, 0.07, 0.86), Vector3(8, 0, 0)), Vector3(1.3, 0.04, 0.7), 0.01, METAL_DARK)
	for i in 6:
		m.rbox(ex * _at(Vector3(0, 0.07, 0.86), Vector3(8, 0, 0)) * _at(Vector3(0, 0.022, -0.28 + i * 0.11)), Vector3(1.2, 0.012, 0.03), 0.004, PAINT if i % 2 == 0 else METAL_BAND, 1)
	for s: float in [-1.0, 1.0]:
		m.pipe([ex * Vector3(s * 0.78, 0.05, 1.18), ex * Vector3(s * 0.78, 0.95, 1.18), ex * Vector3(s * 0.78, 0.95, 0.56)], 0.026, PAINT, 8)
		m.tube(ex * Vector3(s * 0.78, 0.5, 1.18), ex * Vector3(s * 0.78, 0.5, 0.56), 0.016, PAINT, 6)

	var root := k.build("Cupula")
	root.add_child(shell)
	return root


# ================================================================ CONSOLA DE REPARACIÓN

## Consola de reparación de pie: pantalla inclinada luminosa (mira a -Z), teclado, botones, cables y pie.
static func console() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.metal
	var dark := Color(0.2, 0.22, 0.26)
	var shell := Color(0.5, 0.54, 0.6)
	# Pie: placa, pernos y columna.
	m.rbox(_at(Vector3(0, 0.03, 0.03)), Vector3(0.86, 0.06, 0.6), 0.02, METAL_BAND)
	if MeshKit.fine():
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				m.tube(Vector3(sx * 0.36, 0.06, 0.03 + sz * 0.23), Vector3(sx * 0.36, 0.085, 0.03 + sz * 0.23), 0.028, BOLT, 6)
				m.tube(Vector3(sx * 0.36, 0.06, 0.03 + sz * 0.23), Vector3(sx * 0.36, 0.1, 0.03 + sz * 0.23), 0.012, METAL, 6)
	m.rbox(_at(Vector3(0, 0.1, 0.04)), Vector3(0.62, 0.1, 0.42), 0.03, dark)
	m.rbox(_at(Vector3(0, 0.48, 0.06)), Vector3(0.5, 0.72, 0.3), 0.04, shell, 3)
	for s: float in [-1.0, 1.0]:
		m.rbox(_at(Vector3(s * 0.26, 0.48, 0.06)), Vector3(0.04, 0.6, 0.2), 0.015, dark)
		for i in 5:
			m.rbox(_at(Vector3(s * 0.283, 0.3 + i * 0.09, 0.06)), Vector3(0.012, 0.035, 0.16), 0.004, BLACK, 1)
	# Frente del pie: rejilla, portezuela y franja de aviso.
	var pf := ModelKit.wall_xf(Vector3(0, 0.48, -0.09), Vector3(0, 0, -1))
	m.rbox(pf * _at(Vector3(0, -0.02, 0.008)), Vector3(0.4, 0.56, 0.02), 0.01, shell.darkened(0.12))
	_louvre(m, pf * _at(Vector3(0, 0.1, 0.012)), 0.3, 0.2, 6, dark)
	m.rbox(pf * _at(Vector3(0, -0.17, 0.022)), Vector3(0.32, 0.2, 0.012), 0.006, shell.lightened(0.05), 1)
	m.rbox(pf * _at(Vector3(0.11, -0.17, 0.032)), Vector3(0.02, 0.07, 0.012), 0.004, BOLT, 1)
	for i in 7:
		m.rbox(pf * _at(Vector3(-0.168 + i * 0.056, 0.28, 0.02)), Vector3(0.056, 0.035, 0.008), 0.002, PAINT if i % 2 == 0 else BLACK, 1)
	_rivets(m, pf * Vector3(-0.18, -0.28, 0.02), pf * Vector3(0.18, -0.28, 0.02), 5, 0.01)
	# Cuello y cabezal con mesa de teclado inclinada.
	m.rbox(_at(Vector3(0, 0.86, 0.08)), Vector3(0.42, 0.1, 0.24), 0.03, dark)
	m.rbox(_at(Vector3(0, 0.93, 0.0), Vector3(-12, 0, 0)), Vector3(1.0, 0.12, 0.56), 0.035, shell, 3)
	m.rbox(_at(Vector3(0, 0.9, 0.0), Vector3(-12, 0, 0)), Vector3(1.02, 0.03, 0.58), 0.012, dark, 1)
	var kb := _at(Vector3(0, 0.99, 0.0), Vector3(-12, 0, 0))
	# Teclado.
	m.rbox(kb * _at(Vector3(-0.12, 0.004, -0.1)), Vector3(0.6, 0.012, 0.25), 0.005, BLACK, 1)
	var kcols := int(MeshKit.pick(7, 10, 13))
	for r in 4:
		for c in kcols:
			if r == 3 and c > 2 and c < kcols - 3:
				continue
			var kc := Color(0.82, 0.83, 0.85) if (r + c * 3) % 7 != 0 else PAINT
			k.mate.rbox(kb * _at(Vector3(-0.4 + (c + 0.5) * 0.56 / kcols + r * 0.006, 0.018, 0.0 - r * 0.058)), Vector3(0.56 / kcols - 0.008, 0.02, 0.046), 0.007, k.mate.vary(kc, 0.02), 1)
	k.mate.rbox(kb * _at(Vector3(-0.12, 0.018, -0.174)), Vector3(0.56 * (kcols - 6.4) / kcols, 0.02, 0.046), 0.007, Color(0.82, 0.83, 0.85), 1)
	# Botonera derecha: seta de emergencia, pulsadores luminosos, palanca y dial.
	m.rbox(kb * _at(Vector3(0.34, 0.004, -0.08)), Vector3(0.26, 0.012, 0.36), 0.005, dark, 1)
	m.tube(kb * Vector3(0.39, 0.0, -0.2), kb * Vector3(0.39, 0.03, -0.2), 0.05, PAINT, 16, 0.006)
	m.lathe(kb * _at(Vector3(0.39, 0.03, -0.2)), [Vector2(0.02, 0.0), Vector2(0.044, 0.012), Vector2(0.04, 0.03), Vector2(0.0, 0.04)], ACCENT, 16, true)
	var bl := [GREEN_LED, WARM, GLOW, RED_LED]
	for i in 4:
		var bc: Color = bl[i]
		var bp := Vector3(0.26 + (i % 2) * 0.075, 0.0, -0.06 + (i / 2) * 0.075)
		m.tube(kb * bp, kb * (bp + Vector3(0, 0.02, 0)), 0.03, METAL_BAND, 12, 0.005)
		k.luz(bc, 2.2).tube(kb * (bp + Vector3(0, 0.02, 0)), kb * (bp + Vector3(0, 0.032, 0)), 0.022, bc, 12, 0.004)
	m.tube(kb * Vector3(0.42, 0.0, -0.02), kb * Vector3(0.42, 0.02, -0.02), 0.035, BOLT, 12, 0.005)
	m.tube(kb * Vector3(0.42, 0.02, -0.02), kb * Vector3(0.44, 0.12, -0.04), 0.01, METAL, 6)
	m.ball(kb * Vector3(0.44, 0.13, -0.04), 0.025, ACCENT, 10)
	m.tube(kb * Vector3(0.3, 0.0, 0.07), kb * Vector3(0.3, 0.025, 0.07), 0.038, METAL, 14, 0.006)
	m.rbox(kb * _at(Vector3(0.3, 0.028, 0.07), Vector3(0, 40, 0)), Vector3(0.012, 0.008, 0.06), 0.003, BOLT, 1)
	m.ball(kb * Vector3(-0.45, 0.012, -0.2), 0.03, Color(0.15, 0.3, 0.5), 12)
	m.ring(kb * _at(Vector3(-0.45, 0.006, -0.2)), 0.034, 0.008, METAL_BAND, 12, 5)
	# Ranura de tarjeta y altavoz.
	m.rbox(kb * _at(Vector3(-0.45, 0.004, -0.08)), Vector3(0.05, 0.012, 0.12), 0.004, BLACK, 1)
	for i in 4:
		m.rbox(kb * _at(Vector3(-0.47 + i * 0.014, 0.008, 0.06)), Vector3(0.006, 0.01, 0.1), 0.002, BLACK, 1)
	# Remaches del cabezal y asas laterales.
	_rivets(m, kb * Vector3(-0.47, 0.0, 0.25), kb * Vector3(0.47, 0.0, 0.25), 12, 0.01, BOLT)
	_rivets(m, kb * Vector3(-0.47, 0.0, -0.255), kb * Vector3(0.47, 0.0, -0.255), 12, 0.01, BOLT)
	for s: float in [-1.0, 1.0]:
		m.pipe([kb * Vector3(s * 0.5, -0.06, -0.16), kb * Vector3(s * 0.56, -0.06, -0.16), kb * Vector3(s * 0.56, -0.06, 0.12), kb * Vector3(s * 0.5, -0.06, 0.12)], 0.016, METAL, 8)
	# Carcasa de la pantalla: inclinada, cara luminosa hacia -Z.
	var sc := _at(Vector3(0, 1.16, 0.2), Vector3(26, 0, 0))
	m.rbox(sc, Vector3(0.98, 0.48, 0.1), 0.035, shell, 3)
	m.rbox(sc * _at(Vector3(0, 0, 0.055)), Vector3(0.8, 0.36, 0.05), 0.02, dark)
	m.rbox(sc * _at(Vector3(0, 0.0, -0.047)), Vector3(0.9, 0.42, 0.02), 0.008, BLACK, 1)
	k.luz(SCREEN, 2.0).rbox(sc * _at(Vector3(-0.12, 0.0, -0.056)), Vector3(0.6, 0.36, 0.012), 0.006, SCREEN, 1)
	# Contenido de la pantalla: barras y gráfica en otro tono.
	var ui: MeshKit = k.luz(Color(1.0, 0.9, 0.6), 2.6)
	for i in 5:
		ui.rbox(sc * _at(Vector3(0.1 - (0.34 - i * 0.045) * 0.5 + 0.0, 0.13 - i * 0.045, -0.064)), Vector3(0.34 - i * 0.045, 0.018, 0.004), 0.001, Color.WHITE, 1)
	var bars := [0.05, 0.09, 0.07, 0.13, 0.1, 0.16, 0.12]
	for i in bars.size():
		var bh: float = bars[i]
		ui.rbox(sc * _at(Vector3(0.12 - i * 0.04, -0.15 + bh * 0.5, -0.064)), Vector3(0.026, bh, 0.004), 0.001, Color.WHITE, 1)
	ui.rbox(sc * _at(Vector3(-0.12, -0.165, -0.064)), Vector3(0.56, 0.006, 0.004), 0.001, Color.WHITE, 1)
	for i in 3:
		ui.ring(sc * _at(Vector3(-0.3, 0.07, -0.064), Vector3(90, 0, 0)), 0.03 + i * 0.03, 0.004, Color.WHITE, 24, 4)
	# Pantallas auxiliares e indicadores a la derecha (vista desde -Z: lado -X).
	k.luz(GLOW, 2.2).rbox(sc * _at(Vector3(0.32, 0.1, -0.056)), Vector3(0.2, 0.14, 0.012), 0.005, GLOW, 1)
	m.rbox(sc * _at(Vector3(0.32, -0.02, -0.056)), Vector3(0.2, 0.03, 0.012), 0.004, dark, 1)
	var st := [GREEN_LED, GREEN_LED, WARM, RED_LED, GLOW]
	for i in 5:
		var lc: Color = st[i]
		k.luz(lc, 2.4).ball(sc * Vector3(0.24 + i * 0.04, -0.08, -0.058), 0.012, lc, 8)
	for i in 3:
		m.tube(sc * Vector3(0.25 + i * 0.07, -0.15, -0.055), sc * Vector3(0.25 + i * 0.07, -0.15, -0.075), 0.022, METAL, 12, 0.004)
		m.rbox(sc * _at(Vector3(0.25 + i * 0.07, -0.15, -0.078), Vector3(0, 0, 30.0 + i * 55.0)), Vector3(0.006, 0.035, 0.006), 0.002, BOLT, 1)
	# Marco de la pantalla, remaches y visera.
	for s: float in [-1.0, 1.0]:
		m.rbox(sc * _at(Vector3(0, s * 0.215, -0.05)), Vector3(0.94, 0.03, 0.03), 0.01, dark, 1)
		m.rbox(sc * _at(Vector3(s * 0.455, 0, -0.05)), Vector3(0.03, 0.42, 0.03), 0.01, dark, 1)
		_rivets(m, sc * Vector3(-0.44, s * 0.215, -0.066), sc * Vector3(0.44, s * 0.215, -0.066), 10, 0.008, METAL)
	m.rbox(sc * _at(Vector3(0, 0.25, -0.07), Vector3(-10, 0, 0)), Vector3(1.0, 0.025, 0.16), 0.01, dark)
	# Trasera: aletas de refrigeración, bisagra y soporte.
	for i in 9:
		m.rbox(sc * _at(Vector3(-0.32 + i * 0.08, 0, 0.09)), Vector3(0.02, 0.3, 0.03), 0.006, METAL_BAND, 1)
	m.tube(Vector3(-0.3, 0.96, 0.26), Vector3(0.3, 0.96, 0.26), 0.03, dark, 10, 0.008)
	for s: float in [-1.0, 1.0]:
		m.rbox(_at(Vector3(s * 0.22, 0.99, 0.25), Vector3(26, 0, 0)), Vector3(0.06, 0.16, 0.06), 0.015, dark)
	# Antena y baliza.
	m.tube(sc * Vector3(-0.42, 0.24, 0.02), sc * Vector3(-0.42, 0.5, 0.02), 0.008, BOLT, 6)
	m.ball(sc * Vector3(-0.42, 0.5, 0.02), 0.016, BOLT, 6)
	m.tube(sc * Vector3(0.4, 0.24, 0.02), sc * Vector3(0.4, 0.28, 0.02), 0.03, METAL_BAND, 10, 0.006)
	k.luz(SCREEN, 3.0).ball(sc * Vector3(0.4, 0.3, 0.02), 0.028, SCREEN, 10)
	# Cables: de la trasera al suelo y conducto hasta la pantalla.
	var cab := [BLACK, ACCENT.darkened(0.2), PAINT.darkened(0.15)]
	for i in 3:
		var cx := -0.14 + i * 0.14
		var cc: Color = cab[i]
		m.lathe(MeshKit.along(Vector3(cx, 0.3, 0.2), Vector3(cx, 0.3, 0.26)), [Vector2(0.032, 0.0), Vector2(0.032, 0.03), Vector2(0.02, 0.055), Vector2(0.0, 0.055)], METAL_BAND, 10)
		m.pipe([Vector3(cx, 0.3, 0.23), Vector3(cx, 0.28, 0.36), Vector3(cx * 1.3, 0.05, 0.42), Vector3(cx * 2.2, 0.022, 0.6), Vector3(cx * 3.0 + 0.1, 0.022, 0.85)], 0.018, cc, 8)
	for s: float in [-1.0, 1.0]:
		m.pipe([Vector3(s * 0.12, 0.62, 0.21), Vector3(s * 0.12, 0.62, 0.245), Vector3(s * 0.12, 0.9, 0.245), Vector3(s * 0.12, 0.99, 0.31), sc * Vector3(s * 0.12, -0.08, 0.07)], 0.016, BLACK, 8)
		m.rbox(_at(Vector3(s * 0.12, 0.62, 0.215)), Vector3(0.06, 0.06, 0.02), 0.008, METAL_BAND, 1)
		m.rbox(_at(Vector3(s * 0.12, 0.8, 0.235)), Vector3(0.07, 0.03, 0.05), 0.008, METAL_BAND, 1)
	# Herramienta colgada en el lateral.
	m.rbox(_at(Vector3(-0.275, 0.62, 0.06)), Vector3(0.02, 0.04, 0.1), 0.006, METAL_BAND, 1)
	m.rbox(_at(Vector3(-0.292, 0.5, 0.06)), Vector3(0.014, 0.26, 0.035), 0.006, METAL, 1)
	m.ring(_at(Vector3(-0.292, 0.36, 0.06), Vector3(0, 0, 90)), 0.03, 0.012, METAL, 10, 5)
	return k.build("Consola")

