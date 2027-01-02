shader_type spatial;
// A loose thread of web streaming behind the pod: a flat strip that flutters, lit by the pod it hangs from.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;

uniform vec4 tint : source_color;
uniform float radius;
uniform float tail;
uniform float growth = 0.0;

varying float phase;

vec3 point(float s) {
	float angle = phase + s * 4.0 - TIME * 11.0;
	// Tied to the pod at one end, free at the other.
	float reach = radius * mix(0.8, 0.3, s) * (1.0 + 0.35 * sin(s * 9.0 - TIME * 17.0 + phase));
	return vec3(-s * tail * growth, cos(angle) * reach, sin(angle) * reach);
}

void vertex() {
	// Each thread comes with its turn around the ball in its vertices.
	phase = VERTEX.x;
	float s = UV.x;
	vec3 here = point(s);
	vec3 side = normalize(cross(point(s + 0.02) - here, vec3(0.0, 0.0, 1.0)) + vec3(0.0, 0.0001, 0.0));
	VERTEX = here + side * (UV.y - 0.5) * radius * 0.13 * (1.0 - s * 0.6);
}

void fragment() {
	float edge = 1.0 - abs(UV.y * 2.0 - 1.0);
	// Beads of current running down it.
	float bead = pow(0.5 + 0.5 * sin(UV.x * 34.0 - TIME * 26.0 + phase), 8.0);
	float fade = 1.0 - UV.x;
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.25 + bead * 0.5) * smoothstep(0.0, 0.6, edge) * fade * (0.8 + bead * 1.6);
}
