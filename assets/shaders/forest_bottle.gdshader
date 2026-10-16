shader_type canvas_item;
uniform float fill_level = 0.0;
uniform float pulse = 0.0;
void fragment() {
	vec4 glass = texture(TEXTURE, UV);
	float body = smoothstep(0.20, 0.25, UV.x) * (1.0 - smoothstep(0.77, 0.82, UV.x));
	body *= smoothstep(0.40, 0.47, UV.y) * (1.0 - smoothstep(0.86, 0.91, UV.y));
	float height = mix(0.90, 0.46, fill_level);
	float fill = smoothstep(height - 0.007, height + 0.007, UV.y) * body * step(0.01, fill_level);
	vec3 juice = mix(vec3(0.48, 0.26, 0.65), vec3(0.82, 0.57, 0.93), pulse);
	float brush = dot(glass.rgb, vec3(0.333));
	glass.rgb = mix(glass.rgb, juice * (0.60 + brush), fill * 0.83);
	glass.rgb += vec3(0.65, 0.46, 0.75) * exp(-abs(UV.y - height) * 230.0) * body * step(0.01, fill_level) * 0.6;
	COLOR = glass;
}
