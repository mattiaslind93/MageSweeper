shader_type spatial;
render_mode unshaded, cull_disabled, depth_prepass_alpha, fog_disabled;
uniform sampler2D art : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 haze_color : source_color = vec4(0.55, 0.57, 0.55, 1.0);
uniform float haze_amount = 0.0;
uniform float wind_strength = 0.0;
varying float wind_phase;
void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	wind_phase = TIME * 0.82 + origin.x * 0.61 + origin.z * 0.28;
	float tip = pow(1.0 - UV.y, 2.0);
	VERTEX.x += (sin(wind_phase) + sin(wind_phase * 1.73) * 0.32) * wind_strength * tip;
}
void fragment() {
	// Additional very small flutter inside the painted crown. The lower trunk
	// and exact contact seam remain fixed; independent cards use world phases.
	vec2 uv = UV;
	float crown = 1.0 - smoothstep(0.43, 0.70, UV.y);
	uv.x += sin(wind_phase * 1.3 + UV.y * 15.0) * crown * wind_strength * 0.027;
	vec4 paint = texture(art, uv);
	ALBEDO = mix(paint.rgb * COLOR.rgb, haze_color.rgb, haze_amount);
	ALPHA = paint.a * COLOR.a;
	ALPHA_SCISSOR_THRESHOLD = 0.55;
}
