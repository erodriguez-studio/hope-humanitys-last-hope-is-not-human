shader_type spatial;
// A thread of current winding round the tail: a flat strip wrapped into a helix that turns.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;

uniform vec4 tint : source_color;
uniform float radius;
uniform float tail;
uniform float phase;
uniform float growth = 0.0;

vec3 point(float s) {
	float x = radius * 0.4 - s * (tail * 1.1 + radius * 0.4);
	if (x < 0.0) {
		x *= growth;
	}
	float back = clamp(-x / tail, 0.0, 1.0);
	float reach = radius * (1.0 - back * back * (3.0 - 2.0 * back)) * 1.15 + radius * 0.2;
	float angle = phase + x / radius * 1.25 + TIME * 20.0;
	return vec3(x, cos(angle) * reach, sin(angle) * reach);
}

void vertex() {
	float s = UV.x;
	vec3 here = point(s);
	vec3 side = normalize(cross(point(s + 0.02) - here, vec3(0.0, 0.0, 1.0)) + vec3(0.0, 0.0001, 0.0));
	VERTEX = here + side * (UV.y - 0.5) * radius * 0.3 * (1.0 - s * 0.8);
}

void fragment() {
	float edge = 1.0 - abs(UV.y * 2.0 - 1.0);
	float fade = smoothstep(0.0, 0.12, UV.x) * (1.0 - UV.x);
	ALBEDO = mix(tint.rgb, vec3(1.0), 0.35) * smoothstep(0.0, 0.7, edge) * fade * 1.9;
}
