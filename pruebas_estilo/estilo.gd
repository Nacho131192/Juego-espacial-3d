extends Node3D
## PRUEBA DE ESTILO DESECHABLE. No forma parte del juego.
## Construye por código una escena de muestra (espacio o base) en uno de tres estilos:
##   A = bajo poligonaje cinematográfico, B = ilustrado (cel), C = neón retrofuturista.

@export var estilo := "A"
@export var escena := "espacio"

var P := {}
var _rng := RandomNumberGenerator.new()
var _sh_contorno: Shader
var _sh_linea: Shader
var _sh_estela: Shader
var _sh_planeta: Shader


func _ready() -> void:
	_rng.seed = 7
	_paleta()
	_shaders()
	_entorno()
	if escena == "espacio":
		_montar_espacio()
	else:
		_montar_base()
	_rotulo()


# ---------------------------------------------------------------- paletas

func _paleta() -> void:
	match estilo:
		"A":
			P = {
				casco = Color(0.74, 0.76, 0.8), casco2 = Color(0.26, 0.28, 0.33),
				acento = Color(0.95, 0.42, 0.12), motor = Color(0.35, 0.7, 1.0),
				cristal = Color(0.05, 0.12, 0.16), roca = Color(0.36, 0.32, 0.3),
				fondo = Color(0.004, 0.006, 0.016), neb1 = Color(0.03, 0.26, 0.36),
				neb2 = Color(0.55, 0.16, 0.06), planeta1 = Color(0.8, 0.5, 0.28),
				planeta2 = Color(0.38, 0.18, 0.1), atm = Color(0.45, 0.65, 1.0),
				sol = Color(1.0, 0.86, 0.7), relleno = Color(0.3, 0.5, 1.0),
				hierba = Color(0.2, 0.38, 0.14), hierba2 = Color(0.32, 0.45, 0.16),
				tierra = Color(0.24, 0.15, 0.1), alto = Color(0.14, 0.24, 0.48),
				horizonte = Color(1.0, 0.58, 0.36), nube = Color(1.0, 0.7, 0.55),
				arbol = Color(0.16, 0.42, 0.4), arbol2 = Color(0.5, 0.28, 0.45),
				piedra = Color(0.5, 0.47, 0.44), linea = Color(0.3, 0.9, 1.0),
			}
		"B":
			P = {
				casco = Color(0.95, 0.9, 0.8), casco2 = Color(0.42, 0.52, 0.64),
				acento = Color(0.9, 0.36, 0.3), motor = Color(1.0, 0.7, 0.3),
				cristal = Color(0.45, 0.8, 0.9), roca = Color(0.62, 0.5, 0.44),
				fondo = Color(0.08, 0.06, 0.17), neb1 = Color(0.28, 0.2, 0.55),
				neb2 = Color(0.85, 0.42, 0.5), planeta1 = Color(0.45, 0.78, 0.6),
				planeta2 = Color(0.22, 0.48, 0.56), atm = Color(0.75, 0.92, 1.0),
				sol = Color(1.0, 0.93, 0.82), relleno = Color(0.6, 0.5, 0.95),
				hierba = Color(0.46, 0.72, 0.38), hierba2 = Color(0.58, 0.8, 0.42),
				tierra = Color(0.5, 0.33, 0.22), alto = Color(0.36, 0.62, 0.92),
				horizonte = Color(1.0, 0.88, 0.7), nube = Color(1.0, 1.0, 1.0),
				arbol = Color(0.35, 0.75, 0.65), arbol2 = Color(0.95, 0.6, 0.7),
				piedra = Color(0.7, 0.66, 0.6), linea = Color(0.12, 0.08, 0.12),
			}
		_:
			P = {
				casco = Color(0.05, 0.05, 0.08), casco2 = Color(0.025, 0.025, 0.04),
				acento = Color(1.0, 0.2, 0.75), motor = Color(0.2, 0.9, 1.0),
				cristal = Color(0.15, 0.04, 0.2), roca = Color(0.04, 0.04, 0.06),
				fondo = Color(0.008, 0.0, 0.025), neb1 = Color(0.35, 0.04, 0.42),
				neb2 = Color(0.04, 0.14, 0.45), planeta1 = Color(0.12, 0.02, 0.22),
				planeta2 = Color(0.02, 0.04, 0.1), atm = Color(1.0, 0.3, 0.8),
				sol = Color(0.75, 0.6, 1.0), relleno = Color(0.2, 0.55, 1.0),
				hierba = Color(0.02, 0.025, 0.04), hierba2 = Color(0.03, 0.03, 0.05),
				tierra = Color(0.03, 0.02, 0.04), alto = Color(0.0, 0.0, 0.02),
				horizonte = Color(0.28, 0.02, 0.26), nube = Color(0.3, 0.05, 0.35),
				arbol = Color(0.03, 0.03, 0.05), arbol2 = Color(0.03, 0.03, 0.05),
				piedra = Color(0.04, 0.04, 0.06), linea = Color(0.2, 0.9, 1.0),
				linea2 = Color(1.0, 0.25, 0.8),
			}


# ---------------------------------------------------------------- shaders

func _shaders() -> void:
	_sh_contorno = Shader.new()
	_sh_contorno.code = """
shader_type spatial;
render_mode unshaded, cull_front;
uniform vec3 color : source_color;
uniform float grosor = 0.0022;
uniform bool radial = false;
void vertex() {
	vec3 dir = radial ? normalize(VERTEX) : NORMAL;
	float dist = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z;
	VERTEX += dir * grosor * dist;
}
void fragment() { ALBEDO = color; }
"""
	_sh_linea = Shader.new()
	_sh_linea.code = """
shader_type spatial;
render_mode unshaded;
uniform vec3 color : source_color;
uniform float energia = 3.0;
void fragment() { ALBEDO = color * energia; }
"""
	_sh_estela = Shader.new()
	_sh_estela.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec3 color : source_color;
uniform float energia = 3.0;
void fragment() {
	float t = UV.y;
	float borde = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.5);
	ALBEDO = color * energia;
	ALPHA = pow(1.0 - t, 2.2) * borde;
}
"""
	_sh_planeta = Shader.new()
	_sh_planeta.code = """
