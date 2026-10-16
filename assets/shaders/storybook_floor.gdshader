shader_type spatial;
render_mode unshaded;
uniform sampler2D soil : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 board_half = vec2(3.0, 4.0);
varying vec3 world_position;
void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = world_position.xz;
	vec3 earth = texture(soil, p * 0.105).rgb;
	float edge = smoothstep(0.0, 3.4, max(abs(p.x) - board_half.x, abs(p.y) - board_half.y));
	ALBEDO = earth * vec3(1.05, 1.04, 1.02) * mix(1.0, 0.57, edge);
}
