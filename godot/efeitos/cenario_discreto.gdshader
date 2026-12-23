shader_type canvas_item;
// Fundo com menos cor e menos contraste: o que se pisa, os inimigos e o Mukuro aparecem primeiro.
uniform float cor = 0.62;
uniform float forca = 0.7;
uniform vec3 base : source_color = vec3(0.15, 0.19, 0.24);

void fragment() {
	float l = dot(COLOR.rgb, vec3(0.3, 0.59, 0.11));
	COLOR.rgb = mix(base, mix(vec3(l), COLOR.rgb, cor), forca);
}
