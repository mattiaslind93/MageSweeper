shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
void fragment() {
	vec2 uv = SCREEN_UV;
	vec3 scene = texture(screen_texture, uv).rgb;
	// A broad, feathered vignette leaves the playable centre clear.
	float vignette = smoothstep(0.27, 0.78, length((uv - 0.5) * vec2(0.90, 1.0)));
	scene *= 1.0 - vignette * 0.26;
	// The offscreen sun stays upper left. Angular bands widen down the frame,
	// breathing slowly as the canopy crosses the light, rather than scrolling.
	vec2 ray = (uv - vec2(-0.21, -0.18)) * vec2(0.64, 1.0);
	float angle = atan(ray.x, ray.y);
	float shafts = pow(max(0.0, sin(angle * 39.0 + sin(TIME * 0.13) * 0.22)), 12.0);
	shafts += pow(max(0.0, sin(angle * 23.0 - 1.8 + sin(TIME * 0.09) * 0.15)), 24.0) * 0.45;
	float reach = exp(-length(ray) * 1.7) * smoothstep(0.9, 0.0, uv.x * 0.55 + uv.y * 0.35);
	vec3 glow = vec3(1.0, 0.88, 0.60) * shafts * reach * 0.15;
	scene = 1.0 - (1.0 - scene) * (1.0 - glow);
	COLOR = vec4(scene, 1.0);
}
