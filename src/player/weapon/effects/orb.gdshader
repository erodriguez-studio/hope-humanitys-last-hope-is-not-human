shader_type spatial;
// A ball of energy with no hard edge: white in the middle, fading into its color.
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec4 tint : source_color;
uniform float density : hint_range(0.0, 1.0) = 0.0;

varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	// Slow bands turning over the surface keep it alive.
	float swirl = 0.85 + 0.15 * sin(local.x * 9.0 + local.y * 7.0 - TIME * 14.0);
	ALBEDO = mix(tint.rgb * 1.6, vec3(2.4), pow(facing, 3.0)) * swirl;
	ALPHA = pow(facing, 1.7) * density;
}
