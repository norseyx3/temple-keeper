shader_type spatial;
render_mode cull_disabled;
// Water (v0.4.159, Hya): the texture drifts slowly with a gentle sideways sway, moved in whole
// texture pixels so it stays crisp pixel art.

uniform sampler2D tex : source_color, filter_nearest_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform bool use_tex = true;
uniform vec2 drift = vec2(0.55, 0.35);   // texture pixels per second
uniform float sway = 1.5;                // texture pixels
uniform float sway_speed = 0.6;
uniform float glow = 0.0;                // lava biome: the surface shines (v0.4.180)

varying vec2 world_xz;

void vertex() {
	world_xz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 uv = world_xz;   // one texture per tile, continuous across the lake
	vec2 shift = drift * TIME + vec2(sin(TIME * sway_speed + world_xz.y * 0.9), cos(TIME * sway_speed * 0.8 + world_xz.x * 0.7)) * sway;
	shift = floor(shift) / 32.0;   // whole pixels only
	vec4 c = use_tex ? texture(tex, uv + shift) * tint : tint;
	ALBEDO = c.rgb;
	ROUGHNESS = 0.6;
	EMISSION = c.rgb * glow;
}
