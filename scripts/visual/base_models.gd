class_name BaseModels
extends RefCounted
## Modelos de la base hechos por código (bajo poligonaje, luz de día).
## Cada función devuelve un Node3D con el modelo centrado en su base (y = 0).
## Referencia visual: la ilustración de la base que eligió el autor.

# ---------------------------------------------------------------- Paleta
const GRASS := Color(0.4, 0.56, 0.27)
const GRASS_DARK := Color(0.31, 0.46, 0.23)
const DIRT := Color(0.74, 0.58, 0.4)
const DIRT_DARK := Color(0.56, 0.4, 0.27)
const CLIFF := Color(0.55, 0.3, 0.29)
const CLIFF_DARK := Color(0.4, 0.24, 0.27)
const ROCK := Color(0.55, 0.52, 0.5)
const SOIL := Color(0.3, 0.2, 0.14)
const WOOD := Color(0.5, 0.31, 0.2)
const WOOD_LIGHT := Color(0.78, 0.66, 0.5)
const ROOF := Color(0.4, 0.33, 0.31)
const METAL := Color(0.76, 0.78, 0.82)
const METAL_DARK := Color(0.4, 0.43, 0.48)
const METAL_BAND := Color(0.28, 0.3, 0.34)
const GLASS := Color(0.62, 0.88, 0.9, 0.32)
const SOLAR := Color(0.13, 0.22, 0.42)
const GLOW := Color(0.4, 0.92, 1.0)
const WARM := Color(1.0, 0.82, 0.5)
const HULL := Color(0.86, 0.88, 0.91)
const ACCENT := Color(0.78, 0.26, 0.2)
const PAD := Color(0.27, 0.28, 0.31)
const PAINT := Color(0.96, 0.76, 0.2)
const LEAF := Color(0.3, 0.6, 0.22)
const LEAF_LIGHT := Color(0.5, 0.75, 0.3)
const TYRE := Color(0.14, 0.14, 0.16)


static func _node(name: String) -> Node3D:
	var n := Node3D.new()
	n.name = name
	return n


# ---------------------------------------------------------------- Granero, silo y molino

## Granero de madera con tejado a dos aguas quebrado, portón, ventanas y paneles solares.
static func barn() -> Node3D:
	var n := _node("Granero")
	var wood := LowPoly.mat(WOOD)
	var trim := LowPoly.mat(WOOD_LIGHT)
	LowPoly.add(n, LowPoly.box(Vector3(9, 4, 6)), wood, Vector3(0, 2, 0))
	# Tejado quebrado (perfil en XY estirado a lo largo de Z) y frontones de madera.
	var roof := PackedVector2Array([Vector2(-4.9, 3.8), Vector2(-3.6, 5.9), Vector2(0, 7.2), Vector2(3.6, 5.9), Vector2(4.9, 3.8)])
	var gable := PackedVector2Array([Vector2(-4.5, 4.0), Vector2(-3.3, 5.7), Vector2(0, 6.9), Vector2(3.3, 5.7), Vector2(4.5, 4.0)])
	LowPoly.add(n, LowPoly.prism(gable, 6.0), wood)
	LowPoly.add(n, LowPoly.prism(roof, 6.6), LowPoly.mat(ROOF, 0.1, 0.7), Vector3(0, 0.15, 0))
	# Marcos claros y portón con aspa.
	for x in [-4.5, 4.5]:
		for z in [-3.0, 3.0]:
			LowPoly.add(n, LowPoly.box(Vector3(0.3, 4.0, 0.3)), trim, Vector3(x, 2, z))
	LowPoly.add(n, LowPoly.box(Vector3(9.2, 0.3, 0.25)), trim, Vector3(0, 3.9, 3.05))
	LowPoly.add(n, LowPoly.box(Vector3(3.2, 3.0, 0.2)), LowPoly.mat(WOOD.lightened(0.12)), Vector3(1.6, 1.5, 3.05))
	for a in [38.0, -38.0]:
		LowPoly.add(n, LowPoly.box(Vector3(4.0, 0.22, 0.12)), trim, Vector3(1.6, 1.5, 3.2), Vector3(0, 0, a))
	for p in [[1.6, 3.0, 3.3, 0.25], [1.6, 0.05, 3.3, 0.25]]:
		LowPoly.add(n, LowPoly.box(Vector3(3.3, p[3], 0.14)), trim, Vector3(p[0], p[1], 3.2))
	for x in [0.0, 3.2]:
		LowPoly.add(n, LowPoly.box(Vector3(0.25, 3.0, 0.14)), trim, Vector3(x, 1.5, 3.2))
	# Ventanas con luz cálida.
	var window := LowPoly.mat(WARM, 0, 0.5, 1.6)
	for p in [Vector3(-2.8, 2.2, 3.06), Vector3(-1.4, 2.2, 3.06), Vector3(0, 5.3, 3.06)]:
		LowPoly.add(n, LowPoly.box(Vector3(0.9, 0.9, 0.12)), window, p)
		LowPoly.add(n, LowPoly.box(Vector3(1.1, 0.14, 0.16)), trim, p + Vector3(0, 0.52, 0))
	for z in [-1.5, 1.2]:
		LowPoly.add(n, LowPoly.box(Vector3(0.12, 0.9, 0.9)), window, Vector3(-4.56, 2.2, z))
	# Paneles solares sobre el faldón que mira a la cámara.
	var solar := LowPoly.mat(SOLAR, 0.6, 0.25)
	for i in 3:
		var panel := LowPoly.add(n, LowPoly.box(Vector3(1.5, 0.08, 1.6)), solar, Vector3(2.3, 6.55, -2.0 + i * 1.9), Vector3(0, 0, -20))
		LowPoly.add(panel, LowPoly.box(Vector3(1.6, 0.05, 0.06)), LowPoly.mat(METAL), Vector3(0, 0.03, 0))
	# Antena parabólica.
	LowPoly.add(n, LowPoly.cyl(0.05, 0.05, 1.2, 5), LowPoly.mat(METAL_DARK), Vector3(-2.5, 7.0, -1.5))
	LowPoly.add(n, LowPoly.cyl(0.7, 0.1, 0.3, 10), LowPoly.mat(METAL), Vector3(-2.5, 7.6, -1.5), Vector3(40, 0, 20))
	return n


## Silo metálico con cúpula y franjas luminosas.
static func silo() -> Node3D:
	var n := _node("Silo")
	var metal := LowPoly.mat(METAL, 0.5, 0.45)
	LowPoly.add(n, LowPoly.cyl(1.4, 1.4, 5.6, 12), metal, Vector3(0, 2.8, 0))
	LowPoly.add(n, LowPoly.sphere(1.4, 12, true), metal, Vector3(0, 5.6, 0))
	for y in [0.4, 2.8, 5.3]:
		LowPoly.add(n, LowPoly.cyl(1.47, 1.47, 0.22, 12), LowPoly.mat(METAL_BAND, 0.5, 0.5), Vector3(0, y, 0))
	for a in [35.0, 145.0]:
		var dir := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		LowPoly.add(n, LowPoly.box(Vector3(0.3, 3.6, 0.12)), LowPoly.mat(GLOW, 0, 0.4, 2.2), dir * 1.42 + Vector3(0, 2.6, 0), Vector3(0, -a + 90, 0))
	return n


