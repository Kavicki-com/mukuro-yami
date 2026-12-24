shader_type canvas_item;
// Duas camadas de riscos inclinados: a de perto é maior e mais rápida.

uniform float forca = 0.5;
uniform vec2 camera = vec2(0.0);

float acaso(float n) { return fract(sin(n * 127.1) * 43758.5453); }

float camada(vec2 p, float larg, float comp, float vel, float risco) {
	p.x += p.y * 0.16;
	float col = floor(p.x / larg);
	float h = acaso(col);
	float y = p.y / comp - TIME * vel * (0.85 + 0.3 * h) + h * 17.0;
	float cai = acaso(col * 3.7 + floor(y) * 11.3);
	float fy = fract(y);
	float x = abs(fract(p.x / larg) - 0.2 - 0.6 * cai) * larg;
	return step(0.45, cai) * (1.0 - smoothstep(risco * 0.4, risco, x)) * smoothstep(0.0, 0.25, fy) * (1.0 - smoothstep(0.28, 0.34, fy));
}

void fragment() {
	vec2 p = UV * vec2(1536.0, 864.0);
	float a = camada(p + camera * 0.6, 26.0, 210.0, 5.2, 1.3) * 0.45;
	a += camada(p + camera, 58.0, 380.0, 4.6, 2.0) * 0.7;
	COLOR = vec4(0.72, 0.82, 0.92, a * forca);
}
