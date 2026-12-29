shader_type canvas_item;
// Camada do meio: igual ao cenario_discreto, e a borda de baixo da arte some aos poucos no fundo.
uniform float cor = 0.62;
uniform float forca = 0.7;
uniform vec3 base : source_color = vec3(0.15, 0.19, 0.24);
uniform float corte = 1.0;      // onde a arte acaba (0 a 1 da altura)
uniform float esfuma = 0.07;
uniform float some = 0.0;        // quanto do alto da arte some aos poucos (salas altas)

void fragment() {
	float l = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	COLOR.rgb = mix(base, mix(vec3(l), COLOR.rgb, cor), forca);
	COLOR.a *= 1.0 - smoothstep(corte - esfuma, corte, UV.y);
	if (some > 0.0) {
		COLOR.a *= smoothstep(0.0, some, UV.y);
	}
}
