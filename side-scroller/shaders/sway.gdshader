shader_type canvas_item;
// Plants lean in a slow wind. UV.y says how far a point is from its root.
uniform float strength = 9.0;
void vertex() {
	float w = sin(TIME * 1.25 + VERTEX.x * 0.011) + 0.45 * sin(TIME * 2.7 + VERTEX.x * 0.031);
	VERTEX.x += w * UV.y * strength;
}
void fragment() {
	COLOR = COLOR;
}
