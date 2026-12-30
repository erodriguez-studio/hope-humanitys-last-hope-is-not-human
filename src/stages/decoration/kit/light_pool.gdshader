shader_type spatial;
// The warm patch a lamp leaves on the floor. Flat and additive: nothing sticks out.
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.76, 0.42);
uniform float strength = 0.1;

void fragment() {
	float d = length((UV - 0.5) * 2.0);
	float pool = 1.0 - smoothstep(0.0, 1.0, d);
	ALBEDO = color * strength * pool * pool * (1.0 + 0.6 * step(d, 0.42));
}
