class_name CharacterModels
extends RefCounted
## Modelo de alto detalle del personaje: un astronauta-granjero. Usa las piezas de piel de VehicleModels.

const UP := Vector3.UP
const SUIT := Color(0.95, 0.5, 0.15)
const HELMET := Color(0.92, 0.94, 0.96)
const VISOR := Color(0.2, 0.7, 1.0)
const PACK := Color(0.3, 0.32, 0.36)
const STEEL := Color(0.62, 0.65, 0.7)
const LEATHER := Color(0.45, 0.3, 0.18)
const BOLT := Color(0.3, 0.31, 0.35)


## Anillo horizontal de sección casi elíptica (torso).
static func _ring(y: float, hw: float, hd: float, n: int, zc := 0.0) -> PackedVector3Array:
	var r := PackedVector3Array()
	for i in n:
		var a := TAU * i / n
		var c := cos(a)
		var s := sin(a)
		r.append(Vector3(hw * signf(c) * pow(absf(c), 0.85), y, zc + hd * signf(s) * pow(absf(s), 0.85)))
	return r


## Índice fraccionario de la sección que está a la altura y.
static func _sy(secs: Array, y: float) -> float:
	for i in secs.size() - 1:
		var a: float = (secs[i] as PackedVector3Array)[0].y
		var b: float = (secs[i + 1] as PackedVector3Array)[0].y
		if y >= a and y <= b and b > a:
			return i + (y - a) / (b - a)
	return 0.0 if y < (secs[0] as PackedVector3Array)[0].y else secs.size() - 1.0


## Tramo de brazo o pierna: tubo suave que se afina, con un ligero abombado.
static func _limb(m: MeshKit, a: Vector3, b: Vector3, r0: float, r1: float, col: Color, sides := 20, bulge := 0.0) -> void:
	var l := a.distance_to(b)
	var prof := [Vector2(0, 0)]
	for i in 9:
		var t := i / 8.0
		prof.append(Vector2(lerpf(r0, r1, t) + bulge * sin(t * PI), t * l))
	prof.append(Vector2(0, l))
	m.lathe(MeshKit.along(a, b), prof, col, sides, true)


## Bolsillo con solapa y botón apoyado en un marco (X ancho, Y hacia fuera, Z arriba).
static func _pouch(k: ModelKit, xf: Transform3D, size: Vector3, col: Color) -> void:
	k.mate.rbox(xf * MeshKit.at(Vector3(0, size.y * 0.5, 0)), Vector3(size.x, size.y, size.z), minf(size.y, size.x) * 0.3, col, 2)
	k.mate.rbox(xf * MeshKit.at(Vector3(0, size.y * 0.62, size.z * 0.3)), Vector3(size.x * 1.06, size.y * 0.9, size.z * 0.46), size.y * 0.25, col.darkened(0.15), 2)
	VehicleModels._bolt(k.metal, xf * Vector3(0, size.y * 1.05, size.z * 0.16), xf.basis.y.normalized(), size.x * 0.1, Color(0.8, 0.7, 0.35), 8)


