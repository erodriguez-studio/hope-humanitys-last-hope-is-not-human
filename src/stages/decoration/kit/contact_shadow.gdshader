shader_type spatial;
// Soft shadow where a piece of scenery rests on the floor. Flat: nothing sticks out.
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled;

uniform float strength = 0.6;

void fragment() {
	float d = length((UV - 0.5) * 2.0);
	ALBEDO = vec3(0.004, 0.005, 0.015);
	ALPHA = strength * (1.0 - smoothstep(0.35, 1.0, d));
}
