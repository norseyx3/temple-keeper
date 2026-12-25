shader_type spatial;
// A flat cartoon effect that always faces you. The colour it is given is the middle tone: grey in the picture is deeper, white is lighter.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 frames = vec2(1.0);       // 4 x 4 for fx_flame and fx_smoke
uniform float glow = 1.0;
uniform float heat : hint_range(0.0, 1.0) = 0.5;   // how far white goes towards white
uniform bool flat_on = false;          // true: lies as it is placed instead of facing you
varying vec4 tone;
varying vec2 cell;
void vertex() {
	tone = COLOR;
	if (!flat_on) {
		mat4 b = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
		float a = INSTANCE_CUSTOM.x; b = b * mat4(vec4(cos(a), -sin(a), 0.0, 0.0), vec4(sin(a), cos(a), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
		b = b * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
		MODELVIEW_MATRIX = VIEW_MATRIX * b;
		vec4 at = MODELVIEW_MATRIX * vec4(VERTEX, 1.0); vec4 near = PROJECTION_MATRIX * (at + vec4(0.0, 0.0, max(0.0, MODELVIEW_MATRIX[3].y - at.y) * 0.8, 0.0));
		POSITION = PROJECTION_MATRIX * at; POSITION.z = near.z / near.w * POSITION.w;   // its lower half stands on the floor instead of being cut off by it
	}
	float n = frames.x * frames.y; float f = floor(fract(INSTANCE_CUSTOM.z) * n);
	cell = vec2(mod(f, frames.x), floor(f / frames.x));
}
void fragment() {
	vec4 p = texture(pic, (UV * 0.98 + 0.01 + cell) / frames); float v = p.r;
	vec3 c = tone.rgb * mix(0.45, 1.0, smoothstep(0.1, 0.72, v)); c = mix(c, mix(tone.rgb, vec3(1.0), 0.75), smoothstep(0.72, 1.0, v) * heat);
	ALBEDO = c * glow; ALPHA = p.a * tone.a;
}
