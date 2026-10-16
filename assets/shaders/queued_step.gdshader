shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
void fragment() {
	float radius = length(UV - 0.5);
	float ring = smoothstep(0.40, 0.43, radius) * (1.0 - smoothstep(0.45, 0.48, radius));
	ALBEDO = vec3(0.54, 0.90, 0.76);
	ALPHA = ring * 0.60;
}
