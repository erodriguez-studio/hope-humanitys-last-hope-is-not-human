shader_type spatial;
// A thread of lightning: a white core in a halo of its color. UV.x runs from -1 to 1 across it.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 color : source_color;
uniform float energy = 1.0;

void fragment() {
	float d = abs(UV.x);
	float halo = pow(1.0 - clamp(d, 0.0, 1.0), 2.6);
	float core = 1.0 - smoothstep(0.1, 0.3, d);
	ALBEDO = (color.rgb * halo * 0.9 + mix(color.rgb, vec3(1.0), 0.75) * core * 1.9) * energy * COLOR.a;
}