## Molino de viento sobre torre de celosía.
static func windmill() -> Node3D:
	var n := _node("Molino")
	var metal := LowPoly.mat(METAL_DARK, 0.5, 0.5)
	var top := Vector3(0, 7.5, 0)
	for c in [Vector3(-0.9, 0, -0.9), Vector3(0.9, 0, -0.9), Vector3(0.9, 0, 0.9), Vector3(-0.9, 0, 0.9)]:
		LowPoly.bar(n, c, top + c * 0.15, 0.1, metal)
	for y in [2.0, 4.2, 6.0]:
		var k: float = 1.0 - y / 7.5 * 0.85
		var ring := [Vector3(-0.9, y, -0.9) * Vector3(k, 1, k), Vector3(0.9, y, -0.9) * Vector3(k, 1, k),
			Vector3(0.9, y, 0.9) * Vector3(k, 1, k), Vector3(-0.9, y, 0.9) * Vector3(k, 1, k)]
		for i in 4:
			LowPoly.bar(n, ring[i], ring[(i + 1) % 4], 0.07, metal)
	var rotor := _node("Aspas")
	rotor.position = top + Vector3(0, 0.3, 0.45)
	n.add_child(rotor)
	LowPoly.add(rotor, LowPoly.cyl(0.25, 0.25, 0.5, 8), metal, Vector3.ZERO, Vector3(90, 0, 0))
	for i in 6:
		var blade := _node("Aspa%d" % i)
		blade.rotation_degrees = Vector3(0, 0, i * 60.0 + 12.0)
		rotor.add_child(blade)
		LowPoly.add(blade, LowPoly.box(Vector3(0.55, 2.3, 0.06)), LowPoly.mat(WOOD_LIGHT), Vector3(0, 1.45, 0.1), Vector3(0, 14, 0))
	# Veleta trasera.
	LowPoly.add(n, LowPoly.box(Vector3(0.06, 0.9, 1.2)), LowPoly.mat(WOOD_LIGHT), top + Vector3(0, 0.3, -1.1))
	return n


# ---------------------------------------------------------------- Cúpula geodésica

