shader_type spatial;
render_mode cull_disabled;
// Rock-style blocks (v0.4.154, ian): soft pixel-stepped shading so blocks blend together.
//  - the top few rows of every wall face are darker, matching the dark block tops
//  - wall faces darken along an edge that is an outer or inner corner
//  - rock tops darken along an edge that touches gold or orichalcum
// INSTANCE_CUSTOM.r = top edges to darken (N 1, E 2, S 4, W 8)
// INSTANCE_CUSTOM.g = face edges to darken: face i (N 0, E 1, S 2, W 3) uses bits 2i (uv.x = 0 side) and 2i+1 (uv.x = 1 side)

uniform sampler2D tex : source_color, filter_nearest_mipmap;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool use_tex = true;
uniform float edge_dark = 0.5;
uniform float corner_dark = 0.38;
uniform float top_band = 0.34;
uniform float unexplored_dark = 0.55;   // INSTANCE_CUSTOM.b = 1: the player hasn't seen this block yet

varying vec3 n_model;
varying flat int top_mask;
varying flat int side_mask;
varying float hidden;

void vertex() {
	n_model = NORMAL;
	top_mask = int(INSTANCE_CUSTOM.r + 0.5);
	side_mask = int(INSTANCE_CUSTOM.g + 0.5);
	hidden = INSTANCE_CUSTOM.b;
}

float step_dark(float px, float strength) {
	// px = whole pixels from the edge: 0 -> full, 1 -> 2/3, 2 -> 1/3, 3+ -> none
	return strength * clamp(1.0 - px / 3.0, 0.0, 1.0);
}

void fragment() {
	vec4 c = use_tex ? texture(tex, UV) * tint : tint;
	float dark = 0.0;
	if (n_model.y > 0.5) {
		vec2 p = floor(UV * 32.0);
		if ((top_mask & 1) != 0) dark = max(dark, step_dark(p.y, edge_dark));
		if ((top_mask & 4) != 0) dark = max(dark, step_dark(31.0 - p.y, edge_dark));
		if ((top_mask & 8) != 0) dark = max(dark, step_dark(p.x, edge_dark));
		if ((top_mask & 2) != 0) dark = max(dark, step_dark(31.0 - p.x, edge_dark));
	} else {
		int face = n_model.z < -0.5 ? 0 : (n_model.x > 0.5 ? 1 : (n_model.z > 0.5 ? 2 : 3));
		float row = floor(UV.y * 48.0);
		dark = max(dark, top_band * clamp(1.0 - row / 8.0, 0.0, 1.0));
		float col = floor(UV.x * 32.0);
		if ((side_mask & (1 << (face * 2))) != 0) dark = max(dark, step_dark(col * 0.75, corner_dark));
		if ((side_mask & (1 << (face * 2 + 1))) != 0) dark = max(dark, step_dark((31.0 - col) * 0.75, corner_dark));
	}
	ALBEDO = c.rgb * (1.0 - dark) * (1.0 - unexplored_dark * hidden);
	ROUGHNESS = 0.95;
}
