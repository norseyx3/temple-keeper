shader_type spatial;
// Wraps a painted surface round any shape from where it stands in the world, so the shape needs no UVs. Walls read upright.
render_mode specular_schlick_ggx;
uniform sampler2D colour : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float metres = 4.0;            // how much ground one picture covers
uniform float depth : hint_range(0.0, 2.0) = 1.0;    // strength of the bumps
uniform float quiet : hint_range(0.0, 1.0) = 0.0;    // 1 = flat colour, for calmer floors
uniform vec4 flat_colour : source_color = vec4(0.5, 0.5, 0.5, 1.0);   // the picture's own average, set by surface.gd
uniform float drift : hint_range(0.0, 0.5) = 0.12;   // slow light and dark patches that hide the repeat
uniform vec4 low_tint : source_color = vec4(0.80, 0.80, 0.92, 1.0);   // walls go cooler and darker towards the ground
uniform float low_y = 0.0;
uniform float low_reach = 0.0;         // over this many metres; 0 = off
uniform bool own_space = false;        // for things that move or turn: the paint sticks to them
uniform bool has_band = false;         // a carved band round the walls
uniform sampler2D band : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D band_bumps : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 band_tint : source_color = vec4(1.0);
uniform float band_top = 6.0;          // metres above the ground
uniform float band_tall = 0.8;
uniform bool has_mark = false;         // one round emblem laid into the floor
uniform sampler2D mark : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 mark_at = vec3(0.0);
uniform float mark_radius = 4.0;
uniform float mark_strength : hint_range(0.0, 1.0) = 0.6;
uniform float moss = 0.0;               // 0 = none. It gathers along the foot and the top of walls and in the shaded corners of floors
uniform float moss_top = 100.0;         // where the walls end
uniform sampler2D moss_pic : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 at;
varying vec3 facing;

void vertex() {
	if (own_space) {
		vec3 s = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
		at = VERTEX * s; facing = NORMAL;
	} else {
		at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	}
}
float patches(vec3 p) {
	return sin(p.x * 0.31 + sin(p.z * 0.23) * 1.7) * sin(p.z * 0.27 + sin(p.x * 0.19 + p.y * 0.3) * 1.9);
}
vec3 bump(vec4 t, float k) { return vec3((t.xy * 2.0 - 1.0) * k, 1.0); }   // only x and y are stored when compressed