## Astronauta-granjero de 1,8 m, de pie en y = 0 y mirando hacia -Z.
static func character() -> Node3D:
	var k := ModelKit.new()
	var m: MeshKit = k.mate
	var mt: MeshKit = k.metal
	var suit := SUIT
	var suit_d := SUIT.darkened(0.2)
	var white := HELMET
	var glove := Color(0.27, 0.29, 0.33)
	var boot := Color(0.84, 0.85, 0.88)
	var sole := Color(0.14, 0.14, 0.16)
	var I := Transform3D.IDENTITY

	# Torso: piel suave con costuras laterales, cremallera, cinturón y arnés.
	var tn := 40
	var raw := []
	for d in [[0.74, 0.15, 0.12], [0.8, 0.2, 0.15], [0.9, 0.2, 0.148], [1.04, 0.222, 0.162], [1.18, 0.243, 0.175], [1.275, 0.225, 0.16], [1.335, 0.16, 0.13]]:
		raw.append(_ring(d[0], d[1], d[2], tn))
	var torso: Array = MeshKit.resample(raw, 5)
	m.loft(I, torso, suit, true, func(s: int, i: int) -> Color: return suit_d if (i == 0 or i == tn - 1 or i == tn / 2 - 1 or i == tn / 2) and s > 4 else suit)
	VehicleModels._seam(m, torso, _sy(torso, 0.95), 30, _sy(torso, 1.31), 30, 0.009, 0.006, STEEL.darkened(0.2))
	mt.rbox(VehicleModels._sxf(torso, _sy(torso, 1.29), 30, 0.012), Vector3(0.022, 0.014, 0.04), 0.005, STEEL, 1)
	VehicleModels._plate(m, torso, _sy(torso, 0.855), _sy(torso, 0.925), 0, tn, 0.014, LEATHER)
	mt.rbox(VehicleModels._sxf(torso, _sy(torso, 0.89), 30, 0.02), Vector3(0.085, 0.016, 0.075), 0.01, Color(0.85, 0.72, 0.3), 2)
	mt.rbox(VehicleModels._sxf(torso, _sy(torso, 0.89), 30, 0.03), Vector3(0.045, 0.01, 0.04), 0.004, Color(0.6, 0.5, 0.2), 1)
	for u: float in [3.0, 8.0, 12.0, 17.0, 23.0, 27.0, 33.0, 37.0]:
		m.rbox(VehicleModels._sxf(torso, _sy(torso, 0.89), u, 0.018), Vector3(0.022, 0.012, 0.085), 0.004, LEATHER.darkened(0.25), 1)
	# Bolsillos del cinturón, paleta de mano y bolsa de semillas.
	for u: float in [25.3, 34.7, 21.4, 38.6]:
		_pouch(k, VehicleModels._sxf(torso, _sy(torso, 0.86), u, 0.012), Vector3(0.085, 0.045, 0.1), LEATHER.lightened(0.06))
	var hipx := VehicleModels._sxf(torso, _sy(torso, 0.84), 1.2, 0.02)
	m.tube(hipx * Vector3(0, 0.012, 0.03), hipx * Vector3(0, 0.014, -0.09), 0.014, BaseModels.WOOD_LIGHT, 10, 0.004)
	mt.rbox(hipx * MeshKit.at(Vector3(0, 0.014, -0.16)), Vector3(0.06, 0.008, 0.13), 0.004, STEEL, 1)
	mt.tube(hipx * Vector3(0, 0.014, -0.085), hipx * Vector3(0, 0.014, -0.105), 0.008, STEEL, 8)
	var bagx := VehicleModels._sxf(torso, _sy(torso, 0.8), 18.6, 0.03)
	m.ball(bagx * Vector3(0, 0.02, -0.02), 0.065, Color(0.74, 0.66, 0.48), 16, Vector3(0.9, 0.7, 1.15))
	m.tube(bagx * Vector3(0, 0.02, 0.04), bagx * Vector3(0, 0.02, 0.075), 0.022, Color(0.74, 0.66, 0.48).darkened(0.1), 10)
	m.ring(MeshKit.along(bagx * Vector3(0, 0.02, 0.05), bagx * Vector3(0, 0.02, 0.1)), 0.024, 0.005, LEATHER, 10, 4)
	# Arnés de la mochila y caja de control del pecho con luces, pantalla y mando.
	for uu in [[26.0, 27.5], [32.5, 34.0], [6.3, 7.8], [12.2, 13.7]]:
		VehicleModels._plate(m, torso, _sy(torso, 0.925), _sy(torso, 1.315), uu[0], uu[1], 0.01, PACK.lightened(0.05))
	VehicleModels._plate(m, torso, _sy(torso, 1.2), _sy(torso, 1.245), 24.0, 36.0, 0.013, PACK.lightened(0.05))
	var cx := VehicleModels._sxf(torso, _sy(torso, 1.1), 30, 0.0)
	mt.rbox(cx * MeshKit.at(Vector3(0, 0.03, 0)), Vector3(0.19, 0.07, 0.13), 0.02, Color(0.8, 0.82, 0.85), 3)
	k.luz(VISOR, 1.8).rbox(cx * MeshKit.at(Vector3(0.035, 0.066, 0.02)), Vector3(0.085, 0.006, 0.055), 0.003, VISOR, 1)
	for j in 3:
		k.luz([Color(0.3, 1.0, 0.4), Color(1.0, 0.8, 0.2), Color(1.0, 0.3, 0.2)][j], 2.5).lathe(cx * MeshKit.at(Vector3(-0.06, 0.064, 0.035 - j * 0.03)), [Vector2(0.01, 0), Vector2(0.01, 0.006), Vector2(0.005, 0.01), Vector2(0, 0.01)], Color.WHITE, 10)
	for j in 4:
		m.rbox(cx * MeshKit.at(Vector3(-0.005 + j * 0.027, 0.067, -0.035)), Vector3(0.018, 0.008, 0.022), 0.003, [suit, glove, glove, VISOR.darkened(0.3)][j], 1)
	mt.lathe(cx * MeshKit.at(Vector3(-0.06, 0.065, -0.035)), [Vector2(0.016, 0), Vector2(0.016, 0.01), Vector2(0.011, 0.016), Vector2(0, 0.016)], glove, 12)
	if MeshKit.fine():
		for q: Vector2 in [Vector2(-0.085, -0.055), Vector2(0.085, -0.055), Vector2(0.085, 0.055), Vector2(-0.085, 0.055)]:
			VehicleModels._bolt(mt, cx * Vector3(q.x, 0.065, q.y), cx.basis.y, 0.005)
	# Insignia: brote verde sobre disco blanco.
	var bx := VehicleModels._sxf(torso, _sy(torso, 1.165), 35.2, 0.004)
	m.lathe(bx, [Vector2(0.034, 0), Vector2(0.034, 0.005), Vector2(0.028, 0.008), Vector2(0, 0.008)], white, 16)
	m.ball(bx * Vector3(-0.011, 0.01, 0.01), 0.014, BaseModels.LEAF, 10, Vector3(1, 0.35, 0.6))
	m.ball(bx * Vector3(0.011, 0.01, 0.012), 0.014, BaseModels.LEAF_LIGHT, 10, Vector3(1, 0.35, 0.6))
	m.rbox(bx * MeshKit.at(Vector3(0, 0.01, -0.008)), Vector3(0.005, 0.004, 0.026), 0.001, BaseModels.LEAF, 1)
	# Tubos del traje: de la caja del pecho a la mochila, rodeando los costados.
	for sx: float in [-1.0, 1.0]:
		var hose := Color(0.82, 0.84, 0.88) if sx > 0.0 else VISOR.darkened(0.25)
		var pts := [cx * Vector3(0.07 * sx, 0.03, -0.06), cx * Vector3(0.1 * sx, 0.035, -0.11), Vector3(0.2 * sx, 0.99, -0.13), Vector3(0.262 * sx, 0.98, 0.0), Vector3(0.21 * sx, 1.0, 0.15), Vector3(0.15 * sx, 1.02, 0.2)]
		m.pipe(pts, 0.017, hose, 10)
		for j in pts.size() - 1:
			var pa: Vector3 = pts[j]
			var pb: Vector3 = pts[j + 1]
			for t: float in [0.3, 0.7]:
				m.ring(MeshKit.along(pa.lerp(pb, t), pb), 0.018, 0.005, hose.darkened(0.25), 10, 4)
		mt.tube(cx * Vector3(0.07 * sx, 0.03, -0.075), cx * Vector3(0.07 * sx, 0.03, -0.05), 0.024, STEEL, 10, 0.004)

	# Cuello metálico y casco con franja, visor luminoso, orejeras, foco y antena.
	mt.lathe(MeshKit.at(Vector3(0, 1.315, 0)), [Vector2(0.185, 0), Vector2(0.2, 0.012), Vector2(0.2, 0.04), Vector2(0.185, 0.055), Vector2(0.17, 0.06)], STEEL, 36)
	mt.ring(MeshKit.at(Vector3(0, 1.342, 0)), 0.202, 0.008, VISOR.darkened(0.2), 36, 5)
	if MeshKit.fine():
		for j in 18:
			var a := TAU * (j + 0.5) / 18.0
			VehicleModels._bolt(mt, Vector3(cos(a) * 0.2, 1.327, sin(a) * 0.2), Vector3(cos(a), 0, sin(a)), 0.007, BOLT)
	var hn := 48
	var hc := Vector3(0, 1.53, 0)
	var head := VehicleModels._sphere_secs(hc, 0.285, hn, 26)
	mt.loft(I, head, white, true, func(s: int, i: int) -> Color: return suit if s >= 19 and ((i >= 11 and i <= 12) or (i >= 35 and i <= 36)) else white)
	var strips := 12
	for r in strips:
		var sa := lerpf(10.0, 17.4, float(r) / strips)
		var sb := lerpf(10.0, 17.4, float(r + 1) / strips)
		var t := ((sa + sb) * 0.5 - 13.7) / 3.7
		var half := 6.8 * pow(1.0 - pow(absf(t), 3.0), 1.0 / 3.0)
		VehicleModels._plate(mt, head, sa - (0.4 if r == 0 else 0.0), sb + (0.4 if r == strips - 1 else 0.0), 36.0 - half - 0.55, 36.0 + half + 0.55, 0.012, Color(0.2, 0.22, 0.26))
		VehicleModels._plate(k.luz(VISOR, 1.5), head, sa, sb, 36.0 - half, 36.0 + half, 0.02, VISOR)
	VehicleModels._plate(k.luz(Color(0.75, 0.95, 1.0), 2.2), head, 14.9, 16.1, 38.9, 41.0, 0.026, Color.WHITE)
	VehicleModels._plate(k.luz(Color(0.75, 0.95, 1.0), 2.2), head, 13.9, 14.5, 40.4, 41.4, 0.026, Color.WHITE)
	VehicleModels._seam(mt, head, 4.0, 0, 4.0, hn, 0.008, 0.006, STEEL)
	for sx: float in [-1.0, 1.0]:
		var ex := MeshKit.at(hc + Vector3(0.27 * sx, -0.02, 0.02), Vector3(0, 0, -90 * sx))
		mt.lathe(ex, [Vector2(0.085, -0.02), Vector2(0.085, 0.022), Vector2(0.07, 0.036), Vector2(0.045, 0.04), Vector2(0.038, 0.05), Vector2(0, 0.05)], STEEL, 22, false, [STEEL, STEEL, STEEL, suit, suit])
		if MeshKit.fine():
			for j in 6:
				VehicleModels._bolt(mt, ex * Vector3(cos(TAU * j / 6.0) * 0.06, 0.038, sin(TAU * j / 6.0) * 0.06), ex.basis.y, 0.006)
	# Foco del casco (derecha) y antena (izquierda).
	mt.rbox(MeshKit.at(hc + Vector3(0.275, 0.1, -0.04)), Vector3(0.05, 0.06, 0.09), 0.015, PACK, 2)
	VehicleModels._lamp(k, hc + Vector3(0.28, 0.1, -0.09), Vector3(0, -0.1, -1), 0.026, Color(1.0, 0.95, 0.8), 2.5, PACK)
	mt.lathe(MeshKit.at(hc + Vector3(-0.2, 0.19, 0.06), Vector3(0, 0, 40)), [Vector2(0.03, -0.01), Vector2(0.026, 0.02), Vector2(0.012, 0.03)], STEEL, 12)
	mt.tube(hc + Vector3(-0.21, 0.2, 0.06), hc + Vector3(-0.25, 0.345, 0.08), 0.006, PACK, 6)
	k.luz(Color(1.0, 0.3, 0.2), 3.0).ball(hc + Vector3(-0.252, 0.352, 0.08), 0.014, Color(1.0, 0.3, 0.2), 8)

	# Mochila: cuerpo, tapa, botellas laterales, rejilla, trampilla, manta enrollada y azada pequeña.
	mt.rbox(MeshKit.at(Vector3(0, 1.05, 0.262)), Vector3(0.4, 0.5, 0.2), 0.05, PACK, 3)
	mt.rbox(MeshKit.at(Vector3(0, 1.27, 0.262)), Vector3(0.36, 0.09, 0.19), 0.04, PACK.lightened(0.1), 3)
	mt.rbox(MeshKit.at(Vector3(0, 1.12, 0.367)), Vector3(0.26, 0.2, 0.014), 0.006, PACK.lightened(0.12), 1)
	for j in 5:
		mt.rbox(MeshKit.at(Vector3(0, 1.05 + j * 0.035, 0.376), Vector3(30, 0, 0)), Vector3(0.22, 0.008, 0.022), 0.003, PACK.darkened(0.3), 1)
	mt.rbox(MeshKit.at(Vector3(0, 0.91, 0.367)), Vector3(0.24, 0.12, 0.014), 0.006, suit, 1)
	k.luz(Color(0.3, 1.0, 0.4), 2.5).rbox(MeshKit.at(Vector3(0.08, 0.93, 0.376)), Vector3(0.03, 0.03, 0.008), 0.004, Color.WHITE, 1)
	m.rbox(MeshKit.at(Vector3(-0.04, 0.91, 0.376)), Vector3(0.11, 0.05, 0.006), 0.003, white, 1)
	if MeshKit.fine():
		for q: Vector2 in [Vector2(-0.115, 1.035), Vector2(0.115, 1.035), Vector2(-0.115, 1.205), Vector2(0.115, 1.205), Vector2(-0.105, 0.865), Vector2(0.105, 0.865), Vector2(-0.105, 0.955), Vector2(0.105, 0.955)]:
			VehicleModels._bolt(mt, Vector3(q.x, q.y, 0.374), Vector3(0, 0, 1), 0.007)
	for sx: float in [-1.0, 1.0]:
		var tank := white if sx > 0.0 else Color(0.55, 0.75, 0.9)
		mt.tube(Vector3(0.238 * sx, 0.86, 0.27), Vector3(0.238 * sx, 1.22, 0.27), 0.052, tank, 18, 0.02)
		mt.ball(Vector3(0.238 * sx, 1.22, 0.27), 0.05, tank, 16, Vector3(1, 0.6, 1))
		mt.tube(Vector3(0.238 * sx, 1.24, 0.27), Vector3(0.238 * sx, 1.285, 0.27), 0.018, STEEL, 10, 0.003)
		mt.ring(MeshKit.at(Vector3(0.238 * sx, 1.285, 0.27)), 0.022, 0.006, suit, 12, 5)
		for y: float in [0.93, 1.14]:
			mt.ring(MeshKit.at(Vector3(0.238 * sx, y, 0.27)), 0.053, 0.007, PACK.darkened(0.2), 18, 5)
		# Manguera de la mochila al casco.
		m.pipe([Vector3(0.13 * sx, 1.3, 0.3), Vector3(0.15 * sx, 1.39, 0.3), Vector3(0.17 * sx, 1.42, 0.2)], 0.016, Color(0.82, 0.84, 0.88), 10)
		mt.tube(Vector3(0.13 * sx, 1.3, 0.3), Vector3(0.13 * sx, 1.325, 0.3), 0.022, STEEL, 10, 0.004)
		mt.ball(Vector3(0.172 * sx, 1.425, 0.19), 0.026, STEEL, 10)
	m.tube(Vector3(-0.19, 1.345, 0.315), Vector3(0.19, 1.345, 0.315), 0.055, Color(0.35, 0.5, 0.36), 18, 0.02)
	for x: float in [-0.11, 0.11]:
		m.ring(MeshKit.at(Vector3(x, 1.345, 0.315), Vector3(0, 0, 90)), 0.056, 0.007, LEATHER, 18, 5)
	m.tube(Vector3(-0.19, 1.345, 0.315), Vector3(-0.193, 1.345, 0.315), 0.03, Color(0.35, 0.5, 0.36).darkened(0.2), 12)
	var h0 := Vector3(0.16, 0.8, 0.385)
	var h1 := Vector3(-0.1, 1.3, 0.385)
	m.tube(h0, h1, 0.013, BaseModels.WOOD_LIGHT, 10, 0.003)
	mt.rbox(MeshKit.along(h0, h1) * MeshKit.at(Vector3(0, 0.0, 0.035), Vector3(0, 0, 0)), Vector3(0.09, 0.012, 0.085), 0.004, STEEL, 1)
	mt.tube(h0 + Vector3(0, 0, -0.01), h0 + Vector3(0, 0, 0.012), 0.018, STEEL, 8)
	for t: float in [0.3, 0.75]:
		m.rbox(MeshKit.at(h0.lerp(h1, t) + Vector3(0, 0, -0.004)), Vector3(0.06, 0.03, 0.03), 0.006, LEATHER, 1)
	# Propulsores pequeños bajo la mochila.
	for x: float in [-0.1, 0.1]:
		mt.lathe(MeshKit.at(Vector3(x, 0.8, 0.27), Vector3(180, 0, 0)), [Vector2(0.03, -0.01), Vector2(0.03, 0.02), Vector2(0.045, 0.05), Vector2(0.04, 0.05), Vector2(0.024, 0.015)], PACK.darkened(0.2), 14)

	for sx: float in [-1.0, 1.0]:
		# Brazo: hombrera, fuelles, antebrazo, puño metálico y guante con dedos.
		var sh := Vector3(0.262 * sx, 1.235, 0.0)
		var el := Vector3(0.355 * sx, 0.985, 0.025)
		var wr := Vector3(0.4 * sx, 0.765, -0.035)
		m.ball(sh, 0.1, suit, 20)
		mt.ball(sh + Vector3(0.02 * sx, 0.03, 0), 0.098, white, 20, Vector3(1, 0.75, 1.05))
		m.ring(MeshKit.along(sh, el) * MeshKit.at(Vector3(0, 0.09, 0)), 0.083, 0.012, suit_d, 18, 6)
		_limb(m, sh, el, 0.085, 0.072, suit, 20, 0.006)
		m.ring(MeshKit.along(sh, el) * MeshKit.at(Vector3(0, 0.15, 0)), 0.08, 0.008, white, 18, 5)
		m.ball(el, 0.076, suit_d, 16)
		for j in 3:
			m.ring(MeshKit.along(el, sh) * MeshKit.at(Vector3(0, 0.03 + j * 0.026, 0)), 0.073, 0.013, suit, 16, 6)
			m.ring(MeshKit.along(el, wr) * MeshKit.at(Vector3(0, 0.03 + j * 0.026, 0)), 0.068, 0.013, suit, 16, 6)
		_limb(m, el, wr, 0.07, 0.058, suit, 20, 0.004)
		# Panel de muñeca en el antebrazo izquierdo.
		if sx < 0.0:
			var ax := MeshKit.along(el, wr)
			mt.rbox(ax * MeshKit.at(Vector3(0.03, 0.14, 0.055)), Vector3(0.05, 0.085, 0.022), 0.008, PACK, 2)
			k.luz(VISOR, 1.8).rbox(ax * MeshKit.at(Vector3(0.03, 0.15, 0.068)), Vector3(0.036, 0.04, 0.004), 0.002, VISOR, 1)
		var hd := (wr - el).normalized()
		mt.lathe(MeshKit.along(wr - hd * 0.035, wr), [Vector2(0.056, 0), Vector2(0.066, 0.008), Vector2(0.066, 0.03), Vector2(0.058, 0.04), Vector2(0.05, 0.042)], STEEL, 18)
		mt.ring(MeshKit.along(wr - hd * 0.016, wr), 0.067, 0.006, VISOR.darkened(0.2), 18, 5)
		var H := MeshKit.along(wr, wr + hd)
		m.ball(H * Vector3(0, 0.045, 0), 0.05, glove, 16, Vector3(1.0, 1.15, 0.72))
		m.lathe(H, [Vector2(0.05, 0.0), Vector2(0.056, 0.02), Vector2(0.05, 0.04)], glove.lightened(0.08), 16, true)
		for f in 4:
			var fx := -0.036 + f * 0.024
			var fa := H * Vector3(fx, 0.075, 0.004 * sx)
			var fb := H * Vector3(fx * 1.08, 0.115, 0.014 * sx)
			var fc := H * Vector3(fx * 1.08, 0.142 - absf(f - 1.5) * 0.006, 0.03 * sx)
			m.tube(fa, fb, 0.0125, glove, 8)
			m.ball(fb, 0.013, glove.lightened(0.06), 8)
			m.tube(fb, fc, 0.0115, glove, 8)
			m.ball(fc, 0.0115, glove, 8)
		var ta := H * Vector3(0.04, 0.04, 0.01 * sx)
		var tb := H * Vector3(0.068, 0.08, 0.022 * sx)
		m.tube(ta, tb, 0.014, glove, 8)
		m.ball(tb, 0.0145, glove.lightened(0.06), 8)
		m.tube(tb, H * Vector3(0.066, 0.108, 0.034 * sx), 0.013, glove, 8)
		m.ball(H * Vector3(0.066, 0.108, 0.034 * sx), 0.013, glove, 8)
		m.rbox(H * MeshKit.at(Vector3(0, 0.045, -0.034 * sx)), Vector3(0.06, 0.05, 0.012), 0.005, suit, 1)

		# Pierna: cadera, muslo con bolsillo, rodillera, espinilla, aro del tobillo y bota.
		var hip := Vector3(0.105 * sx, 0.8, 0.0)
		var kn := Vector3(0.12 * sx, 0.485, -0.012)
		var an := Vector3(0.125 * sx, 0.2, 0.01)
		m.ball(hip, 0.112, suit, 20)
		_limb(m, hip, kn, 0.108, 0.088, suit, 22, 0.006)
		_pouch(k, Transform3D(Basis(Vector3(0, 0, -sx), Vector3(sx, 0, 0), Vector3(0, 1, 0)), Vector3(0.208 * sx, 0.63, 0.0)), Vector3(0.1, 0.035, 0.12), suit_d)
		m.ball(kn, 0.09, suit_d, 18)
		for j in 2:
			m.ring(MeshKit.along(kn, hip) * MeshKit.at(Vector3(0, 0.045 + j * 0.03, 0)), 0.09, 0.014, suit, 18, 6)
			m.ring(MeshKit.along(kn, an) * MeshKit.at(Vector3(0, 0.045 + j * 0.03, 0)), 0.084, 0.014, suit, 18, 6)
		mt.ball(kn + Vector3(0, 0, -0.06), 0.07, white, 16, Vector3(1.05, 1.15, 0.6))
		if MeshKit.fine():
			for q: Vector2 in [Vector2(-0.04, 0.03), Vector2(0.04, 0.03), Vector2(-0.04, -0.03), Vector2(0.04, -0.03)]:
				VehicleModels._bolt(mt, kn + Vector3(q.x, q.y, -0.092), Vector3(0, 0, -1), 0.006)
		_limb(m, kn, an, 0.086, 0.074, suit, 22, 0.005)
		mt.lathe(MeshKit.at(Vector3(0.125 * sx, 0.2, 0.01)), [Vector2(0.074, 0.05), Vector2(0.086, 0.04), Vector2(0.086, 0.012), Vector2(0.078, 0.0)], STEEL, 20)
		mt.ring(MeshKit.at(Vector3(0.125 * sx, 0.226, 0.01)), 0.087, 0.006, VISOR.darkened(0.2), 20, 5)
		var bxf := MeshKit.at(Vector3(0.128 * sx, 0, -0.035), Vector3(0, 7 * sx, 0))
		mt.rbox(bxf * MeshKit.at(Vector3(0, 0.12, 0.03)), Vector3(0.155, 0.17, 0.2), 0.06, boot, 3)
		mt.ball(bxf * Vector3(0, 0.085, -0.095), 0.082, boot, 18, Vector3(0.95, 0.8, 1.25))
		m.rbox(bxf * MeshKit.at(Vector3(0, 0.03, -0.025)), Vector3(0.172, 0.06, 0.345), 0.022, sole, 3)
		mt.ball(bxf * Vector3(0, 0.07, -0.135), 0.07, suit, 16, Vector3(1.0, 0.62, 0.95))
		for j in 6:
			VehicleModels._box(m, bxf * MeshKit.at(Vector3(0, 0.008, -0.17 + j * 0.058)), Vector3(0.16, 0.016, 0.03), sole.lightened(0.05))
		for j in 2:
			m.rbox(bxf * MeshKit.at(Vector3(0, 0.125 + j * 0.05, -0.06 + j * 0.02), Vector3(-35, 0, 0)), Vector3(0.158, 0.012, 0.03), 0.004, PACK, 1)
			mt.rbox(bxf * MeshKit.at(Vector3(0.079 * sx, 0.118 + j * 0.05, -0.05 + j * 0.02)), Vector3(0.008, 0.024, 0.026), 0.003, Color(0.85, 0.72, 0.3), 1)
		mt.rbox(bxf * MeshKit.at(Vector3(0, 0.1, 0.132)), Vector3(0.08, 0.1, 0.012), 0.005, suit, 1)
	return k.build("Modelo")
