shader_type canvas_item;
// The river that makes you forget: slow swells and drifting pale streaks.
varying vec2 at;
void vertex() {
	VERTEX.y += UV.y * (sin(TIME * 1.6 + VERTEX.x * 0.03) * 4.0 + sin(TIME * 2.9 + VERTEX.x * 0.071) * 2.0);
	at = VERTEX;
}
void fragment() {
	float s = sin(at.x * 0.05 + TIME * 0.9 + sin(at.y * 0.21 + TIME) * 1.6) * sin(at.y * 0.34 - TIME * 0.7);
	COLOR.rgb += smoothstep(0.55, 0.95, s) * 0.28;
}
