shader_type spatial;
// Light travels over the existing arm, without expanding its silhouette.
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec4 tint : source_color;
uniform vec3 shoulder;
uniform vec3 axis;
uniform float front;
uniform float wash;
varying float along;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	along = dot(world - shoulder, axis);
}

void fragment() {
	float behind = front - along;
	float line = 1.0 - smoothstep(0.009, 0.021, abs(behind));
	float echo = 1.0 - smoothstep(0.004, 0.013, abs(behind - 0.058));
	float trail = smoothstep(-0.01, 0.01, behind) * (1.0 - smoothstep(0.0, 0.17, behind));
	ALBEDO = tint.rgb;
	// Keep the shoulder subdued and let the tint build towards the orb.
	float base = wash * mix(0.32, 1.0, smoothstep(0.0, 0.52, along));
	float sweep = line * 0.78 + echo * 0.38 + trail * 0.17;
	ALPHA = mix(base, 1.0, sweep);
}
