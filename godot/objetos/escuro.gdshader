shader_type canvas_item;
// Escuridão com clarões de borda mole que tremem um pouco, como luz de vaga-lume.

uniform vec2 tam = vec2(3072.0, 1728.0);
uniform float densa = 0.94;
uniform int quantas = 0;
uniform vec3 luz[12];

void fragment() {
	vec2 p = UV * tam;
	float claro = 0.0;
	float quente = 0.0;
	for (int i = 0; i < quantas; i++) {
		float r = luz[i].z * (1.0 + 0.03 * sin(TIME * 2.6 + float(i) * 1.9) + 0.015 * sin(TIME * 7.1 + float(i)));
		float d = distance(p, luz[i].xy);
		claro = max(claro, 1.0 - smoothstep(r * 0.45, r, d));
		quente = max(quente, (1.0 - smoothstep(0.0, r, d)) * (i == 1 ? 0.3 : 1.0));
	}
	vec3 cor = mix(vec3(0.012, 0.014, 0.03), vec3(0.30, 0.36, 0.10), quente * 0.55);
	COLOR = vec4(cor, mix(densa, 0.10 * quente, claro));
}
