shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float strength = 0.08;
uniform float phase = 0.0;
void fragment() {
	float sides = pow(max(0.0, sin(UV.x * 3.14159)), 2.0);
	float ends = smoothstep(0.0, 0.18, UV.y) * (1.0-smoothstep(0.68, 1.0, UV.y));
	ALBEDO = vec3(1.0, 0.75, 0.41);
	ALPHA = sides * ends * strength * (0.88 + sin(TIME*0.24+phase)*0.12);
}
