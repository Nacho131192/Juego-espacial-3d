// Planeta con bandas y ruido, y atmósfera que brilla en el borde (guía de estilo).
shader_type spatial;
render_mode fog_disabled;

uniform vec3 c1 : source_color = vec3(0.6, 0.5, 0.4);
uniform vec3 c2 : source_color = vec3(0.3, 0.25, 0.2);
uniform vec3 atm : source_color = vec3(0.45, 0.65, 1.0);
uniform float atm_fuerza = 1.5;
uniform float bandas = 14.0;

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
	float b = sin(lp.y * bandas + n * 6.0) * 0.5 + 0.5;
	ALBEDO = mix(c1, c2, smoothstep(0.2, 0.8, b * 0.7 + n * 0.5));
	ROUGHNESS = 0.95;
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = atm * f * atm_fuerza;
}
