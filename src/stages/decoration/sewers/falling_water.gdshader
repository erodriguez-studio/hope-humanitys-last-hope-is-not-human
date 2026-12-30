shader_type spatial;
// Water pouring from a drain: streaks running down, thinning at the sides.
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never;

uniform vec3 color : source_color;

void fragment() {
	float streak = sin(UV.x * 47.0) * sin(UV.x * 19.0 + 2.0);
	float flow = 0.5 + 0.5 * sin((UV.y * 3.0 - TIME * 1.6 + streak) * 6.2831);
	ALBEDO = color * (0.8 + flow * 0.6 + max(streak, 0.0) * 0.4);
	ALPHA = (0.45 + flow * 0.35) * smoothstep(0.0, 0.2, UV.x) * smoothstep(0.0, 0.2, 1.0 - UV.x);
}
