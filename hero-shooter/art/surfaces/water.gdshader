shader_type spatial;
// Calm cartoon water: one deep colour, soft bright lines sliding over it. Works on any level surface without UVs.
render_mode specular_schlick_ggx, cull_disabled;
uniform sampler2D lines : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 deep : source_color = vec4(0.10, 0.36, 0.44, 0.88);
uniform vec4 light_col : source_color = vec4(0.70, 0.93, 0.92, 0.95);
uniform vec2 flow = vec2(0.05, 0.02);   // metres a second, near enough
uniform float metres = 5.0;
uniform float glow = 0.0;
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 u = at.xz / metres; vec2 bend = (texture(bumps, u * 0.6 - flow * TIME * 0.5).xy - 0.5) * 0.10;
	float a = texture(lines, u + flow * TIME + bend).r; float b = texture(lines, u.yx * 0.73 - flow.yx * TIME * 0.8 + bend).r;
	float l = smoothstep(0.16, 0.60, a * b * 1.6 + min(a, b) * 0.5) + smoothstep(0.3, 0.9, a) * 0.16;
	vec4 c = mix(deep, light_col, clamp(l, 0.0, 1.0) * 0.45);
	vec2 n = (texture(bumps, u * 1.3 + flow * TIME * 1.4).xy - 0.5) * 0.5;
	ALBEDO = c.rgb; ALPHA = c.a; EMISSION = c.rgb * glow; ROUGHNESS = 0.18; SPECULAR = 0.5; NORMAL = normalize((VIEW_MATRIX * vec4(n.x, 1.0, n.y, 0.0)).xyz);
}
