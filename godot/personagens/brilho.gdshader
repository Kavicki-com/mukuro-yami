shader_type canvas_item;
// Soma uma cor por cima do sprite (como o tint com 'lighter' do HTML).
uniform vec4 cor : source_color = vec4(0.498, 0.847, 1.0, 1.0);
uniform float quanto = 0.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	c.rgb += cor.rgb * quanto * c.a;
	COLOR = c;
}