void fragment() {
	vec3 n = normalize(facing);
	vec3 w = pow(abs(n), vec3(8.0)); w /= w.x + w.y + w.z;
	vec3 s = vec3(n.x < 0.0 ? -1.0 : 1.0, n.y < 0.0 ? -1.0 : 1.0, n.z < 0.0 ? -1.0 : 1.0);
	vec3 on_ = at; if (UV.y > 50.0) { w = vec3(0.0, 0.0, 1.0); s.z = 1.0; on_.x = UV.x; }   // a wall that runs at a slant says itself how far along it we are
	vec2 ux = vec2(-at.z * s.x, -at.y) / metres, uy = vec2(at.x, at.z * s.y) / metres, uz = vec2(on_.x * s.z, -at.y) / metres;
	vec2 xx = dFdx(ux), xy = dFdy(ux), yx = dFdx(uy), yy = dFdy(uy), zx = dFdx(uz), zy = dFdy(uz);
	vec3 c = vec3(0.0), o = vec3(0.0), nn = vec3(0.0);
	if (w.x > 0.004) {
		c += textureGrad(colour, ux, xx, xy).rgb * w.x; o += textureGrad(orm, ux, xx, xy).rgb * w.x;
		vec3 b = bump(textureGrad(bumps, ux, xx, xy), depth); nn += vec3(n.x, n.y + b.y, n.z - b.x * s.x) * w.x;
	}
	if (w.y > 0.004) {
		c += textureGrad(colour, uy, yx, yy).rgb * w.y; o += textureGrad(orm, uy, yx, yy).rgb * w.y;
		vec3 b = bump(textureGrad(bumps, uy, yx, yy), depth); nn += vec3(n.x + b.x, n.y, n.z - b.y * s.y) * w.y;
	}
	if (w.z > 0.004) {
		c += textureGrad(colour, uz, zx, zy).rgb * w.z; o += textureGrad(orm, uz, zx, zy).rgb * w.z;
		vec3 b = bump(textureGrad(bumps, uz, zx, zy), depth); nn += vec3(n.x + b.x * s.z, n.y + b.y, n.z) * w.z;
	}
	c = mix(c, flat_colour.rgb, quiet);
	if (has_band) {
		float v = (band_top - at.y) / band_tall;
		float on = step(0.0, v) * step(v, 1.0) * step(abs(n.y), 0.5);
		vec2 u = w.x > w.z ? vec2(-at.z * s.x, 0.0) : vec2(on_.x * s.z, 0.0); u = vec2(u.x / (band_tall * 4.0), v);
		vec2 gx = (w.x > w.z ? xx : zx) * metres / vec2(band_tall * 4.0, band_tall), gy = (w.x > w.z ? xy : zy) * metres / vec2(band_tall * 4.0, band_tall);
		vec3 bc = textureGrad(band, u, gx, gy).rgb * band_tint.rgb * 1.9; vec3 b = bump(textureGrad(band_bumps, u, gx, gy), depth);
		c = mix(c, bc, on); nn = mix(nn, w.x > w.z ? vec3(n.x, n.y + b.y, n.z - b.x * s.x) : vec3(n.x + b.x * s.z, n.y + b.y, n.z), on); o = mix(o, vec3(1.0, 0.7, 0.0), on);
	}
	if (has_mark) {
		vec2 u = (at.xz - mark_at.xz) / (mark_radius * 2.0) + 0.5; vec2 gx = dFdx(at.xz) / (mark_radius * 2.0), gy = dFdy(at.xz) / (mark_radius * 2.0);
		if (n.y > 0.5 && u.x > 0.0 && u.y > 0.0 && u.x < 1.0 && u.y < 1.0) { vec4 e = textureGrad(mark, u, gx, gy); c = mix(c, e.rgb, e.a * mark_strength); }
	}
	c *= tint.rgb;
	if (moss > 0.0) {
		vec2 u = (w.y > 0.5 ? at.xz : (w.x > w.z ? at.zy : at.xy)) / 3.0; vec3 g = texture(moss_pic, u).rgb; float bit = dot(texture(moss_pic, u * 1.7 + 0.37).rgb, vec3(0.33)) / 0.38 - 1.0;
		float p = patches(at * 1.6 + 7.0) * 0.6 + sin(at.x * 1.9 + at.y * 1.3 + sin(at.z * 1.7) * 1.4) * 0.22;
		float on = n.y > 0.6 ? clamp((1.0 - COLOR.r) * 1.7, 0.0, 0.8) + p * 0.55 + (at.y > moss_top - 0.5 ? 0.45 : 0.0) : smoothstep(1.5, -0.1, at.y) * 0.6 + smoothstep(2.6, 0.0, abs(moss_top - at.y)) * 0.62 + p * 0.42;
		float k = smoothstep(0.40, 0.56, on * moss + bit * 0.55); c = mix(c, g * vec3(0.72, 0.98, 0.66), k * 0.92); o = mix(o, vec3(o.r, 0.95, 0.0), k); nn = mix(nn, n, k * 0.5);
	}
	c *= COLOR.rgb * (1.0 + patches(at) * drift);
	if (low_reach > 0.0) c *= mix(low_tint.rgb, vec3(1.0), smoothstep(0.0, 1.0, (at.y - low_y) / low_reach) + max(n.y, 0.0));
	ALBEDO = c; AO = o.r; AO_LIGHT_AFFECT = 0.25; ROUGHNESS = o.g; METALLIC = o.b * 0.35; SPECULAR = 0.25;
	vec3 out_n = normalize(nn);
	NORMAL = normalize((VIEW_MATRIX * vec4(own_space ? normalize(MODEL_NORMAL_MATRIX * out_n) : out_n, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
}
