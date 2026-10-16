shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;
varying vec2 ground;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f*f*(3.0-2.0*f);
	return mix(mix(hash(i), hash(i+vec2(1,0)), f.x), mix(hash(i+vec2(0,1)), hash(i+vec2(1,1)), f.x), f.y);
}
void vertex() { ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	vec2 drift = vec2(TIME * 0.032, sin(TIME * 0.13) * 0.16);
	vec2 p = ground * 0.84 + drift;
	float n = noise(p) * 0.55 + noise(p*2.1 + vec2(2.7, TIME*0.021)) * 0.30 + noise(p*4.3) * 0.15;
	float light = smoothstep(0.32, 0.64, n);
	ALBEDO = vec3(0.15, 0.22, 0.24);
	ALPHA = (1.0 - light) * 0.33;
}
