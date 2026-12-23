shader_type spatial;
// Upright picture of a plant that turns with the camera and sways in the wind.
render_mode cull_disabled, specular_disabled;
uniform sampler2D tex : source_color, filter_nearest;
uniform float yaw = 0.0;
uniform float sway = 0.05;
uniform vec4 tint : source_color = vec4(1.0);
void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float w = sin(TIME * 1.7 + origin.x * 0.9 + origin.z * 0.6) * sway * VERTEX.y;
	vec3 v = vec3(VERTEX.x + w, VERTEX.y, 0.0);
	VERTEX = vec3(v.x * cos(yaw), v.y, -v.x * sin(yaw));
	NORMAL = vec3(0.0, 1.0, 0.0);
}
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.a < 0.5) discard;
	ALBEDO = c.rgb * tint.rgb;
	ROUGHNESS = 1.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
