shader_type spatial;
// A comet of light running round a ring.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;

uniform vec4 tint : source_color;
uniform float phase;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float turn = fract(atan(local.z, local.x) / TAU - TIME * 2.6 + phase);
	float comet = pow(turn, 2.2);
	ALBEDO = mix(tint.rgb, vec3(1.0), comet * comet * 0.6) * (comet * 1.6 + 0.1);
}