shader_type spatial;
render_mode fog_disabled;
uniform vec3 c1 : source_color;
uniform vec3 c2 : source_color;
uniform vec3 atm : source_color;
uniform float atm_fuerza = 1.5;
uniform bool rejilla = false;
uniform vec3 col_rejilla : source_color;
varying vec3 lp;
float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float ruido(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 5; i++) { v += a * ruido(p); p *= 2.03; a *= 0.5; } return v; }
void vertex() { lp = normalize(VERTEX); }
void fragment() {
	float n = fbm(lp * 3.0);
	float b = sin(lp.y * 14.0 + n * 6.0) * 0.5 + 0.5;
	ALBEDO = mix(c1, c2, smoothstep(0.2, 0.8, b * 0.7 + n * 0.5));
	ROUGHNESS = 0.95;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = atm * f * atm_fuerza;
	if (rejilla) {
		float lat = asin(lp.y) * 12.0;
		float lon = atan(lp.z, lp.x) * 12.0;
		float g = max(smoothstep(0.93, 1.0, abs(fract(lat) * 2.0 - 1.0)), smoothstep(0.93, 1.0, abs(fract(lon) * 2.0 - 1.0)));
		EMISSION += col_rejilla * g * 2.5;
	}
}
"""


func _mat(color: Color, metal := 0.0, rugos := 0.6, emision := 0.0, col_em := Color(0, 0, 0)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metal
	m.roughness = rugos
	if emision > 0.0:
		m.emission_enabled = true
		m.emission = col_em if col_em != Color(0, 0, 0) else color
		m.emission_energy_multiplier = emision
	match estilo:
		"A":
			m.rim_enabled = true
			m.rim = 0.3
			m.rim_tint = 0.6
		"B":
			m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
			m.specular_mode = BaseMaterial3D.SPECULAR_TOON
			m.metallic = 0.0
			m.roughness = 0.55
			m.rim_enabled = true
			m.rim = 0.5
			m.rim_tint = 0.8
	return m


func _mat_contorno(radial: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sh_contorno
	m.set_shader_parameter("color", P.linea)
	m.set_shader_parameter("radial", radial)
	return m


func _mat_linea(color: Color, energia: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sh_linea
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("energia", energia)
	return m


# ---------------------------------------------------------------- mallas

## tris: lista de [a, b, c, punto_interior]. Cada triángulo se orienta hacia fuera del punto interior.
func _malla(tris: Array, suave := false, colores: Array = []) -> ArrayMesh:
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
		if not colores.is_empty():
			st.set_color(colores[i])
		if not suave:
			st.set_normal(n)
		# Godot dibuja como cara frontal la que se ve en sentido horario.
		st.add_vertex(a)
		st.add_vertex(c)
		st.add_vertex(b)
	if suave:
		st.index()
		st.generate_normals()
	return st.commit()


func _loft(secciones: Array, tapas := true) -> Array:
	var tris := []
	var n: int = (secciones[0] as PackedVector3Array).size()
	var centros := []
	for s in secciones:
		var c := Vector3.ZERO
		for p in s:
			c += p
		centros.append(c / n)
	for k in secciones.size() - 1:
		var s0: PackedVector3Array = secciones[k]
		var s1: PackedVector3Array = secciones[k + 1]
		var cc: Vector3 = (centros[k] + centros[k + 1]) * 0.5
		for i in n:
			var j := (i + 1) % n
			tris.append([s0[i], s0[j], s1[j], cc])
			tris.append([s0[i], s1[j], s1[i], cc])
	if tapas:
		for k in [0, secciones.size() - 1]:
			var s: PackedVector3Array = secciones[k]
			var c: Vector3 = centros[k]
			var otro: Vector3 = centros[1] if k == 0 else centros[k - 1]
			var dentro := c + (otro - c).normalized() * 0.01
			for i in n:
				tris.append([c, s[i], s[(i + 1) % n], dentro])
	return tris


func _anillo(z: float, w: float, h: float, y := 0.0) -> PackedVector3Array:
	var pts := [Vector2(0, h), Vector2(0.65 * w, 0.8 * h), Vector2(w, 0.1 * h), Vector2(0.8 * w, -0.6 * h),
		Vector2(0, -0.85 * h), Vector2(-0.8 * w, -0.6 * h), Vector2(-w, 0.1 * h), Vector2(-0.65 * w, 0.8 * h)]
	var r := PackedVector3Array()
	for p in pts:
		r.append(Vector3(p.x, p.y + y, z))
	return r


func _icoesfera(radio: float, rugosidad: float, semilla: int, forma := Vector3.ONE) -> Array:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var v := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t),
		Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var f := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var caras := []
	for c in f:
		caras.append([(v[c[0]] as Vector3).normalized(), (v[c[1]] as Vector3).normalized(), (v[c[2]] as Vector3).normalized()])
	var nuevas := []
	for c in caras:
		var ab: Vector3 = ((c[0] + c[1]) * 0.5).normalized()
		var bc: Vector3 = ((c[1] + c[2]) * 0.5).normalized()
		var ca: Vector3 = ((c[2] + c[0]) * 0.5).normalized()
		nuevas.append_array([[c[0], ab, ca], [c[1], bc, ab], [c[2], ca, bc], [ab, bc, ca]])
	var ruido := FastNoiseLite.new()
	ruido.seed = semilla
	ruido.frequency = 0.9
	var tris := []
	for c in nuevas:
		var tri := []
		for p in c:
			var d := 1.0 + rugosidad * ruido.get_noise_3dv(p * 1.7)
			tri.append(p * radio * d * forma)
		tri.append(Vector3.ZERO)
		tris.append(tri)
	return tris


func _poner(mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO, padre: Node = null,
		radial := false, adornos := true, escala := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = escala
	(padre if padre else self).add_child(mi)
	if adornos and estilo == "B":
		mi.material_overlay = _mat_contorno(radial)
	if adornos and estilo == "C":
		mi.add_child(_aristas(mesh, P.linea, 2.2))
	return mi


func _clave(a: Vector3, b: Vector3) -> String:
	var pa := (a * 200.0).round()
	var pb := (b * 200.0).round()
	var sa := "%d,%d,%d" % [pa.x, pa.y, pa.z]
	var sb := "%d,%d,%d" % [pb.x, pb.y, pb.z]
	return sa + "|" + sb if sa < sb else sb + "|" + sa


func _aristas(mesh: Mesh, color: Color, energia := 3.0, umbral := 25.0, todas := false) -> MeshInstance3D:
	var arr := mesh.surface_get_arrays(0)
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx := PackedInt32Array()
	if arr[Mesh.ARRAY_INDEX] == null or (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty():
		for i in vs.size():
			idx.append(i)
	else:
		idx = arr[Mesh.ARRAY_INDEX]
	var mapa := {}
	for t in range(0, idx.size(), 3):
		var a := vs[idx[t]]
		var b := vs[idx[t + 1]]
		var c := vs[idx[t + 2]]
		var n := (b - a).cross(c - a)
		if n.length_squared() < 1e-12:
			continue
		n = n.normalized()
		for e in [[a, b], [b, c], [c, a]]:
			var k := _clave(e[0], e[1])
			if mapa.has(k):
				mapa[k][2].append(n)
			else:
				mapa[k] = [e[0], e[1], [n]]
	var lineas := PackedVector3Array()
	var cosu := cos(deg_to_rad(umbral))
	for k in mapa:
		var d: Array = mapa[k]
		var ns: Array = d[2]
		if todas or ns.size() == 1 or (ns[0] as Vector3).dot(ns[1]) < cosu:
			lineas.append(d[0])
			lineas.append(d[1])
	var am := ArrayMesh.new()
	var a2 := []
	a2.resize(Mesh.ARRAY_MAX)
	a2[Mesh.ARRAY_VERTEX] = lineas
	am.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, a2)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = _mat_linea(color, energia)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _cil(r_arriba: float, r_abajo: float, alto: float, lados := 10) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r_arriba
	m.bottom_radius = r_abajo
	m.height = alto
	m.radial_segments = lados
	m.rings = 1
	return m


func _caja(t: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = t
	return m


# ---------------------------------------------------------------- entorno

func _entorno() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type sky;
uniform bool espacio = true;
uniform vec3 fondo : source_color;
uniform vec3 neb1 : source_color;
uniform vec3 neb2 : source_color;
uniform vec3 alto : source_color;
uniform vec3 horizonte : source_color;
uniform vec3 nube : source_color;
uniform float estrellas = 1.0;
uniform float nubes = 1.0;
uniform float tam_sol = 0.9997;
float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float ruido(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 6; i++) { v += a * ruido(p); p *= 2.03; a *= 0.5; } return v; }
vec3 puntos(vec3 d) {
	vec3 q = d * 420.0; vec3 id = floor(q); float h = hash(id);
	float s = step(0.988, h) * smoothstep(0.32, 0.0, length(fract(q) - 0.5)) * (h - 0.988) * 90.0;
	vec3 tinte = mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.85, 0.7), hash(id + 3.0));
	return tinte * s;
}
void sky() {
	vec3 d = EYEDIR;
	vec3 c;
	if (espacio) {
		float n = fbm(d * 2.2);
		float n2 = fbm(d * 4.0 + vec3(7.0));
		float polvo = smoothstep(0.35, 0.65, fbm(d * 7.0 + vec3(3.0)));
		c = fondo;
		c += neb1 * smoothstep(0.38, 0.85, n) * 1.6;
		c += neb2 * pow(smoothstep(0.45, 0.9, n2), 2.0) * n * 2.4;
		c *= mix(0.45, 1.0, polvo);
		c += puntos(d) * estrellas;
	} else {
		float y = d.y;
		c = mix(horizonte, alto, pow(clamp(y, 0.0, 1.0), 0.55));
		if (y < 0.0) { c = mix(horizonte, horizonte * 0.4, clamp(-y * 4.0, 0.0, 1.0)); }
		vec2 uv = d.xz / (max(y, 0.0) + 0.18);
		float nn = fbm(vec3(uv * 0.9, 1.7));
		c = mix(c, nube, smoothstep(0.52, 0.78, nn) * smoothstep(0.0, 0.25, y) * nubes);
		c += puntos(d) * estrellas * smoothstep(0.0, 0.3, y);
	}
	float s = dot(d, LIGHT0_DIRECTION);
	c += LIGHT0_COLOR * (smoothstep(tam_sol, tam_sol + 0.0002, s) * 12.0 + pow(max(s, 0.0), 300.0) * 1.2 + pow(max(s, 0.0), 12.0) * 0.12);
	COLOR = c;
}
"""
	sm.shader = sh
	for k in ["fondo", "neb1", "neb2", "alto", "horizonte", "nube"]:
		sm.set_shader_parameter(k, P[k])
	var espacio := escena == "espacio"
	sm.set_shader_parameter("espacio", espacio)
	sm.set_shader_parameter("estrellas", 1.0 if (espacio or estilo == "C") else 0.0)
	sm.set_shader_parameter("nubes", 0.0 if estilo == "C" else 0.8)
	sky.sky_material = sm
	env.sky = sky
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	if espacio:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = P.relleno
		env.ambient_light_energy = {"A": 0.12, "B": 0.35, "C": 0.08}[estilo]
	else:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = {"A": 0.35, "B": 0.45, "C": 0.25}[estilo]
		env.fog_enabled = true
		env.fog_light_color = P.horizonte
		env.fog_density = {"A": 0.0018, "B": 0.0012, "C": 0.004}[estilo]
		env.fog_sky_affect = 0.0
		env.fog_aerial_perspective = 0.6
	env.glow_enabled = true
	env.glow_hdr_threshold = 1.0
	match estilo:
		"A":
			env.tonemap_mode = Environment.TONE_MAPPER_AGX
			env.tonemap_exposure = 1.1
			env.glow_intensity = 0.9
			env.glow_bloom = 0.04
			env.ssao_enabled = true
			env.adjustment_enabled = true
			env.adjustment_contrast = 1.12
			env.adjustment_saturation = 1.15
		"B":
			env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
			env.glow_intensity = 0.25
			env.adjustment_enabled = true
			env.adjustment_saturation = 1.12
		"C":
			env.tonemap_mode = Environment.TONE_MAPPER_ACES
			env.glow_intensity = 1.5
			env.glow_bloom = 0.12
			env.glow_hdr_threshold = 0.8
			env.set_glow_level(5, 1.0)
			env.set_glow_level(6, 1.0)
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func _luz(rot: Vector3, color: Color, energia: float, sombras: bool, solo_luz := false) -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = rot
	l.light_color = color
	l.light_energy = energia
	l.shadow_enabled = sombras
	l.directional_shadow_max_distance = 120.0
	if solo_luz:
		l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(l)
	return l


