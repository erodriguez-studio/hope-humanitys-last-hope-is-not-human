shader_type spatial;
// The full charge under the Damage chip: a solid ball, so it stays red against a light backdrop.
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled;

uniform vec4 tint : source_color;
uniform float density : hint_range(0.0, 1.0) = 0.0;

varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float swirl = 0.85 + 0.15 * sin(local.x * 9.0 + local.y * 7.0 - TIME * 14.0);
	ALBEDO = mix(tint.rgb * 1.5 * swirl, vec3(2.0, 1.1, 0.9), pow(facing, 9.0));
	ALPHA = smoothstep(0.0, 0.5, facing) * density;
}
