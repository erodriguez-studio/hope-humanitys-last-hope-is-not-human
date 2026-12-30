shader_type spatial;
// A tube of living energy behind glass: deep at the sides, hot in the middle, with currents rising
// through it and a white reflection on the glass.
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled;

uniform vec4 deep : source_color;
uniform vec4 base : source_color;
uniform vec4 hot : source_color;
uniform float height = 1.0;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float y = local_position.y / height;
	float angle = atan(local_position.x, local_position.z);
	float current = sin(angle * 2.0 + y * 14.0 - TIME * 3.0) * sin(angle * 3.0 - y * 9.0 - TIME * 1.7);
	vec3 color = mix(deep.rgb, base.rgb, smoothstep(0.15, 0.85, facing));
	color = mix(color, hot.rgb, pow(facing, 5.0) * (0.55 + 0.15 * sin(TIME * 5.0)));
	color = mix(color, hot.rgb, smoothstep(0.35, 0.9, current) * 0.6);
	// Darker under the caps.
	color = mix(color, deep.rgb, smoothstep(0.3, 0.5, abs(y)));
	float side = NORMAL.x;
	float shine = 1.0 - smoothstep(0.05, 0.11, abs(side + 0.6));
	color = mix(color, vec3(1.0), shine * 0.7);
	ALBEDO = color;
	ALPHA = clamp(mix(0.98, 0.85, facing) + shine * 0.3, 0.0, 1.0);
}
