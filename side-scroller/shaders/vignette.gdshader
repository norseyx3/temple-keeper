shader_type canvas_item;
uniform vec4 tint : source_color = vec4(0.0, 0.0, 0.02, 1.0);
uniform float power = 0.75;
uniform float hurt = 0.0;
void fragment() {
	vec2 d = (UV - 0.5) * vec2(1.15, 1.0);
	float v = smoothstep(0.28, 0.78, length(d));
	vec3 c = mix(tint.rgb, vec3(0.45, 0.02, 0.16), hurt);
	COLOR = vec4(c, v * mix(power, 1.0, hurt * 0.6));
}
