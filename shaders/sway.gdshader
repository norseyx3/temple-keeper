shader_type spatial;
// Grove canopies (v0.4.382): sway gently, each tree on its own timer. Pixel-stepped
// speckle keeps the leaves in the game's pixel-art look.
uniform vec4 albedo : source_color = vec4(0.35, 0.5, 0.25, 1.0);
uniform float amount = 0.05;

varying vec3 local;

void vertex() {
	local = VERTEX;
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float seed = fract(sin(dot(wp.xz, vec2(12.9898, 78.233))) * 43758.5453) * 6.28;
	float t = TIME * 1.3 + seed;
	float up = VERTEX.y + 0.3;   // the canopy's top moves most
	VERTEX.x += sin(t) * amount * up;
	VERTEX.z += sin(t * 0.8 + 1.7) * amount * 0.6 * up;
}

void fragment() {
	vec3 p = floor(local * 24.0);
	float n = fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453);
	ALBEDO = albedo.rgb * (0.82 + 0.3 * step(0.6, n) - 0.12 * step(n, 0.15));
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