func _camara(pos: Vector3, mirar: Vector3, fov: float) -> void:
	var c := Camera3D.new()
	c.fov = fov
	c.far = 5000.0
	add_child(c)
	c.position = pos
	c.look_at(mirar)
	c.current = true


func _rotulo() -> void:
	var capa := CanvasLayer.new()
	var l := Label.new()
	l.text = {"A": "A · Bajo poligonaje cinematográfico", "B": "B · Ilustrado", "C": "C · Neón retrofuturista"}[estilo]
	l.position = Vector2(36, 28)
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	capa.add_child(l)
	add_child(capa)


# ---------------------------------------------------------------- nave

func _nave() -> Node3D:
	var n := Node3D.new()
	var suave := estilo == "B"
	var m_casco := _mat(P.casco, 0.55, 0.38)
	var m_casco2 := _mat(P.casco2, 0.7, 0.45)
	var m_acento := _mat(P.acento, 0.2, 0.5, 0.6 if estilo == "C" else 0.0)
	var m_cristal := _mat(P.cristal, 0.9, 0.06, 0.4 if estilo != "B" else 0.0, P.motor * 0.6)

	var secs := []
	for d in [[-4.6, 0.12, 0.08], [-3.2, 0.55, 0.38], [-1.4, 0.95, 0.62], [0.8, 1.1, 0.72], [2.6, 1.0, 0.62], [3.2, 0.72, 0.45]]:
		secs.append(_anillo(d[0], d[1], d[2]))
	_poner(_malla(_loft(secs), suave), m_casco, Vector3.ZERO, Vector3.ZERO, n)

	var cab := []
	for d in [[-2.9, 0.05, 0.04, 0.42], [-2.1, 0.36, 0.26, 0.52], [-0.8, 0.42, 0.32, 0.58], [0.3, 0.18, 0.14, 0.55]]:
		cab.append(_anillo(d[0], d[1], d[2], d[3]))
	_poner(_malla(_loft(cab), suave), m_cristal, Vector3.ZERO, Vector3.ZERO, n)

	for lado in [-1.0, 1.0]:
		var alas := []
		for d in [[0.85, -0.8, 2.6, 0.14, -0.1], [2.6, 0.8, 2.8, 0.09, -0.25], [4.3, 1.9, 2.9, 0.04, -0.36]]:
			var x: float = d[0] * lado
			var s := PackedVector3Array([Vector3(x, d[4], d[1]), Vector3(x, d[4] + d[3], (d[1] + d[2]) * 0.5),
				Vector3(x, d[4], d[2]), Vector3(x, d[4] - d[3], (d[1] + d[2]) * 0.5)])
			alas.append(s)
		_poner(_malla(_loft(alas), suave), m_casco, Vector3.ZERO, Vector3.ZERO, n)
		var punta := []
		for d in [[3.7, 1.55, 2.95, 0.07, -0.33], [4.42, 1.95, 2.98, 0.06, -0.37]]:
			var x: float = d[0] * lado
			punta.append(PackedVector3Array([Vector3(x, d[4], d[1]), Vector3(x, d[4] + d[3], (d[1] + d[2]) * 0.5),
				Vector3(x, d[4], d[2]), Vector3(x, d[4] - d[3], (d[1] + d[2]) * 0.5)]))
		_poner(_malla(_loft(punta), suave), m_acento, Vector3.ZERO, Vector3.ZERO, n)
		# motor
		var mx: float = 1.3 * lado
		_poner(_cil(0.42, 0.5, 3.0, 10), m_casco2, Vector3(mx, -0.05, 1.9), Vector3(90, 0, 0), n, true)
		_poner(_cil(0.54, 0.46, 0.45, 10), m_casco, Vector3(mx, -0.05, 3.55), Vector3(90, 0, 0), n, true)
		_poner(_cil(0.38, 0.38, 0.06, 16), _mat(P.motor, 0, 1, 7.0), Vector3(mx, -0.05, 3.78), Vector3(90, 0, 0), n, true, false)
		var est := ShaderMaterial.new()
		est.shader = _sh_estela
		est.set_shader_parameter("color", P.motor)
		est.set_shader_parameter("energia", 2.0)
		var estela := _poner(_cil(0.36, 0.03, 2.6, 16), est, Vector3(mx, -0.05, 3.8 + 1.3), Vector3(-90, 0, 0), n, true, false)
		estela.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# luz de navegación
		var col_nav := Color(1, 0.15, 0.1) if lado < 0 else Color(0.1, 1, 0.35)
		var sm := SphereMesh.new()
		sm.radius = 0.08
		sm.height = 0.16
		_poner(sm, _mat(col_nav, 0, 1, 8.0), Vector3(4.45 * lado, -0.37, 2.5), Vector3.ZERO, n, true, false)

	var deriva := []
	for d in [[0.45, 0.6, 3.1, 0.09], [1.7, 2.3, 3.2, 0.04]]:
		deriva.append(PackedVector3Array([Vector3(0, d[0], d[1]), Vector3(d[3], d[0], (d[1] + d[2]) * 0.5),
			Vector3(0, d[0], d[2]), Vector3(-d[3], d[0], (d[1] + d[2]) * 0.5)]))
	_poner(_malla(_loft(deriva), suave), m_casco, Vector3.ZERO, Vector3.ZERO, n)
	_poner(_caja(Vector3(0.22, 0.05, 3.2)), m_acento, Vector3(0, 0.72, 1.3), Vector3.ZERO, n, true)
	for z in [-0.5, 0.6, 1.7]:
		for lado in [-1.0, 1.0]:
			_poner(_caja(Vector3(0.12, 0.3, 0.7)), m_casco2, Vector3(1.0 * lado, 0.12, z), Vector3(0, 0, -20 * lado), n, true)
	return n


