shader_type spatial;
render_mode unshaded, cull_disabled;
// Wall torch flames (v0.4.381): each flame licks upward and flickers on its own timer.
// Pixel-stepped colour bands keep it in the game's pixel-art look.

varying float h;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float seed = fract(sin(dot(wp.xz, vec2(12.9898, 78.233))) * 43758.5453) * 6.28;
	h = clamp(VERTEX.y / 0.14 * 0.5 + 0.5, 0.0, 1.0);   // 0 bottom, 1 tip
	float t = TIME * 7.0 + seed;
	float lick = sin(t) * 0.5 + sin(t * 1.7 + 1.3) * 0.3 + sin(t * 3.1) * 0.2;
	VERTEX.y *= 1.0 + 0.25 * lick * h + 0.35 * h;
	VERTEX.xz *= 1.0 - 0.55 * h * h;
	VERTEX.x += sin(t * 0.9) * 0.03 * h;
	VERTEX.z += cos(t * 1.1) * 0.03 * h;
}

void fragment() {
	float band = floor(h * 4.0) / 3.0;
	vec3 col = mix(vec3(1.0, 0.92, 0.55), vec3(1.0, 0.45, 0.08), band);
	ALBEDO = col * 1.6;
}
