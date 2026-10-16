shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform sampler2D soil : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 board_half = vec2(3.0, 4.0);
varying vec3 world_position;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i), hash(i+vec2(1,0)), f.x), mix(hash(i+vec2(0,1)), hash(i+vec2(1,1)), f.x), f.y);
}
void vertex() { world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = world_position.xz;
	vec3 detail = textureLod(soil, p * 0.16, 1.6).rgb;
	vec3 second = textureLod(soil, p.yx * 0.073 + vec2(0.13, 0.46), 2.0).rgb;
	float variation = noise(p * 0.47);
	vec3 earth = mix(detail, second, 0.35);
	float luminance = dot(earth, vec3(0.299, 0.587, 0.114));
	earth = mix(vec3(luminance), earth, 0.70) * vec3(1.02, 1.01, 0.94);
	float edge = smoothstep(0.3, 2.8, max(abs(p.x)-board_half.x, abs(p.y)-board_half.y));
	earth *= mix(1.16, 0.70, edge);
	// Broad moving canopy shade, not tile-shaped patches. Same coordinates at all zooms.
	float dapples = noise(p * 0.75 + vec2(sin(TIME*0.08)*0.12, 0.0));
	float light_patch = smoothstep(0.34, 0.75, dapples);
	ALBEDO = earth * mix(0.68, 1.19, light_patch) * mix(0.90, 1.07, variation);
	ROUGHNESS = 1.0;
}
