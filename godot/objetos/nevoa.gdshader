shader_type canvas_item;
// Névoa que corre devagar e abre um clarão em volta do Mukuro.

uniform vec2 tam = vec2(3000.0, 900.0);
uniform vec2 claro = vec2(0.0);
uniform float raio = 330.0;
uniform float densa = 0.8;

float h(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float n(vec2 p) {
	vec2 i = floor(p); vec2 f = p - i; f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1.0, 0.0)), f.x), mix(h(i + vec2(0.0, 1.0)), h(i + vec2(1.0, 1.0)), f.x), f.y);
}
float nuvem(vec2 p) { return n(p) * 0.55 + n(p * 2.1 + 7.3) * 0.3 + n(p * 4.3 + 1.7) * 0.15; }

void fragment() {
	vec2 p = UV * tam;
	float a = nuvem(vec2(p.x * 0.0022 - TIME * 0.05, p.y * 0.0045));
	float b = nuvem(vec2(p.x * 0.0035 + TIME * 0.08, p.y * 0.007 + 20.0));
	float m = clamp(0.62 + (a + b - 1.0) * 0.9, 0.0, 1.0);
	float d = distance(p, claro) + (a - 0.5) * 150.0;
	float abre = mix(0.12, 1.0, smoothstep(raio * 0.6, raio * 1.5, d));
	// no alto a névoa fica mais rala
	float alto = smoothstep(0.0, 0.45, UV.y) * 0.5 + 0.5;
	COLOR = vec4(mix(vec3(0.24, 0.32, 0.38), vec3(0.52, 0.61, 0.66), m), clamp(densa * (0.72 + m * 0.4), 0.0, 1.0) * abre * alto);
}
