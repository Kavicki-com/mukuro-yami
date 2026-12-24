shader_type canvas_item;
// Riacho fundo: superfície ondulando, duas camadas correndo em velocidades diferentes e fundo que escurece.

uniform float altura = 230.0;
uniform float corrente = 85.0;

void fragment() {
	vec2 tam = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 p = UV * tam;
	float topo = 13.0 + 4.5 * sin(p.x * 0.019 - TIME * 2.3) + 3.0 * sin(p.x * 0.047 - TIME * 3.7) + 1.5 * sin(p.x * 0.11 + TIME * 2.9);
	float y = p.y - topo;
	float d = clamp(y / (altura - topo), 0.0, 1.0);
	float torce = 5.0 * sin(y * 0.09 + TIME * 2.2 + p.x * 0.013);
	float ty = clamp(y * 0.8, 1.0, 184.0);
	vec3 a = texture(TEXTURE, vec2(p.x - TIME * corrente + torce, ty) / tam).rgb;
	vec3 b = texture(TEXTURE, vec2(p.x * 1.35 - TIME * corrente * 1.9 - torce + 700.0, clamp(ty * 1.2, 1.0, 184.0)) / tam).rgb;
	vec3 cor = mix(a, b, 0.42);
	// riscos de luz que correm perto da superfície
	float risco = sin(p.x * 0.035 - TIME * 4.2 + sin(y * 0.22) * 1.6) * sin(p.x * 0.012 - TIME * 1.7 + y * 0.12);
	cor += vec3(0.16, 0.27, 0.28) * smoothstep(0.55, 0.95, risco) * (1.0 - smoothstep(0.05, 0.4, d));
	cor = mix(cor, vec3(0.015, 0.05, 0.075), smoothstep(0.08, 0.75, d));
	cor = mix(vec3(0.62, 0.84, 0.84), cor, smoothstep(1.0, 5.5, y));
	COLOR = vec4(cor, smoothstep(-1.0, 1.0, y) * mix(0.8, 0.98, smoothstep(0.0, 0.45, d)));
}
