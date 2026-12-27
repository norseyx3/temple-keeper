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
uniform float unexplored_dark = 0.7;   // 0.55 until v0.4.363: the unknown reads darker and more solid
uniform float unexplored_note = 0.0;   // INSTANCE_CUSTOM.b = 1: the player hasn't seen this block yet
uniform float specular = 0.5;   // 0 with the "less shiny" option (v0.4.189)
uniform float glint = 0.0;    // 1 on gold and gems: bright pixels twinkle now and then (v0.4.373)
uniform float macro = 0.18;     // large soft patches of lighter and darker rock (v0.4.189)

varying vec3 n_model;
varying flat int top_mask;
varying flat int side_mask;
varying float hidden;
varying float crack;   // INSTANCE_CUSTOM.a: how far this block has been dug, 0..1 (v0.4.371)
varying vec2 cell;

void vertex() {
	n_model = NORMAL;
	top_mask = int(INSTANCE_CUSTOM.r + 0.5);
	side_mask = int(INSTANCE_CUSTOM.g + 0.5);
	hidden = INSTANCE_CUSTOM.b;
	crack = INSTANCE_CUSTOM.a;
	cell = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xz;
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x), f.y);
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
	// Per tile (whole cells, so each block stays one flat pixel-art tone), patchy at map scale.
	float m = value_noise(floor(cell) * 0.13) * 0.65 + value_noise(floor(cell) * 0.37 + 17.0) * 0.35;
	c.rgb *= 1.0 + macro * (m - 0.5) * 2.0;
	// Cracks spread across a block as Acolytes dig it (v0.4.371): pixel lines from a few
	// seeds, longer and more of them the further the digging has gone.
	float crack_line = 0.0;
	if (crack > 0.01) {
		vec2 px = floor(UV * vec2(32.0, n_model.y > 0.5 ? 32.0 : 48.0));
		float lines = 0.0;
		for (int k = 0; k < 4; k++) {
			if (float(k) > crack * 4.0) break;
			vec2 seed = vec2(hash2(floor(cell) + float(k) * 7.1), hash2(floor(cell) + float(k) * 3.3 + 9.0)) * vec2(32.0, 40.0);
			vec2 d = px - seed;
			float wob = floor(hash2(vec2(floor(d.x / 3.0), float(k))) * 3.0) - 1.0;
			float len = 4.0 + crack * 16.0;
			if (abs(d.y - d.x * (hash2(vec2(float(k), 5.0)) - 0.5) * 2.0 - wob) < 0.6 && abs(d.x) < len) lines = 1.0;
		}
		crack_line = lines;
	}
	float mortar = 0.0;
	if (crack < -0.01) {
		// Being fortified (v0.4.386): courses of dressed stone rise up the faces and spread
		// over the top as the Acolytes work.
		float f = -crack;
		vec2 px = floor(UV * vec2(32.0, n_model.y > 0.5 ? 32.0 : 48.0));
		float rows = n_model.y > 0.5 ? 32.0 : 48.0;
		float from_bottom = n_model.y > 0.5 ? px.y : rows - 1.0 - px.y;
		if (from_bottom < f * rows) {
			float course = floor(px.y / 8.0);
			float off = mod(course, 2.0) * 8.0;
			if (mod(px.y, 8.0) < 1.0 || mod(px.x + off, 16.0) < 1.0) mortar = 1.0;
			else mortar = 0.25;
		}
	}
	ALBEDO = c.rgb * (1.0 - dark) * (1.0 - unexplored_dark * hidden);
	ALBEDO = mix(ALBEDO, vec3(0.62, 0.52, 0.40), crack_line * 0.75);   // pale fresh-broken stone
	ALBEDO = mix(ALBEDO, vec3(0.85, 0.72, 0.45), mortar * 0.6);   // fresh masonry going up
	if (glint > 0.5 && hidden < 0.5) {
		// Only the brightest, yellowest pixels can glint; each 4x4 patch on its own slow timer.
		vec2 gp = floor(UV * vec2(32.0, n_model.y > 0.5 ? 32.0 : 48.0));
		vec2 patch = floor(gp / 4.0) + cell * 13.0;
		float seed = fract(sin(dot(patch, vec2(12.9898, 78.233))) * 43758.5453);
		float ph = fract(TIME * 0.13 + seed);
		float pulse = smoothstep(0.0, 0.03, ph) * (1.0 - smoothstep(0.03, 0.09, ph));
		float bright = smoothstep(0.55, 0.8, c.r) * step(c.b * 1.4, c.r);
		float pick = step(0.82, fract(sin(dot(gp + cell * 7.0, vec2(39.3, 11.1))) * 9137.1));
		EMISSION = vec3(1.0, 0.85, 0.45) * pulse * bright * pick * 2.2;
	}
	ROUGHNESS = 0.95;
	SPECULAR = specular;
}
