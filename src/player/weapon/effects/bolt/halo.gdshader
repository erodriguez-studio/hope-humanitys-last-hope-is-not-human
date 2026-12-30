shader_type spatial;
// The air lit round the shot: the same shape swollen, thickest where the eye looks through most of it.
render_mode unshaded, cull_back, depth_draw_never, fog_disabled, blend_add;

uniform vec4 tint : source_color;
uniform float radius;
uniform float tail;
uniform float swell;
uniform float growth = 0.0;

varying float along;

void vertex() {
	along = clamp(-VERTEX.x / tail, 0.0, 1.0);
	if (VERTEX.x < 0.0) {
		VERTEX.x *= growth;
	}
	VERTEX += NORMAL * swell * (1.0 - along * 0.75);
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float breathe = 0.9 + 0.1 * sin(TIME * 30.0);
	ALBEDO = tint.rgb * pow(facing, 2.6) * (1.0 - along) * 0.5 * breathe;
}