# ---------------------------------------------------------------- estación

func _estacion() -> Node3D:
	var e := Node3D.new()
	var m_casco := _mat(P.casco, 0.6, 0.4)
	var m_casco2 := _mat(P.casco2, 0.7, 0.45)
	var m_luz := _mat(P.horizonte if estilo != "C" else P.linea2, 0, 1, 5.0)
	var m_panel := _mat(Color(0.08, 0.14, 0.3) if estilo != "B" else Color(0.3, 0.45, 0.8), 0.8, 0.25,
		0.5 if estilo == "C" else 0.0, P.motor)
	_poner(_cil(5, 5, 18, 10), m_casco2, Vector3.ZERO, Vector3.ZERO, e, true)
	_poner(_cil(1.5, 5, 4, 10), m_casco, Vector3(0, 11, 0), Vector3.ZERO, e, true)
	_poner(_cil(5, 2.5, 4, 10), m_casco, Vector3(0, -11, 0), Vector3.ZERO, e, true)
	var toro := TorusMesh.new()
	toro.inner_radius = 21
	toro.outer_radius = 25
	toro.rings = 32
	toro.ring_segments = 6
	_poner(toro, m_casco, Vector3.ZERO, Vector3.ZERO, e, true)
	for i in 4:
		_poner(_caja(Vector3(1.2, 1.2, 18)), m_casco2, Vector3.ZERO, Vector3(0, 45 + 90 * i, 0), e, true).position = \
			Vector3(sin(deg_to_rad(45 + 90 * i)), 0, cos(deg_to_rad(45 + 90 * i))) * 13.0
	for i in 32:
		var a := TAU * i / 32.0
		_poner(_caja(Vector3(0.5, 0.7, 1.6)), m_luz, Vector3(sin(a), 0, cos(a)) * 25.05, Vector3(0, rad_to_deg(a), 0), e, false, false)
	for lado in [-1.0, 1.0]:
		_poner(_caja(Vector3(14, 0.3, 0.3)), m_casco2, Vector3(8 * lado, 15, 0), Vector3.ZERO, e)
		for k in 3:
			_poner(_caja(Vector3(3.6, 0.12, 6)), m_panel, Vector3((4 + k * 4.2) * lado, 15, 0), Vector3(25, 0, 0), e)
	var dock := TorusMesh.new()
	dock.inner_radius = 2.4
	dock.outer_radius = 2.8
	dock.rings = 24
	dock.ring_segments = 6
	_poner(dock, _mat(P.motor, 0, 1, 5.0), Vector3(0, -13.1, 0), Vector3.ZERO, e, true, false)
	_poner(_cil(0.08, 0.08, 9, 6), m_casco, Vector3(0, 17.5, 0), Vector3.ZERO, e, true)
	var sm := SphereMesh.new()
	sm.radius = 0.35
	sm.height = 0.7
	_poner(sm, _mat(Color(1, 0.2, 0.15), 0, 1, 10.0), Vector3(0, 22, 0), Vector3.ZERO, e, true, false)
	return e


