shader_type spatial;
render_mode unshaded;
// Shrine orbs (v0.4.383): bob gently and pulse, each on its own timer.
uniform vec4 albedo : source_color = vec4(0.6, 0.8, 1.0, 1.0);

varying float pulse;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float seed = fract(sin(dot(wp.xz, vec2(12.9898, 78.233))) * 43758.5453) * 6.28;
	float t = TIME * 1.6 + seed;
	VERTEX.y += sin(t) * 0.05;
	pulse = 0.5 + 0.5 * sin(t * 1.3);
	VERTEX *= 1.0 + 0.06 * pulse;
}

void fragment() {
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = albedo.rgb * (0.9 + 0.35 * pulse) + vec3(0.25) * rim;
}
