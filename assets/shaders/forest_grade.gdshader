shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene_color : hint_screen_texture, filter_linear;
void fragment() {
	vec3 scene = texture(scene_color, SCREEN_UV).rgb;
	vec2 p = SCREEN_UV * 2.0 - 1.0;
	float vignette = smoothstep(0.25, 1.48, length(p * vec2(0.83, 0.76)));
	scene *= 1.0 - vignette * 0.26;
	float shade = 1.0-smoothstep(0.12, 0.65, dot(scene, vec3(0.299, 0.587, 0.114)));
	scene = mix(scene, scene * vec3(0.88, 0.96, 1.06), shade * 0.35);
	COLOR = vec4(scene, 1.0);
}
