shader_type canvas_item;
// Backdrop: a gradient, drifting mist and slanting light.
uniform vec4 top : source_color;
uniform vec4 low : source_color;
uniform vec4 fog : source_color;
uniform vec2 cam;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	return noise(p) * 0.55 + noise(p * 2.1 + 7.3) * 0.3 + noise(p * 4.3 + 1.7) * 0.15;
}
void fragment() {
	vec2 uv = UV;
	vec3 c = mix(top.rgb, low.rgb, smoothstep(0.0, 1.0, uv.y));
	vec2 q = vec2(uv.x * 1.78, uv.y) + cam * 0.00006;
	float mist = fbm(q * vec2(2.2, 5.0) + vec2(TIME * 0.018, 0.0));
	c = mix(c, fog.rgb, smoothstep(0.35, 0.95, mist) * 0.42 * smoothstep(0.1, 0.9, uv.y + 0.25));
	float s = q.x * 1.0 - q.y * 0.55;
	float shaft = smoothstep(0.52, 0.86, noise(vec2(s * 5.0 + TIME * 0.02, 3.0))) * (1.0 - uv.y);
	c += fog.rgb * shaft * 0.26;
	c += (hash(uv * 911.0 + fract(TIME)) - 0.5) / 160.0;
	COLOR = vec4(c, 1.0);
}
