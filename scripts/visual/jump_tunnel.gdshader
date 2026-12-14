// Túnel de salto: estelas radiales que corren hacia el centro, del color de la estrella de destino.
shader_type canvas_item;

uniform vec3 color : source_color = vec3(0.6, 0.8, 1.0);
uniform float intensidad = 1.0;

float hash(float n) { return fract(sin(n) * 43758.5453); }

void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.78, 1.0);
	float r = length(p);
	float a = atan(p.y, p.x);
	float rayos = 0.0;
	for (int i = 0; i < 3; i++) {
		float n = float(i) * 37.0;
		float sector = floor((a + 3.1416) / 6.2832 * 90.0 + n);
		float vel = 0.6 + hash(sector) * 1.4;
		float fase = fract(hash(sector + 7.0) - TIME * vel * 0.6 + 1.0 / max(r, 0.02) * 0.08);
		rayos += smoothstep(0.92, 1.0, fase) * smoothstep(0.02, 0.4, r);
	}
	vec3 c = color * rayos * 1.6 + color * 0.25 * smoothstep(0.6, 0.0, r);
	c += vec3(1.0) * smoothstep(0.08, 0.0, r) * 0.8;
	float fondo = 1.0 - smoothstep(0.0, 0.9, r) * 0.2;
	COLOR = vec4(c * intensidad + vec3(0.0, 0.0, 0.02) * fondo, 1.0);
}
