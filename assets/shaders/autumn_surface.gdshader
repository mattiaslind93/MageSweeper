shader_type spatial;
render_mode diffuse_burley, specular_disabled, cull_disabled;
uniform sampler2D base_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float saturation = 0.82;
void fragment() {
	vec3 color = texture(base_color, UV).rgb;
	float value = dot(color, vec3(0.299, 0.587, 0.114));
	ALBEDO = mix(vec3(value), color, saturation) * tint.rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
}