func _roca(radio: float, semilla: int) -> MeshInstance3D:
	var forma := Vector3(_rng.randf_range(0.8, 1.2), _rng.randf_range(0.6, 0.95), _rng.randf_range(0.8, 1.3))
	var mesh := _malla(_icoesfera(radio, 0.45, semilla, forma), estilo == "B")
	var tono: Color = P.roca.lerp(P.roca * 1.35, _rng.randf())
	return _poner(mesh, _mat(tono, 0.1, 0.9), Vector3.ZERO,
		Vector3(_rng.randf_range(0, 360), _rng.randf_range(0, 360), 0), self, false)


func _planeta(pos: Vector3, radio: float, rejilla := false) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = radio
	sm.height = radio * 2
	sm.radial_segments = 96
	sm.rings = 48
	var m := ShaderMaterial.new()
	m.shader = _sh_planeta
	m.set_shader_parameter("c1", P.planeta1)
	m.set_shader_parameter("c2", P.planeta2)
	m.set_shader_parameter("atm", P.atm)
	m.set_shader_parameter("rejilla", rejilla)
	m.set_shader_parameter("col_rejilla", P.get("linea2", P.linea))
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees = Vector3(20, 30, -15)
	add_child(mi)
	return mi


func _montar_espacio() -> void:
	_luz(Vector3(-25, 120, 0), P.sol, {"A": 2.4, "B": 1.1, "C": 1.0}[estilo], true)
	_luz(Vector3(20, -40, 0), P.relleno, {"A": 0.35, "B": 0.4, "C": 1.0}[estilo], false, true)
	var nave := _nave()
	nave.rotation_degrees = Vector3(4, -14, 14)
	add_child(nave)
	var e := _estacion()
	e.position = Vector3(-45, 8, -120)
	e.rotation_degrees = Vector3(18, 30, 12)
	add_child(e)
	var otra := _nave()
	otra.position = Vector3(-30, 3, -85)
	otra.rotation_degrees = Vector3(0, 70, -10)
	otra.scale = Vector3.ONE * 0.7
	add_child(otra)
	_planeta(Vector3(230, -150, -620), 300, estilo == "C")
	var cam := Vector3(6.5, 2.6, 9.5)
	var hecho := 0
	var i := 0
	while hecho < 30:
		i += 1
		var d := _rng.randf_range(22, 170)
		var a := _rng.randf_range(-0.6, 1.5)
		var pos := Vector3(sin(a) * d * 0.9 + 25, _rng.randf_range(-16, 8), -cos(a) * d * 0.7 - 20)
		var rumbo := (e.position - cam).normalized()
		var rel := pos - cam
		if (rel - rumbo * rel.dot(rumbo)).length() < 18.0:
			continue
		var r := _roca(_rng.randf_range(0.8, 4.5), i)
		r.position = pos
		hecho += 1
	var cerca := _roca(3.2, 99)
	cerca.position = Vector3(11, -4.5, -3)
	_camara(Vector3(6.5, 2.6, 9.5), Vector3(-2.0, 0.2, -4.0), 55)


