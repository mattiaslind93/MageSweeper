shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.44, 1.0, 0.78, 0.3);
void fragment() {
	float radius = length(UV * 2.0 - 1.0);
	float halo = pow(max(0.0, 1.0-radius), 2.5);
	ALBEDO = tint.rgb;
	ALPHA = halo * tint.a;
}
