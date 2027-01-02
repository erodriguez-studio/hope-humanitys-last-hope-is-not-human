shader_type spatial;
// A projection: lit from its edges, ruled with scan lines and never quite steady.
render_mode unshaded, blend_add, depth_draw_always, cull_back, fog_disabled;

uniform vec4 color : source_color;
uniform float strength = 1.0;
varying float height;

void vertex() {
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float rim = 1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float scan = 0.55 + 0.45 * smoothstep(0.3, 0.7, abs(fract(height * 8.0 - TIME * 1.7) - 0.5) * 2.0);
	float flicker = 0.92 + 0.08 * sin(TIME * 41.0 + height * 5.0);
	ALBEDO = color.rgb * (0.24 + rim * rim * 1.1) * scan * flicker * strength;
	ALPHA = 1.0;
}