# ---------------------------------------------------------------- base

func _montar_base() -> void:
	var sol_rot: Vector3 = {"A": Vector3(-16, -125, 0), "B": Vector3(-48, -140, 0), "C": Vector3(-35, -60, 0)}[estilo]
	_luz(sol_rot, P.sol if estilo != "C" else Color(0.5, 0.6, 1.0), {"A": 1.5, "B": 1.0, "C": 0.35}[estilo], true)
	_terreno()
	_granja()
	_habitat()
	var plataforma := _poner(_cil(6, 6.3, 0.3, 16), _mat(P.casco2, 0.6, 0.5), Vector3(15, 0.15, -6), Vector3.ZERO, self, true)
	for i in 8:
		var a := TAU * i / 8.0
		_poner(_caja(Vector3(0.3, 0.1, 0.3)), _mat(P.motor, 0, 1, 6.0), plataforma.position + Vector3(sin(a), 0.2, cos(a)) * 5.6,
			Vector3.ZERO, self, false, false)
	var nave := _nave()
	nave.position = Vector3(15, 1.6, -6)
	nave.rotation_degrees = Vector3(0, 140, 0)
	nave.scale = Vector3.ONE * 1.25
	add_child(nave)
	for est in nave.get_children():
		if est is MeshInstance3D and (est as MeshInstance3D).material_override is ShaderMaterial \
				and ((est as MeshInstance3D).material_override as ShaderMaterial).shader == _sh_estela:
			est.visible = false
	for lado in [-1.0, 1.0]:
		_poner(_cil(0.12, 0.12, 1.4, 6), _mat(P.casco2, 0.6, 0.5), Vector3(lado * 1.3, -0.9, 0.5), Vector3.ZERO, nave, true)
	_poner(_cil(0.12, 0.12, 1.4, 6), _mat(P.casco2, 0.6, 0.5), Vector3(0, -0.9, -2.8), Vector3.ZERO, nave, true)
	# árboles y rocas
	for i in 22:
		var a := _rng.randf_range(0, TAU)
		var d := _rng.randf_range(24, 46)
		var p := Vector3(sin(a) * d, 0, cos(a) * d)
		if Vector2(p.x - 27, p.z - 29).length() < 24.0:
			continue
		_arbol(p + Vector3(0, _altura(p.x, p.z), 0), i)
	for i in 18:
		var a := _rng.randf_range(0, TAU)
		var d := _rng.randf_range(10, 40)
		var p := Vector3(sin(a) * d, 0, cos(a) * d)
		if Vector2(p.x - 27, p.z - 29).length() < 24.0:
			continue
		var r := _poner(_malla(_icoesfera(_rng.randf_range(0.4, 1.6), 0.4, 300 + i, Vector3(1, 0.6, 1)), estilo == "B"),
			_mat(P.piedra, 0, 0.9), p + Vector3(0, _altura(p.x, p.z), 0), Vector3(0, _rng.randf_range(0, 360), 0))
		r.position.y += 0.1
	_ruinas(Vector3(-20, 0, 14))
	# planeta con anillos en el cielo
	var pl := _planeta(Vector3(-500, 330, -1300), 170, estilo == "C")
	var anillo := TorusMesh.new()
	anillo.inner_radius = 220
	anillo.outer_radius = 340
	anillo.rings = 96
	anillo.ring_segments = 4
	var ma := _mat(P.planeta1.lerp(Color.WHITE, 0.3), 0, 1, 0.3 if estilo != "C" else 2.0, P.atm)
	ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ma.albedo_color.a = 0.55
	ma.disable_fog = true
	ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var mi := MeshInstance3D.new()
	mi.mesh = anillo
	mi.material_override = ma
	mi.scale = Vector3(1, 0.01, 1)
	pl.add_child(mi)
	_camara(Vector3(27, 16, 29), Vector3(-1, 0, -3), 46)


func _altura(x: float, z: float) -> float:
	var d := Vector2(x, z).length()
	var f := smoothstep(20.0, 36.0, d)
	var r := FastNoiseLite.new()
	r.seed = 3
	r.frequency = 0.03
	return (r.get_noise_2d(x, z) * 7.0 + 2.0) * f


func _terreno() -> void:
	var n := 44
	var tam := 3.0
	var o := n * tam * 0.5
	var tris := []
	var cols := []
	var ruido := FastNoiseLite.new()
	ruido.seed = 11
	ruido.frequency = 0.08
	for i in n:
		for j in n:
			var x0 := i * tam - o
			var z0 := j * tam - o
			var v00 := Vector3(x0, _altura(x0, z0), z0)
			var v10 := Vector3(x0 + tam, _altura(x0 + tam, z0), z0)
			var v01 := Vector3(x0, _altura(x0, z0 + tam), z0 + tam)
			var v11 := Vector3(x0 + tam, _altura(x0 + tam, z0 + tam), z0 + tam)
			for t in [[v00, v10, v11], [v00, v11, v01]]:
				var m: Vector3 = (t[0] + t[1] + t[2]) / 3.0
				tris.append([t[0], t[1], t[2], m - Vector3.UP])
				var k := ruido.get_noise_2d(m.x, m.z) * 0.5 + 0.5
				var c: Color = P.hierba.lerp(P.hierba2, k)
				if m.y > 3.5 and estilo != "C":
					c = c.lerp(P.piedra * 0.8, smoothstep(3.5, 6.0, m.y))
				cols.append(c)
	var mesh := _malla(tris, false, cols)
	var mat := _mat(Color.WHITE, 0, 0.95)
	mat.vertex_color_use_as_albedo = true
	mat.rim_enabled = false
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_poner(mesh, mat, Vector3.ZERO, Vector3.ZERO, self, false, false)
	if estilo == "C":
		var lineas := PackedVector3Array()
		for k in range(0, n + 1, 2):
			for q in n * 2:
				var a0 := q * tam * 0.5 - o
				var a1 := a0 + tam * 0.5
				var fx := k * tam - o
				lineas.append_array([Vector3(fx, _altura(fx, a0) + 0.03, a0), Vector3(fx, _altura(fx, a1) + 0.03, a1)])
				lineas.append_array([Vector3(a0, _altura(a0, fx) + 0.03, fx), Vector3(a1, _altura(a1, fx) + 0.03, fx)])
		var am := ArrayMesh.new()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = lineas
		am.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.material_override = _mat_linea(P.linea2, 1.6)
		add_child(mi)


