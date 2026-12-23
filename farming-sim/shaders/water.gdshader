shader_type spatial;
render_mode specular_disabled;
uniform sampler2D tex : source_color, filter_nearest, repeat_enable;
uniform vec4 tint : source_color = vec4(0.62, 0.8, 0.85, 1.0);
void fragment() {
	// step the scroll in whole pixels so it stays pixel art
	vec2 off = floor(vec2(sin(TIME * 0.35) * 5.0, TIME * 5.0)) / 32.0;
	vec3 a = texture(tex, UV - off).rgb;
	float l = dot(a, vec3(0.333));
	ALBEDO = mix(vec3(0.16, 0.40, 0.52), a, 0.30 + 0.35 * step(0.62, l)) * tint.rgb;
	ROUGHNESS = 1.0;
}
