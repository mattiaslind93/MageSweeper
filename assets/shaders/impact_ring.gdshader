shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float opacity = 0.3;
void fragment() {
	float r = length(UV*2.0-1.0);
	float ring = smoothstep(0.55, 0.72, r) * (1.0-smoothstep(0.73, 0.95, r));
	ALBEDO = vec3(0.51, 0.91, 0.74);
	ALPHA = ring * opacity;
}