func _granja() -> void:
	var tierra := _mat(P.tierra, 0, 1)
	var cultivos := ["trigo", "baya", "magma", "flor", "trigo", "brote"]
	for i in 6:
		var cx := -3.0 + (i % 3) * 5.2
		var cz := 2.0 + int(i / 3) * 5.2
		_poner(_caja(Vector3(4.2, 0.35, 4.2)), tierra, Vector3(cx, 0.17, cz), Vector3.ZERO, self, false)
		for a in 3:
			for b in 3:
				_planta(cultivos[i], Vector3(cx - 1.3 + a * 1.3, 0.35, cz - 1.3 + b * 1.3))
	# valla
	var mv := _mat(P.casco2 if estilo != "B" else Color(0.55, 0.4, 0.28), 0.3, 0.7)
	for k in 13:
		var x := -6.0 + k * 1.35
		for z in [-1.0, 14.0]:
			_poner(_caja(Vector3(0.15, 1.0, 0.15)), mv, Vector3(x, 0.5, z), Vector3.ZERO, self, true)
	for z in [-1.0, 14.0]:
		_poner(_caja(Vector3(16.3, 0.08, 0.08)), mv, Vector3(2.1, 0.8, z), Vector3.ZERO, self, true)
	# farolas
	for p in [Vector3(-6.5, 0, -1.8), Vector3(10.5, 0, -1.8), Vector3(10.5, 0, 14.8)]:
		_poner(_cil(0.07, 0.1, 2.6, 6), mv, p + Vector3(0, 1.3, 0), Vector3.ZERO, self, true)
		var sm := SphereMesh.new()
		sm.radius = 0.22
		sm.height = 0.44
		var col_l: Color = Color(1.0, 0.75, 0.45) if estilo != "C" else P.linea
		_poner(sm, _mat(col_l, 0, 1, 6.0), p + Vector3(0, 2.7, 0), Vector3.ZERO, self, true, false)
		var o := OmniLight3D.new()
		o.light_color = col_l
		o.light_energy = {"A": 1.5, "B": 0.6, "C": 3.0}[estilo]
		o.omni_range = 7.0
		o.position = p + Vector3(0, 2.6, 0)
		add_child(o)


func _planta(tipo: String, p: Vector3) -> void:
	var verde := Color(0.25, 0.55, 0.2) if estilo != "C" else Color(0.03, 0.05, 0.04)
	if estilo == "B":
		verde = Color(0.35, 0.7, 0.3)
	var jit := Vector3(_rng.randf_range(-0.15, 0.15), 0, _rng.randf_range(-0.15, 0.15))
	p += jit
	match tipo:
		"trigo":
			var oro := Color(0.95, 0.75, 0.25)
			for k in 3:
				var off := Vector3(_rng.randf_range(-0.2, 0.2), 0, _rng.randf_range(-0.2, 0.2))
				var alto := _rng.randf_range(0.9, 1.3)
				_poner(_cil(0.02, 0.03, alto, 4), _mat(verde.lerp(oro, 0.5), 0, 1), p + off + Vector3(0, alto * 0.5, 0), Vector3.ZERO, self, true, false)
				_poner(_cil(0.0, 0.07, 0.35, 5), _mat(oro, 0, 0.7, 0.8 if estilo != "B" else 0.0, Color(1, 0.7, 0.2)),
					p + off + Vector3(0, alto + 0.15, 0), Vector3.ZERO, self, true, estilo == "B")
		"baya":
			var arb := _malla(_icoesfera(0.45, 0.3, _rng.randi(), Vector3(1, 0.8, 1)), estilo == "B")
			_poner(arb, _mat(verde * 0.85, 0, 0.9), p + Vector3(0, 0.35, 0), Vector3.ZERO, self, false)
			for k in 5:
				var sm := SphereMesh.new()
				sm.radius = 0.08
				sm.height = 0.16
				var d := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(0.2, 1), _rng.randf_range(-1, 1)).normalized() * 0.42
				_poner(sm, _mat(Color(0.55, 0.85, 1.0), 0.2, 0.3, 2.0 if estilo != "B" else 0.0), p + Vector3(0, 0.35, 0) + d, Vector3.ZERO, self, true, false)
		"magma":
			for k in 4:
				_poner(_cil(0.0, 0.08, 0.6, 4), _mat(verde * 0.7, 0, 1), p + Vector3(0, 0.45, 0), Vector3(_rng.randf_range(-30, 30), k * 90, _rng.randf_range(-30, 30)), self, true, false)
			var bulbo := _malla(_icoesfera(0.25, 0.2, _rng.randi()), estilo == "B")
			_poner(bulbo, _mat(Color(0.95, 0.3, 0.08), 0, 0.6, 2.5 if estilo != "B" else 0.0, Color(1, 0.35, 0.05)), p + Vector3(0, 0.1, 0), Vector3.ZERO, self, false)
		"flor":
			_poner(_cil(0.02, 0.03, 0.8, 4), _mat(verde, 0, 1), p + Vector3(0, 0.4, 0), Vector3.ZERO, self, true, false)
			for k in 5:
				_poner(_cil(0.0, 0.12, 0.35, 4), _mat(Color(0.75, 0.35, 1.0), 0, 0.5, 2.0 if estilo != "B" else 0.0, Color(0.8, 0.3, 1)),
					p + Vector3(0, 0.85, 0), Vector3(70, k * 72, 0), self, true, false)
			var c := SphereMesh.new()
			c.radius = 0.08
			c.height = 0.16
			_poner(c, _mat(Color(1, 0.9, 0.5), 0, 1, 3.0), p + Vector3(0, 0.88, 0), Vector3.ZERO, self, true, false)
		_:
			_poner(_cil(0.0, 0.06, 0.25, 4), _mat(verde, 0, 1), p + Vector3(0, 0.12, 0), Vector3.ZERO, self, true, false)