## Invernadero: cúpula geodésica de cristal con armazón y plantas dentro.
static func dome(radius := 4.5, seed_value := 1) -> Node3D:
	var n := _node("Cupula")
	var frame := LowPoly.mat(METAL, 0.4, 0.5)
	LowPoly.add(n, LowPoly.cyl(radius * 1.03, radius * 1.08, 0.7, 14), LowPoly.mat(METAL_DARK, 0.4, 0.6), Vector3(0, 0.35, 0))
	# Tierra y plantas del interior.
	LowPoly.add(n, LowPoly.cyl(radius * 0.94, radius * 0.94, 0.12, 14), LowPoly.mat(SOIL), Vector3(0, 0.74, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in 22:
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * radius * 0.78
		var h := rng.randf_range(0.5, 1.2)
		var p := Vector3(cos(a) * d, 0.8 + h * 0.5, sin(a) * d)
		LowPoly.add(n, LowPoly.ico(h * 0.75, 0.3, seed_value + i, Vector3(1, 0.85, 1)), LowPoly.mat(LEAF.lerp(LEAF_LIGHT, rng.randf())), p)
		if i % 3 == 0:
			LowPoly.add(n, LowPoly.sphere(0.16, 6), LowPoly.mat(Color(0.9, 0.3, 0.2)), p + Vector3(rng.randf_range(-0.3, 0.3), h * 0.5, rng.randf_range(-0.3, 0.3)))
	# Cristal y armazón: media icoesfera.
	var faces := []
	var edges := {}
	for t in LowPoly.ico_tris(radius):
		var pts := [t[0] as Vector3, t[1] as Vector3, t[2] as Vector3]
		if (pts[0].y + pts[1].y + pts[2].y) / 3.0 < radius * 0.05:
			continue
		for i in 3:
			pts[i].y = maxf(pts[i].y, 0.0)
		faces.append([pts[0], pts[1], pts[2], Vector3.ZERO])
		for i in 3:
			var a: Vector3 = pts[i]
			var b: Vector3 = pts[(i + 1) % 3]
			var ka := "%d,%d,%d" % [roundi(a.x * 50), roundi(a.y * 50), roundi(a.z * 50)]
			var kb := "%d,%d,%d" % [roundi(b.x * 50), roundi(b.y * 50), roundi(b.z * 50)]
			edges[ka + "|" + kb if ka < kb else kb + "|" + ka] = [a, b]
	var shell := _node("Cristal")
	shell.position = Vector3(0, 0.7, 0)
	n.add_child(shell)
	LowPoly.add(shell, LowPoly.mesh_from(faces), LowPoly.mat(GLASS, 0.2, 0.08))
	for e in edges.values():
		LowPoly.bar(shell, e[0], e[1], radius * 0.035, frame)
	# Puerta.
	LowPoly.add(n, LowPoly.box(Vector3(1.6, 2.0, 0.9)), LowPoly.mat(METAL, 0.4, 0.5), Vector3(0, 1.0, radius * 0.98))
	LowPoly.add(n, LowPoly.box(Vector3(1.0, 1.5, 0.1)), LowPoly.mat(GLASS.lightened(0.2), 0.2, 0.1), Vector3(0, 0.95, radius * 0.98 + 0.46))
	return n


# ---------------------------------------------------------------- Fábrica

## Humo: bolas grises que suben y se abren (pieza estática).
static func smoke(height := 5.0) -> Node3D:
	var n := _node("Humo")
	for i in 6:
		var k := float(i) / 5.0
		var puff := Color(0.72, 0.72, 0.74, lerpf(0.75, 0.15, k))
		LowPoly.add(n, LowPoly.ico(lerpf(0.45, 1.3, k), 0.25, 40 + i), LowPoly.mat(puff, 0, 1),
			Vector3(k * k * 1.6, 0.3 + k * height, sin(k * 5.0) * 0.4))
	return n


## Complejo de fábrica: nave principal con chimeneas, anexos, tuberías y ventanas encendidas.
static func factory() -> Node3D:
	var n := _node("Fabrica")
	var metal := LowPoly.mat(METAL, 0.45, 0.5)
	var dark := LowPoly.mat(METAL_DARK, 0.45, 0.55)
	var band := LowPoly.mat(METAL_BAND, 0.4, 0.6)
	var window := LowPoly.mat(WARM, 0, 0.5, 1.8)
	# Nave principal con cubierta inclinada.
	LowPoly.add(n, LowPoly.box(Vector3(8, 4, 6)), metal, Vector3(0, 2, 0))
	LowPoly.add(n, LowPoly.prism(PackedVector2Array([Vector2(-4.2, 4.0), Vector2(-4.2, 4.4), Vector2(4.2, 5.4), Vector2(4.2, 4.0)]), 6.3), dark)
	LowPoly.add(n, LowPoly.box(Vector3(8.2, 0.5, 6.2)), band, Vector3(0, 0.25, 0))
	for i in 3:
		LowPoly.add(n, LowPoly.box(Vector3(1.5, 0.7, 0.12)), window, Vector3(-2.4 + i * 2.4, 2.8, 3.02))
	LowPoly.add(n, LowPoly.box(Vector3(2.0, 2.2, 0.14)), dark, Vector3(0, 1.1, 3.03))
	LowPoly.add(n, LowPoly.box(Vector3(1.6, 0.25, 0.16)), LowPoly.mat(GLOW, 0, 0.4, 2.0), Vector3(0, 2.35, 3.04))
	# Chimeneas con franjas y humo.
	for i in 2:
		var x := -1.2 + i * 2.2
		LowPoly.add(n, LowPoly.cyl(0.5, 0.7, 5.5, 10), LowPoly.mat(METAL_DARK.lightened(0.15), 0.4, 0.6), Vector3(x, 7.4, -1.2))
		for y in [6.2, 8.6, 9.9]:
			LowPoly.add(n, LowPoly.cyl(0.62, 0.66, 0.3, 10), LowPoly.mat(Color(0.6, 0.3, 0.2)), Vector3(x, y, -1.2))
		var s := smoke(4.0 + i)
		s.position = Vector3(x, 10.2, -1.2)
		n.add_child(s)
	# Anexo izquierdo con tejado en diente de sierra.
	LowPoly.add(n, LowPoly.box(Vector3(4, 3, 5)), metal, Vector3(-6, 1.5, 0.3))
	for i in 2:
		LowPoly.add(n, LowPoly.prism(PackedVector2Array([Vector2(-1.0, 0), Vector2(-1.0, 1.1), Vector2(1.0, 0)]), 5.0), dark, Vector3(-7 + i * 2.0, 3.0, 0.3))
	for i in 2:
		LowPoly.add(n, LowPoly.box(Vector3(1.1, 0.6, 0.12)), window, Vector3(-6.9 + i * 1.8, 1.9, 2.82))
	LowPoly.add(n, LowPoly.cyl(0.35, 0.45, 2.4, 8), dark, Vector3(-7.2, 4.6, -1.4))
	# Tuberías.
	var pipe := LowPoly.mat(Color(0.55, 0.75, 0.8), 0.5, 0.4)
	LowPoly.bar(n, Vector3(4.0, 3.2, 1.5), Vector3(6.5, 3.2, 1.5), 0.35, pipe)
	LowPoly.bar(n, Vector3(6.5, 3.2, 1.5), Vector3(6.5, 0.4, 1.5), 0.35, pipe)
	LowPoly.bar(n, Vector3(4.0, 1.2, -1.5), Vector3(7.0, 1.2, -1.5), 0.3, pipe)
	return n


## Depósito cilíndrico con franja luminosa y tubería.
static func tank(height := 4.0) -> Node3D:
	var n := _node("Deposito")
	var metal := LowPoly.mat(METAL, 0.5, 0.45)
	LowPoly.add(n, LowPoly.cyl(1.5, 1.5, height, 12), metal, Vector3(0, height * 0.5 + 0.3, 0))
	LowPoly.add(n, LowPoly.sphere(1.5, 12, true), metal, Vector3(0, height + 0.3, 0))
	LowPoly.add(n, LowPoly.cyl(1.6, 1.7, 0.5, 12), LowPoly.mat(METAL_BAND, 0.4, 0.6), Vector3(0, 0.25, 0))
	LowPoly.add(n, LowPoly.cyl(1.55, 1.55, 0.3, 12), LowPoly.mat(METAL_DARK, 0.4, 0.5), Vector3(0, height * 0.75, 0))
	LowPoly.add(n, LowPoly.box(Vector3(0.35, height * 0.5, 0.12)), LowPoly.mat(GLOW, 0, 0.4, 2.2), Vector3(0, height * 0.4, 1.5))
	LowPoly.add(n, LowPoly.cyl(0.25, 0.25, 0.8, 8), LowPoly.mat(METAL_DARK, 0.4, 0.5), Vector3(0, height + 1.5, 0))
	return n


## Unidad pequeña (generador o compresor) con rejilla y luz.
static func machine() -> Node3D:
	var n := _node("Maquina")
	LowPoly.add(n, LowPoly.box(Vector3(2.0, 1.6, 1.6)), LowPoly.mat(METAL, 0.45, 0.5), Vector3(0, 0.8, 0))
	LowPoly.add(n, LowPoly.box(Vector3(2.1, 0.3, 1.7)), LowPoly.mat(METAL_BAND, 0.4, 0.6), Vector3(0, 0.15, 0))
	for i in 3:
		LowPoly.add(n, LowPoly.box(Vector3(1.3, 0.12, 0.08)), LowPoly.mat(METAL_DARK), Vector3(0, 0.6 + i * 0.3, 0.82))
	LowPoly.add(n, LowPoly.box(Vector3(0.3, 0.2, 0.1)), LowPoly.mat(GLOW, 0, 0.4, 2.5), Vector3(0.7, 1.4, 0.82))
	LowPoly.add(n, LowPoly.cyl(0.4, 0.4, 0.25, 8), LowPoly.mat(METAL_DARK, 0.4, 0.5), Vector3(-0.3, 1.72, 0))
	return n


## Centro de reparto: torreta baja con luz en lo alto.
static func hub() -> Node3D:
	var n := _node("Centro")
	LowPoly.add(n, LowPoly.cyl(2.0, 2.3, 1.6, 8), LowPoly.mat(METAL, 0.45, 0.5), Vector3(0, 0.8, 0))
	LowPoly.add(n, LowPoly.cyl(1.3, 2.0, 0.8, 8), LowPoly.mat(METAL_DARK, 0.45, 0.5), Vector3(0, 2.0, 0))
	LowPoly.add(n, LowPoly.sphere(0.5, 8), LowPoly.mat(GLOW, 0, 0.3, 3.0), Vector3(0, 2.7, 0))
	LowPoly.add(n, LowPoly.cyl(2.35, 2.4, 0.25, 8), LowPoly.mat(METAL_BAND), Vector3(0, 0.12, 0))
	return n


## Cinta transportadora entre puntos, con cajas encima.
static func conveyor(points: Array) -> Node3D:
	var n := _node("Cinta")
	var belt := LowPoly.mat(Color(0.2, 0.2, 0.23), 0.2, 0.7)
	for i in points.size() - 1:
		var a: Vector3 = points[i] + Vector3(0, 0.45, 0)
		var b: Vector3 = points[i + 1] + Vector3(0, 0.45, 0)
		var seg := LowPoly.bar(n, a, b, 0.2, belt)
		seg.scale.x = 5.5
		LowPoly.bar(n, a - Vector3(0, 0.22, 0), b - Vector3(0, 0.22, 0), 0.25, LowPoly.mat(METAL_DARK)).scale.x = 4.6
		LowPoly.add(n, LowPoly.box(Vector3(0.45, 0.4, 0.45)), LowPoly.mat(WOOD_LIGHT), (a + b) * 0.5 + Vector3(0, 0.3, 0))
	return n


## Campo de paneles solares inclinados.
static func solar_array(rows := 2, cols := 4) -> Node3D:
	var n := _node("PanelesSolares")
	var panel := LowPoly.mat(SOLAR, 0.6, 0.22)
	var frame := LowPoly.mat(METAL, 0.4, 0.5)
	for r in rows:
		for c in cols:
			var p := Vector3(c * 2.3, 0, r * 2.6)
			LowPoly.add(n, LowPoly.cyl(0.08, 0.08, 1.0, 5), frame, p + Vector3(0, 0.5, 0))
			var tilt := LowPoly.add(n, LowPoly.box(Vector3(2.0, 0.1, 1.7)), panel, p + Vector3(0, 1.05, 0), Vector3(32, 0, 0))
			LowPoly.add(tilt, LowPoly.box(Vector3(2.08, 0.06, 0.07)), frame, Vector3(0, 0.03, 0))
			LowPoly.add(tilt, LowPoly.box(Vector3(0.07, 0.06, 1.78)), frame, Vector3(0, 0.03, 0))
	return n


# ---------------------------------------------------------------- Huerto

## Planta de un cultivo: "col", "zanahoria", "maiz", "calabaza", "arbusto", "flor",
## "helecho", "brote" o "frasco" (hidropónico). "tint" cambia el color del fruto o la flor.
static func crop(kind: String, seed_value := 0, tint := Color(0, 0, 0, 0)) -> Node3D:
	var n := _node("Planta")
	var has_tint := tint.a > 0.0
	match kind:
		"calabaza":
			LowPoly.add(n, LowPoly.ico(0.34, 0.2, seed_value, Vector3(1, 0.7, 1)),
				LowPoly.mat(tint if has_tint else Color(0.9, 0.5, 0.15)), Vector3(0, 0.22, 0))
			LowPoly.add(n, LowPoly.cyl(0.03, 0.05, 0.16, 5), LowPoly.mat(LEAF), Vector3(0, 0.5, 0))
			for a in [20.0, 200.0]:
				LowPoly.add(n, LowPoly.ico(0.22, 0.3, seed_value + int(a), Vector3(1, 0.2, 1)), LowPoly.mat(LEAF),
					Vector3(cos(deg_to_rad(a)) * 0.36, 0.08, sin(deg_to_rad(a)) * 0.36))
		"arbusto":
			LowPoly.add(n, LowPoly.ico(0.36, 0.3, seed_value, Vector3(1, 0.85, 1)), LowPoly.mat(LEAF), Vector3(0, 0.32, 0))
			for i in 5:
				var a := TAU * i / 5.0 + seed_value
				LowPoly.add(n, LowPoly.sphere(0.08, 5), LowPoly.mat(tint if has_tint else Color(0.5, 0.8, 1.0), 0, 0.4, 0.5),
					Vector3(cos(a) * 0.3, 0.3 + (i % 3) * 0.12, sin(a) * 0.3))
		"flor":
			LowPoly.add(n, LowPoly.cyl(0.02, 0.03, 0.7, 4), LowPoly.mat(LEAF), Vector3(0, 0.35, 0))
			for i in 5:
				LowPoly.add(n, LowPoly.cyl(0.0, 0.13, 0.32, 4), LowPoly.mat(tint if has_tint else Color(0.75, 0.4, 1.0), 0, 0.5, 0.5),
					Vector3(0, 0.74, 0), Vector3(72, i * 72.0, 0))
			LowPoly.add(n, LowPoly.sphere(0.07, 5), LowPoly.mat(Color(1.0, 0.9, 0.5), 0, 0.5, 1.0), Vector3(0, 0.76, 0))
		"helecho":
			for i in 6:
				LowPoly.add(n, LowPoly.cyl(0.0, 0.09, 0.85, 4), LowPoly.mat(tint if has_tint else LEAF_LIGHT, 0, 0.6, 0.25),
					Vector3(0, 0.36, 0), Vector3(38, i * 60.0, 0))
		"col":
			LowPoly.add(n, LowPoly.ico(0.3, 0.25, seed_value, Vector3(1, 0.75, 1)), LowPoly.mat(LEAF_LIGHT), Vector3(0, 0.22, 0))
			LowPoly.add(n, LowPoly.ico(0.4, 0.3, seed_value + 9, Vector3(1, 0.35, 1)), LowPoly.mat(LEAF), Vector3(0, 0.1, 0))
		"zanahoria":
			LowPoly.add(n, LowPoly.cyl(0.11, 0.02, 0.3, 6), LowPoly.mat(tint if has_tint else Color(0.95, 0.5, 0.12)), Vector3(0, 0.08, 0))
			for a in [0.0, 120.0, 240.0]:
				LowPoly.add(n, LowPoly.cyl(0.0, 0.06, 0.4, 4), LowPoly.mat(LEAF), Vector3(0, 0.38, 0), Vector3(22, a, 0))
		"maiz":
			LowPoly.add(n, LowPoly.cyl(0.03, 0.05, 1.1, 5), LowPoly.mat(LEAF), Vector3(0, 0.55, 0))
			for a in [0.0, 90.0, 180.0, 270.0]:
				LowPoly.add(n, LowPoly.box(Vector3(0.1, 0.02, 0.6)), LowPoly.mat(LEAF_LIGHT), Vector3(0, 0.55 + a / 900.0, 0), Vector3(-35, a, 0))
			if has_tint:
				# Espiga del color del cultivo (trigo solar).
				LowPoly.add(n, LowPoly.cyl(0.03, 0.08, 0.4, 5), LowPoly.mat(tint, 0, 0.6, 0.3), Vector3(0, 1.2, 0))
		"frasco":
			LowPoly.add(n, LowPoly.cyl(0.26, 0.26, 0.12, 8), LowPoly.mat(METAL_DARK, 0.4, 0.5), Vector3(0, 0.06, 0))
			LowPoly.add(n, LowPoly.cyl(0.24, 0.24, 0.22, 8), LowPoly.mat(GLOW, 0, 0.3, 1.2), Vector3(0, 0.23, 0))
			LowPoly.add(n, LowPoly.ico(0.16, 0.3, seed_value), LowPoly.mat(LEAF_LIGHT), Vector3(0, 0.48, 0))
			LowPoly.add(n, LowPoly.cyl(0.2, 0.26, 0.6, 8), LowPoly.mat(GLASS, 0.2, 0.08), Vector3(0, 0.44, 0))
		_:
			for a in [0.0, 120.0, 240.0]:
				LowPoly.add(n, LowPoly.cyl(0.0, 0.07, 0.35, 4), LowPoly.mat(LEAF_LIGHT), Vector3(0, 0.17, 0), Vector3(20, a, 0))
	return n


## Aspersor con su abanico de agua.
static func sprinkler() -> Node3D:
	var n := _node("Aspersor")
	LowPoly.add(n, LowPoly.cyl(0.07, 0.1, 0.9, 6), LowPoly.mat(METAL, 0.5, 0.4), Vector3(0, 0.45, 0))
	LowPoly.add(n, LowPoly.sphere(0.14, 6), LowPoly.mat(METAL_DARK, 0.5, 0.4), Vector3(0, 0.95, 0))
	# Gotas de agua alrededor.
	var water := LowPoly.mat(Color(0.6, 0.92, 1.0, 0.7), 0, 0.2, 1.2)
	for i in 8:
		var a := TAU * i / 8.0
		var d := 0.5 + (i % 3) * 0.3
		LowPoly.add(n, LowPoly.sphere(0.05, 4), water, Vector3(cos(a) * d, 0.95 - d * 0.35, sin(a) * d))
	return n


## Bancal: marco, tierra y filas de un cultivo. "kind" como en crop().
static func crop_bed(kind: String, cols := 5, rows := 4, seed_value := 0, metal_frame := false) -> Node3D:
	var n := _node("Bancal")
	var w := cols * 0.95 + 0.5
	var d := rows * 0.95 + 0.5
	var frame := LowPoly.mat(METAL if metal_frame else WOOD.darkened(0.15), 0.3 if metal_frame else 0.0, 0.7)
	LowPoly.add(n, LowPoly.box(Vector3(w + 0.3, 0.35, d + 0.3)), frame, Vector3(0, 0.17, 0))
	LowPoly.add(n, LowPoly.box(Vector3(w, 0.12, d)), LowPoly.mat(METAL_DARK if kind == "frasco" else SOIL), Vector3(0, 0.36, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + 1
	for c in cols:
		for r in rows:
			var plant := crop(kind, seed_value * 31 + c * 7 + r)
			plant.position = Vector3((c - (cols - 1) * 0.5) * 0.95 + rng.randf_range(-0.06, 0.06), 0.42,
				(r - (rows - 1) * 0.5) * 0.95 + rng.randf_range(-0.06, 0.06))
			plant.rotation.y = rng.randf() * TAU
			plant.scale = Vector3.ONE * rng.randf_range(0.85, 1.15)
			n.add_child(plant)
	return n


## Valla de madera clara entre dos puntos.
static func fence(a: Vector3, b: Vector3) -> Node3D:
	var n := _node("Valla")
	var wood := LowPoly.mat(METAL.darkened(0.1), 0.1, 0.8)
	var count := maxi(roundi(a.distance_to(b) / 1.5), 1)
	for i in count + 1:
		LowPoly.add(n, LowPoly.box(Vector3(0.16, 1.0, 0.16)), wood, a.lerp(b, float(i) / count) + Vector3(0, 0.5, 0))
	for y in [0.4, 0.8]:
		LowPoly.bar(n, a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.09, wood)
	return n


## Árbol: tronco y copa de dos conos.
static func tree(seed_value := 0) -> Node3D:
	var n := _node("Arbol")
	LowPoly.add(n, LowPoly.cyl(0.12, 0.18, 0.9, 6), LowPoly.mat(WOOD), Vector3(0, 0.45, 0))
	LowPoly.add(n, LowPoly.cyl(0.25, 0.75, 1.3, 7), LowPoly.mat(LEAF), Vector3(0, 1.4, 0))
	LowPoly.add(n, LowPoly.cyl(0.0, 0.55, 1.1, 7), LowPoly.mat(LEAF_LIGHT.lerp(LEAF, 0.5)), Vector3(0, 2.2, 0))
	n.rotation.y = seed_value * 1.3
	return n


## Mata de hierba: tres briznas.
static func grass_tuft(seed_value := 0) -> Node3D:
	var n := _node("Hierba")
	for a in [0.0, 120.0, 240.0]:
		LowPoly.add(n, LowPoly.cyl(0.0, 0.06, 0.5, 3), LowPoly.mat(LEAF_LIGHT.lerp(GRASS, 0.4)), Vector3(0, 0.22, 0), Vector3(18, a + seed_value * 40.0, 0))
	return n


static func rock(size := 0.6, seed_value := 0) -> Node3D:
	var n := _node("Roca")
	LowPoly.add(n, LowPoly.ico(size, 0.4, seed_value, Vector3(1, 0.65, 1)), LowPoly.mat(ROCK.darkened(0.1 * (seed_value % 3))), Vector3(0, size * 0.3, 0))
	return n


## Almacén: contenedor metálico con puerta y cajas al lado.
static func storage_box() -> Node3D:
	var n := _node("Almacen")
	LowPoly.add(n, LowPoly.box(Vector3(2.4, 1.8, 1.5)), LowPoly.mat(Color(0.3, 0.5, 0.62), 0.4, 0.55), Vector3(0, 0.9, 0))
	LowPoly.add(n, LowPoly.box(Vector3(2.5, 0.16, 1.6)), LowPoly.mat(METAL_BAND, 0.4, 0.6), Vector3(0, 1.85, 0))
	LowPoly.add(n, LowPoly.box(Vector3(2.5, 0.16, 1.6)), LowPoly.mat(METAL_BAND, 0.4, 0.6), Vector3(0, 0.08, 0))
	for x in [-0.55, 0.55]:
		LowPoly.add(n, LowPoly.box(Vector3(1.0, 1.4, 0.08)), LowPoly.mat(Color(0.36, 0.58, 0.7), 0.4, 0.5), Vector3(x, 0.92, 0.77))
		LowPoly.add(n, LowPoly.box(Vector3(0.08, 0.5, 0.06)), LowPoly.mat(METAL), Vector3(x * 0.25, 0.92, 0.83))
	LowPoly.add(n, LowPoly.box(Vector3(0.5, 0.2, 0.06)), LowPoly.mat(GLOW, 0, 0.4, 2.0), Vector3(0, 1.62, 0.78))
	return n


## Porche: tejadillo de madera sobre cuatro postes (cubre la cama junto al granero).
static func porch(width := 4.5, depth := 4.0) -> Node3D:
	var n := _node("Porche")
	var wood := LowPoly.mat(WOOD_LIGHT.darkened(0.15))
	for x in [-width * 0.5 + 0.2, width * 0.5 - 0.2]:
		for z in [-depth * 0.5 + 0.2, depth * 0.5 - 0.2]:
			LowPoly.add(n, LowPoly.box(Vector3(0.22, 2.7, 0.22)), wood, Vector3(x, 1.35, z))
	LowPoly.add(n, LowPoly.box(Vector3(width + 0.5, 0.18, depth + 0.5)), LowPoly.mat(ROOF, 0.1, 0.7), Vector3(0, 2.85, 0), Vector3(-7, 0, 0))
	LowPoly.add(n, LowPoly.box(Vector3(width, 0.1, depth)), LowPoly.mat(WOOD.lightened(0.1)), Vector3(0, 0.05, 0))
	LowPoly.add(n, LowPoly.sphere(0.14, 6), LowPoly.mat(WARM, 0, 0.5, 3.0), Vector3(0, 2.5, 0))
	return n


## Cajas de carga apiladas.
static func crates(seed_value := 0) -> Node3D:
	var n := _node("Cajas")
	var wood := LowPoly.mat(WOOD_LIGHT.darkened(0.1))
	LowPoly.add(n, LowPoly.box(Vector3(0.8, 0.8, 0.8)), wood, Vector3(0, 0.4, 0), Vector3(0, seed_value * 17.0, 0))
	LowPoly.add(n, LowPoly.box(Vector3(0.7, 0.7, 0.7)), LowPoly.mat(WOOD.lightened(0.1)), Vector3(0.9, 0.35, 0.2), Vector3(0, seed_value * 9.0, 0))
	LowPoly.add(n, LowPoly.box(Vector3(0.6, 0.6, 0.6)), wood, Vector3(0.3, 1.1, 0.1), Vector3(0, 25, 0))
	return n


# ---------------------------------------------------------------- Pista y nave

## Plataforma de aterrizaje con esquinas recortadas y marcas pintadas.
static func landing_pad(width := 17.0, depth := 10.0) -> Node3D:
	var n := _node("Pista")
	var w := width * 0.5
	var d := depth * 0.5
	var k := 1.6
	var outline := PackedVector3Array([Vector3(-w + k, 0, -d), Vector3(w - k, 0, -d), Vector3(w, 0, -d + k), Vector3(w, 0, d - k),
		Vector3(w - k, 0, d), Vector3(-w + k, 0, d), Vector3(-w, 0, d - k), Vector3(-w, 0, -d + k)])
	var top := PackedVector3Array()
	for p in outline:
		top.append(p + Vector3(0, 0.3, 0))
	LowPoly.add(n, LowPoly.mesh_from(LowPoly.loft([outline, top])), LowPoly.mat(PAD, 0.2, 0.75))
	var paint := LowPoly.mat(PAINT, 0, 0.7)
	# Líneas discontinuas del borde.
	for i in 9:
		var x := lerpf(-w + 2.2, w - 2.2, i / 8.0)
		for z in [-d + 0.5, d - 0.5]:
			LowPoly.add(n, LowPoly.box(Vector3(0.9, 0.04, 0.16)), paint, Vector3(x, 0.32, z))
	for i in 5:
		var z := lerpf(-d + 2.0, d - 2.0, i / 4.0)
		for x in [-w + 0.5, w - 0.5]:
			LowPoly.add(n, LowPoly.box(Vector3(0.16, 0.04, 0.9)), paint, Vector3(x, 0.32, z))
	# Círculo central.
	var ring := TorusMesh.new()
	ring.inner_radius = 3.0
	ring.outer_radius = 3.2
	ring.rings = 28
	ring.ring_segments = 4
	LowPoly.add(n, ring, paint, Vector3(0, 0.31, 0), Vector3.ZERO, Vector3(1, 0.15, 1))
	# Balizas en las esquinas.
	for p in [Vector3(-w + 0.6, 0.4, -d + 1.9), Vector3(w - 0.6, 0.4, -d + 1.9), Vector3(-w + 0.6, 0.4, d - 1.9), Vector3(w - 0.6, 0.4, d - 1.9)]:
		LowPoly.add(n, LowPoly.box(Vector3(0.25, 0.2, 0.25)), LowPoly.mat(GLOW, 0, 0.4, 3.0), p)
	return n


static func _ring(z: float, w: float, h: float, y := 0.0) -> PackedVector3Array:
	var pts := [Vector2(0, h), Vector2(0.65 * w, 0.8 * h), Vector2(w, 0.1 * h), Vector2(0.8 * w, -0.6 * h),
		Vector2(0, -0.85 * h), Vector2(-0.8 * w, -0.6 * h), Vector2(-w, 0.1 * h), Vector2(-0.65 * w, 0.8 * h)]
	var r := PackedVector3Array()
	for p in pts:
		r.append(Vector3(p.x, p.y + y, z))
	return r


static func _wing(sections: Array, side: float) -> ArrayMesh:
	var out := []
	for d in sections:
		var x: float = d[0] * side
		var mid: float = (d[1] + d[2]) * 0.5
		out.append(PackedVector3Array([Vector3(x, d[4], d[1]), Vector3(x, d[4] + d[3], mid), Vector3(x, d[4], d[2]), Vector3(x, d[4] - d[3], mid)]))
	return LowPoly.mesh_from(LowPoly.loft(out))


## Tu nave: casco blanco facetado, cabina, alas, dos motores y derivas. El morro mira a -Z.
static func ship(landed := true) -> Node3D:
	var n := _node("Nave")
	var hull := LowPoly.mat(HULL, 0.35, 0.45)
	var dark := LowPoly.mat(METAL_DARK, 0.5, 0.5)
	var accent := LowPoly.mat(ACCENT, 0.2, 0.5)
	var body := _node("Casco")
	body.position = Vector3(0, 1.25 if landed else 0.0, 0)
	n.add_child(body)
	var secs := []
	for d in [[-4.6, 0.12, 0.08], [-3.2, 0.6, 0.4], [-1.4, 1.0, 0.64], [0.8, 1.15, 0.74], [2.6, 1.05, 0.64], [3.2, 0.75, 0.46]]:
		secs.append(_ring(d[0], d[1], d[2]))
	LowPoly.add(body, LowPoly.mesh_from(LowPoly.loft(secs)), hull)
	var cab := []
	for d in [[-2.9, 0.05, 0.04, 0.42], [-2.1, 0.38, 0.27, 0.54], [-0.8, 0.44, 0.33, 0.6], [0.3, 0.2, 0.15, 0.56]]:
		cab.append(_ring(d[0], d[1], d[2], d[3]))
	LowPoly.add(body, LowPoly.mesh_from(LowPoly.loft(cab)), LowPoly.mat(Color(0.12, 0.22, 0.32), 0.8, 0.12))
	for side in [-1.0, 1.0]:
		LowPoly.add(body, _wing([[0.9, -0.6, 2.7, 0.15, -0.1], [2.7, 0.9, 2.9, 0.1, -0.25], [4.4, 1.9, 3.0, 0.05, -0.36]], side), hull)
		LowPoly.add(body, _wing([[3.6, 1.5, 3.0, 0.08, -0.32], [4.5, 1.95, 3.05, 0.07, -0.37]], side), accent)
		# Motor con tobera y brillo.
		var mx: float = 1.45 * side
		LowPoly.add(body, LowPoly.cyl(0.5, 0.58, 3.2, 10), dark, Vector3(mx, -0.05, 1.9), Vector3(90, 0, 0))
		LowPoly.add(body, LowPoly.cyl(0.62, 0.52, 0.5, 10), hull, Vector3(mx, -0.05, 0.5), Vector3(90, 0, 0))
		LowPoly.add(body, LowPoly.cyl(0.6, 0.5, 0.45, 10), accent, Vector3(mx, -0.05, 3.5), Vector3(90, 0, 0))
		# Toberas: apagadas en tierra, encendidas en vuelo.
		var nozzle := LowPoly.mat(Color(0.2, 0.2, 0.23), 0.5, 0.5) if landed else LowPoly.mat(Color(1.0, 0.75, 0.4), 0, 0.5, 4.0)
		LowPoly.add(body, LowPoly.cyl(0.4, 0.4, 0.08, 12), nozzle, Vector3(mx, -0.05, 3.75), Vector3(90, 0, 0))
		# Deriva inclinada.
		var fin := []
		for d in [[0.45, 1.6, 3.2, 0.09, 0.5], [1.75, 2.5, 3.3, 0.04, 0.95]]:
			fin.append(PackedVector3Array([Vector3(d[4] * side, d[0], d[1]), Vector3(d[4] * side + d[3], d[0], (d[1] + d[2]) * 0.5),
				Vector3(d[4] * side, d[0], d[2]), Vector3(d[4] * side - d[3], d[0], (d[1] + d[2]) * 0.5)]))
		LowPoly.add(body, LowPoly.mesh_from(LowPoly.loft(fin)), hull)
		LowPoly.add(body, LowPoly.box(Vector3(0.12, 0.3, 0.75)), dark, Vector3(1.05 * side, 0.15, 0.2), Vector3(0, 0, -20 * side))
	LowPoly.add(body, LowPoly.box(Vector3(0.24, 0.05, 3.2)), accent, Vector3(0, 0.75, 1.3))
	if landed:
		for p in [Vector3(-1.4, 0, 1.2), Vector3(1.4, 0, 1.2), Vector3(0, 0, -2.6)]:
			LowPoly.add(n, LowPoly.cyl(0.08, 0.08, 1.0, 6), dark, p + Vector3(0, 0.55, 0))
			LowPoly.add(n, LowPoly.cyl(0.25, 0.3, 0.12, 8), dark, p + Vector3(0, 0.06, 0))
	return n


# ---------------------------------------------------------------- Vehículos, animales y drones

## Todoterreno de seis ruedas con cabina de cristal.
static func rover() -> Node3D:
	var n := _node("Todoterreno")
	LowPoly.add(n, LowPoly.box(Vector3(1.5, 0.7, 2.6)), LowPoly.mat(HULL, 0.3, 0.5), Vector3(0, 0.85, 0))
	LowPoly.add(n, LowPoly.box(Vector3(1.4, 0.6, 1.3)), LowPoly.mat(Color(0.15, 0.25, 0.35), 0.7, 0.15), Vector3(0, 1.4, -0.45))
	LowPoly.add(n, LowPoly.box(Vector3(1.5, 0.1, 1.4)), LowPoly.mat(HULL, 0.3, 0.5), Vector3(0, 1.75, -0.45))
	LowPoly.add(n, LowPoly.box(Vector3(1.3, 0.35, 0.9)), LowPoly.mat(METAL_DARK, 0.4, 0.5), Vector3(0, 1.3, 0.75))
	LowPoly.add(n, LowPoly.box(Vector3(1.52, 0.14, 0.5)), LowPoly.mat(ACCENT), Vector3(0, 0.95, -1.1))
	for x in [-0.85, 0.85]:
		for z in [-0.95, 0.0, 0.95]:
			LowPoly.add(n, LowPoly.cyl(0.38, 0.38, 0.3, 10), LowPoly.mat(TYRE, 0, 0.9), Vector3(x, 0.38, z), Vector3(0, 0, 90))
	return n


## Carretilla de carga con cajas.
static func cargo_cart() -> Node3D:
	var n := _node("Carretilla")
	LowPoly.add(n, LowPoly.box(Vector3(1.2, 0.25, 1.8)), LowPoly.mat(PAINT.darkened(0.1), 0.2, 0.6), Vector3(0, 0.45, 0))
	for x in [-0.6, 0.6]:
		for z in [-0.6, 0.6]:
			LowPoly.add(n, LowPoly.cyl(0.25, 0.25, 0.2, 8), LowPoly.mat(TYRE, 0, 0.9), Vector3(x, 0.25, z), Vector3(0, 0, 90))
	LowPoly.add(n, LowPoly.box(Vector3(0.9, 0.7, 0.9)), LowPoly.mat(WOOD_LIGHT.darkened(0.1)), Vector3(0, 0.92, 0.3))
	LowPoly.add(n, LowPoly.box(Vector3(0.6, 0.5, 0.6)), LowPoly.mat(WOOD), Vector3(0, 0.82, -0.55))
	return n


## Robot ayudante pequeño.
static func helper_bot() -> Node3D:
	var n := _node("Robot")
	LowPoly.add(n, LowPoly.cyl(0.3, 0.38, 0.6, 8), LowPoly.mat(HULL, 0.3, 0.5), Vector3(0, 0.45, 0))
	LowPoly.add(n, LowPoly.sphere(0.3, 8, true), LowPoly.mat(HULL, 0.3, 0.5), Vector3(0, 0.75, 0))
	LowPoly.add(n, LowPoly.box(Vector3(0.3, 0.12, 0.1)), LowPoly.mat(GLOW, 0, 0.4, 3.0), Vector3(0, 0.82, 0.27))
	LowPoly.add(n, LowPoly.cyl(0.4, 0.4, 0.15, 8), LowPoly.mat(TYRE), Vector3(0, 0.1, 0))
	return n


## Vaca de manchas (muy simple: pensada para sustituirla por un modelo hecho a mano).
static func cow(seed_value := 0) -> Node3D:
	var n := _node("Vaca")
	var white := LowPoly.mat(Color(0.93, 0.92, 0.88))
	var patch := LowPoly.mat(Color(0.3, 0.2, 0.15) if seed_value % 2 == 0 else Color(0.15, 0.14, 0.14))
	LowPoly.add(n, LowPoly.ico(0.55, 0.1, seed_value, Vector3(0.75, 0.75, 1.5)), white, Vector3(0, 0.95, 0))
	LowPoly.add(n, LowPoly.ico(0.3, 0.1, seed_value + 3, Vector3(0.8, 0.9, 1.2)), white, Vector3(0, 1.15, -0.95))
	LowPoly.add(n, LowPoly.box(Vector3(0.3, 0.22, 0.25)), LowPoly.mat(Color(0.95, 0.7, 0.68)), Vector3(0, 1.02, -1.28))
	for p in [Vector3(0.25, 1.18, 0.2), Vector3(-0.2, 1.15, -0.35), Vector3(0.1, 1.3, 0.55)]:
		LowPoly.add(n, LowPoly.ico(0.28, 0.3, seed_value + int(p.z * 10), Vector3(1, 0.5, 1.2)), patch, p)
	for x in [-0.26, 0.26]:
		for z in [-0.5, 0.55]:
			LowPoly.add(n, LowPoly.box(Vector3(0.16, 0.6, 0.16)), white, Vector3(x, 0.3, z))
			LowPoly.add(n, LowPoly.box(Vector3(0.18, 0.12, 0.18)), patch, Vector3(x, 0.06, z))
		LowPoly.add(n, LowPoly.box(Vector3(0.2, 0.06, 0.12)), patch, Vector3(x * 1.2, 1.36, -0.85), Vector3(0, 0, 25 * signf(x)))
		LowPoly.add(n, LowPoly.cyl(0.0, 0.04, 0.16, 4), LowPoly.mat(WOOD_LIGHT), Vector3(x * 0.6, 1.46, -0.95))
	LowPoly.add(n, LowPoly.box(Vector3(0.06, 0.5, 0.06)), white, Vector3(0, 0.9, 0.85), Vector3(25, 0, 0))
	return n


## Dron de cuatro rotores con luz.
static func drone() -> Node3D:
	var n := _node("Dron")
	LowPoly.add(n, LowPoly.box(Vector3(0.6, 0.25, 0.6)), LowPoly.mat(HULL, 0.3, 0.5))
	LowPoly.add(n, LowPoly.sphere(0.14, 6), LowPoly.mat(GLOW, 0, 0.3, 3.5), Vector3(0, -0.18, 0))
	for a in [45.0, 135.0, 225.0, 315.0]:
		var dir := Vector3(cos(deg_to_rad(a)), 0, sin(deg_to_rad(a)))
		LowPoly.bar(n, Vector3.ZERO, dir * 0.75, 0.08, LowPoly.mat(METAL_DARK))
		LowPoly.add(n, LowPoly.cyl(0.36, 0.36, 0.03, 10), LowPoly.mat(Color(0.8, 0.85, 0.9, 0.45)), dir * 0.75 + Vector3(0, 0.12, 0))
		LowPoly.add(n, LowPoly.cyl(0.06, 0.06, 0.14, 5), LowPoly.mat(METAL_DARK), dir * 0.75 + Vector3(0, 0.05, 0))
	return n


# ---------------------------------------------------------------- Isla

## Isla flotante: hierba arriba, caminos de tierra, borde rojizo y roca por debajo.
## "paths" son tramos [Vector2 a, Vector2 b, ancho] en el plano XZ; "dirt_spots" son
## círculos [Vector2 centro, radio] de tierra (alrededor de edificios, pista…).
static func island(radius_x := 34.0, radius_z := 23.0, paths: Array = [], dirt_spots: Array = [], seed_value := 5) -> Node3D:
	var n := _node("Isla")
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.045
	var rim_noise := FastNoiseLite.new()
	rim_noise.seed = seed_value + 7
	rim_noise.frequency = 0.9
	var segs := 56
	var rings := 14
	var rim := func(i: int) -> Vector2:
		var a := TAU * i / segs
		var k := 1.0 + 0.13 * rim_noise.get_noise_1d(a * 3.0) + 0.05 * sin(a * 5.0)
		return Vector2(cos(a) * radius_x * k, sin(a) * radius_z * k)
	var top := func(i: int, r: int) -> Vector3:
		var p: Vector2 = rim.call(i % segs) * (float(r) / rings)
		var edge := float(r) / rings
		var h := noise.get_noise_2d(p.x, p.y) * 0.5 * smoothstep(0.55, 1.0, edge) - 0.6 * smoothstep(0.9, 1.0, edge)
		return Vector3(p.x, h, p.y)
	var color_at := func(p: Vector3, edge: float) -> Color:
		var k := noise.get_noise_2d(p.x * 3.0, p.z * 3.0) * 0.5 + 0.5
		var c := GRASS.lerp(GRASS_DARK, k)
		var dirt := 0.0
		var pos := Vector2(p.x, p.z)
		for path in paths:
			var a: Vector2 = path[0]
			var b: Vector2 = path[1]
			var t := clampf((pos - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			dirt = maxf(dirt, 1.0 - smoothstep(float(path[2]) * 0.85, float(path[2]) * 1.25, pos.distance_to(a + (b - a) * t) + k * 0.6))
		for spot in dirt_spots:
			dirt = maxf(dirt, 1.0 - smoothstep(float(spot[1]) * 0.8, float(spot[1]) * 1.1, pos.distance_to(spot[0]) + k))
		c = c.lerp(DIRT.lerp(DIRT_DARK, k * 0.6), dirt)
		return c.lerp(CLIFF.lerp(DIRT_DARK, k * 0.4), smoothstep(0.86, 0.98, edge))
	var tris := []
	var cols := []
	for r in rings:
		for i in segs:
			var a: Vector3 = top.call(i, r)
			var b: Vector3 = top.call(i + 1, r)
			var c: Vector3 = top.call(i + 1, r + 1)
			var d: Vector3 = top.call(i, r + 1)
			for t in [[a, b, c], [a, c, d]]:
				var m: Vector3 = (t[0] + t[1] + t[2]) / 3.0
				tris.append([t[0], t[1], t[2], m - Vector3.UP])
				cols.append(color_at.call(m, (r + 0.6) / rings))
	# Paredes y parte de abajo: anillos que bajan y se cierran, con roca rojiza a parda.
	var levels := 6
	var under := func(i: int, l: int) -> Vector3:
		if l == 0:
			return top.call(i, rings)
		var p: Vector2 = rim.call(i % segs)
		# Paredes casi verticales arriba, que se cierran hacia el fondo.
		var f := float(l) / levels
		var k := pow(1.0 - f * f, 0.6) * (1.0 + 0.08 * rim_noise.get_noise_2d(i * 0.6, l * 2.0))
		return Vector3(p.x * k, -0.6 - l * 3.8 - 1.5 * rim_noise.get_noise_2d(i * 0.9, l * 1.3 + 5.0), p.y * k)
	for l in levels:
		for i in segs:
			var a: Vector3 = under.call(i, l)
			var b: Vector3 = under.call(i + 1, l)
			var c: Vector3 = under.call(i + 1, l + 1)
			var d: Vector3 = under.call(i, l + 1)
			for t in [[a, b, c], [a, c, d]]:
				var m: Vector3 = (t[0] + t[1] + t[2]) / 3.0
				tris.append([t[0], t[1], t[2], Vector3(0, -6.0, 0)])
				var shade := rim_noise.get_noise_2d(m.x * 0.4, m.z * 0.4 + m.y) * 0.5 + 0.5
				cols.append(CLIFF.lerp(CLIFF_DARK, shade).lerp(DIRT_DARK.darkened(0.25), float(l) / levels))
	LowPoly.add(n, LowPoly.mesh_from(tris, cols), LowPoly.vertex_mat())
	return n


## Cráter: anillo de roca rojiza con el fondo hundido.
static func crater(radius := 3.0, seed_value := 0) -> Node3D:
	var n := _node("Crater")
	var segs := 10
	var outer := PackedVector3Array()
	var lip := PackedVector3Array()
	var inner := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in segs:
		var a := TAU * i / segs
		var k := rng.randf_range(0.9, 1.1)
		outer.append(Vector3(cos(a), 0, sin(a)) * radius * 1.35 * k)
		lip.append(Vector3(cos(a) * radius * k, radius * 0.32, sin(a) * radius * k))
		inner.append(Vector3(cos(a) * radius * 0.55, -0.05, sin(a) * radius * 0.55))
	var tris := []
	var cols := []
	for i in segs:
		var j := (i + 1) % segs
		for t in [[outer[i], outer[j], lip[j]], [outer[i], lip[j], lip[i]]]:
			tris.append([t[0], t[1], t[2], Vector3(0, -1, 0)])
			cols.append(CLIFF.lerp(DIRT_DARK, rng.randf() * 0.5))
		for t in [[lip[i], lip[j], inner[j]], [lip[i], inner[j], inner[i]]]:
			tris.append([t[0], t[1], t[2], Vector3(0, -3, 0)])
			cols.append(CLIFF_DARK.lerp(CLIFF, rng.randf() * 0.4))
		tris.append([inner[i], inner[j], Vector3(0, -0.05, 0), Vector3(0, -3, 0)])
		cols.append(CLIFF_DARK.darkened(0.15))
	LowPoly.add(n, LowPoly.mesh_from(tris, cols), LowPoly.vertex_mat())
	return n
