// Cielo del espacio: nebulosas, polvo oscuro, estrellas y disco del sol.
// Los colores vienen de la ficha del sistema (guía de estilo, estilo A).
shader_type sky;

uniform vec3 fondo : source_color = vec3(0.004, 0.006, 0.016);
uniform vec3 neb1 : source_color = vec3(0.03, 0.26, 0.36);
uniform vec3 neb2 : source_color = vec3(0.55, 0.16, 0.06);
uniform float estrellas = 1.0;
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
	float n = fbm(d * 2.2);
	float n2 = fbm(d * 4.0 + vec3(7.0));
	float polvo = smoothstep(0.35, 0.65, fbm(d * 7.0 + vec3(3.0)));
	vec3 c = fondo;
	c += neb1 * smoothstep(0.38, 0.85, n) * 1.6;
	c += neb2 * pow(smoothstep(0.45, 0.9, n2), 2.0) * n * 2.4;
	c *= mix(0.45, 1.0, polvo);
	c += puntos(d) * estrellas;
	float s = dot(d, LIGHT0_DIRECTION);
	c += LIGHT0_COLOR * (smoothstep(tam_sol, tam_sol + 0.0002, s) * 12.0 + pow(max(s, 0.0), 300.0) * 1.2 + pow(max(s, 0.0), 12.0) * 0.12);
	COLOR = c;
}