func _habitat() -> void:
	var m := _mat(P.casco, 0.4, 0.5)
	var m2 := _mat(P.casco2, 0.6, 0.5)
	var cristal := _mat(P.cristal if estilo != "A" else Color(0.3, 0.5, 0.6), 0.6, 0.08, 0.3 if estilo == "C" else 0.0, P.motor)
	if estilo == "A":
		cristal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cristal.albedo_color.a = 0.55
	var c := Vector3(-13, 0, -9)
	_poner(_cil(5, 5.3, 3.2, 8), m, c + Vector3(0, 1.6, 0), Vector3.ZERO, self, true)
	_poner(_cil(5.4, 5.4, 0.3, 8), m2, c + Vector3(0, 3.3, 0), Vector3.ZERO, self, true)
	var cupula := SphereMesh.new()
	cupula.radius = 4.8
	cupula.height = 4.8
	cupula.is_hemisphere = true
	cupula.radial_segments = 16
	cupula.rings = 5
	_poner(cupula, cristal, c + Vector3(0, 3.4, 0), Vector3.ZERO, self, true)
	var calida: Color = Color(1.0, 0.72, 0.4) if estilo != "C" else P.linea2
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		if i == 1:
			_poner(_caja(Vector3(1.6, 2.4, 0.3)), _mat(calida, 0, 1, 4.0), c + Vector3(sin(a), 0, cos(a)) * 5.05 + Vector3(0, 1.2, 0),
				Vector3(0, rad_to_deg(a), 0), self, false, false)
		else:
			_poner(_caja(Vector3(1.4, 0.5, 0.2)), _mat(calida, 0, 1, 3.0), c + Vector3(sin(a), 0, cos(a)) * 5.1 + Vector3(0, 2.2, 0),
				Vector3(0, rad_to_deg(a), 0), self, false, false)
	var interior := OmniLight3D.new()
	interior.light_color = calida
	interior.light_energy = 2.0
	interior.omni_range = 9.0
	interior.position = c + Vector3(0, 3.5, 0)
	add_child(interior)
	# taller / fábrica
	var t := Vector3(-3, 0, -15)
	_poner(_caja(Vector3(7, 3.4, 5)), m, t + Vector3(0, 1.7, 0), Vector3.ZERO, self, true)
	var tejado := []
	var a1 := PackedVector3Array([Vector3(-3.8, 3.4, -2.8), Vector3(0, 5.0, -2.8), Vector3(3.8, 3.4, -2.8)])
	var a2 := PackedVector3Array([Vector3(-3.8, 3.4, 2.8), Vector3(0, 5.0, 2.8), Vector3(3.8, 3.4, 2.8)])
	tejado = _loft([a1, a2])
	_poner(_malla(tejado, false), m2, t, Vector3.ZERO, self, false)
	for k in 2:
		_poner(_cil(0.35, 0.4, 2.5, 8), m2, t + Vector3(-2 + k * 1.2, 5.2, 1.0), Vector3.ZERO, self, true)
	_poner(_caja(Vector3(2.4, 2.6, 0.2)), _mat(P.acento, 0.3, 0.5, 0.5 if estilo == "C" else 0.0), t + Vector3(1.5, 1.3, 2.55), Vector3.ZERO, self, true)
	_poner(_cil(0.9, 0.9, 7.5, 10), m2, (c + t) * 0.5 + Vector3(1.2, 1.0, 0.3), Vector3(90, -33, 0), self, true)


func _arbol(p: Vector3, i: int) -> void:
	var alto := _rng.randf_range(2.5, 5.0)
	_poner(_cil(0.15, 0.3, alto, 6), _mat(Color(0.3, 0.22, 0.18) if estilo != "C" else P.casco, 0, 1), p + Vector3(0, alto * 0.5, 0), Vector3.ZERO, self, true)
	var col: Color = P.arbol if i % 3 != 0 else P.arbol2
	var copa := _malla(_icoesfera(_rng.randf_range(1.4, 2.4), 0.35, 500 + i, Vector3(1, 1.25, 1)), estilo == "B")
	_poner(copa, _mat(col, 0, 0.85), p + Vector3(0, alto + 0.8, 0), Vector3(0, _rng.randf_range(0, 360), 0), self, false)


func _ruinas(p: Vector3) -> void:
	var piedra := _mat(P.piedra * 0.85, 0, 0.95)
	var ambar: Color = Color(1.0, 0.6, 0.1) if estilo != "C" else P.linea2
	var base_y := _altura(p.x, p.z)
	for k in 3:
		_poner(_caja(Vector3(1.2, 1.2, 1.2)), piedra, p + Vector3(-2.2, base_y + 0.6 + k * 1.2, 0), Vector3(0, k * 7, 0), self, true)
	for k in 2:
		_poner(_caja(Vector3(1.2, 1.2, 1.2)), piedra, p + Vector3(2.2, base_y + 0.6 + k * 1.2, 0), Vector3(0, -k * 9, 0), self, true)
	_poner(_caja(Vector3(5.8, 0.9, 1.3)), piedra, p + Vector3(-0.3, base_y + 4.0, 0), Vector3(0, 0, -9), self, true)
	_poner(_caja(Vector3(1.3, 1.0, 1.1)), piedra, p + Vector3(3.5, base_y + 0.4, 1.2), Vector3(20, 30, 70), self, true)
	_poner(_caja(Vector3(0.7, 0.7, 0.08)), _mat(ambar, 0, 1, 6.0), p + Vector3(-2.2, base_y + 1.8, 0.62), Vector3(0, 0, 45), self, false, false)
	var o := OmniLight3D.new()
	o.light_color = ambar
	o.light_energy = 1.5
	o.omni_range = 5.0
	o.position = p + Vector3(-2.2, base_y + 1.8, 1.2)
	add_child(o)
