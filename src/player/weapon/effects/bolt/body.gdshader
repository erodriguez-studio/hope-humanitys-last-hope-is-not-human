shader_type spatial;
// The plasma itself: white at the heart facing the camera, saturated where it turns away, with
// streams spiralling round it so its roundness reads.
render_mode unshaded, cull_back, depth_draw_never, fog_disabled, blend_mix;

uniform vec4 tint : source_color;
uniform float radius;
uniform float tail;
uniform float growth = 0.0;

varying vec3 at;

void vertex() {
	if (VERTEX.x < 0.0) {
		VERTEX.x *= growth;
	}
	at = VERTEX;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float along = clamp(-at.x / max(tail * growth, 0.001), 0.0, 1.0);
	float angle = atan(at.z, at.y);
	float spiral = sin(angle * 2.0 + at.x / radius * 2.4 + TIME * 24.0);
	float fine = sin(angle * 5.0 - at.x / radius * 3.6 - TIME * 17.0);
	float stream = smoothstep(0.25, 0.95, spiral * 0.75 + fine * 0.25);
	// Darker toward the outline, so it reads as a solid of light and not a flat mark.
	vec3 color = mix(tint.rgb * 0.55, tint.rgb * 1.35, stream) * mix(0.78, 1.0, facing);
	float heart = smoothstep(0.8, 1.0, facing) * (1.0 - smoothstep(0.0, 0.6, along));
	color = mix(color, vec3(1.55), heart);
	// A thin hot edge lifts it off the backdrop.
	color += tint.rgb * 1.3 * (1.0 - smoothstep(0.06, 0.27, facing));
	ALBEDO = color;
	ALPHA = (1.0 - smoothstep(0.55, 1.0, along)) * mix(0.75, 1.0, facing);
}
