shader_type spatial;
// Hot streaks thrown out on falling arcs, each stretched along its own flight.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;

uniform vec4 tint : source_color;
uniform float life;
uniform float age;
uniform float size;

const float DRAG = 4.5;
const float GRAVITY = 9.0;

varying float fade;
varying float along;

void vertex() {
	vec3 start = INSTANCE_CUSTOM.xyz;
	float seed = INSTANCE_CUSTOM.a;
	float own = life * (0.6 + 0.7 * seed);
	float t = min(age, own);
	vec3 head = start * (1.0 - exp(-DRAG * t)) / DRAG - vec3(0.0, 0.5 * GRAVITY * t * t, 0.0);
	vec3 flight = start * exp(-DRAG * t) - vec3(0.0, GRAVITY * t, 0.0);
	vec3 axis = normalize(flight + vec3(0.0001, 0.0, 0.0));
	vec3 side = normalize(cross(axis, vec3(0.0, 0.0, 1.0)) + vec3(0.0, 0.0001, 0.0));
	fade = clamp(1.0 - age / own, 0.0, 1.0);
	along = VERTEX.x + 0.5;
	// They leave from the skin of the blast, not from one point.
	head += normalize(start) * (0.05 + 0.1 * fract(seed * 17.3)) * size;
	float tail = clamp(length(flight) * 0.1, 0.04, 0.6) * (0.35 + size * 0.3) * (0.5 + fract(seed * 5.7));
	float width = (0.007 + 0.007 * size) * (0.3 + 0.7 * along) * sqrt(fade);
	VERTEX = (head - axis * tail * (1.0 - along) + side * VERTEX.y * width * 2.0) * step(0.001, fade);
}

void fragment() {
	float edge = 1.0 - abs(UV.y * 2.0 - 1.0);
	vec3 color = mix(tint.rgb, vec3(1.0), pow(along, 3.0) * fade * 0.8);
	ALBEDO = color * smoothstep(0.0, 0.6, edge) * (0.3 + along) * (0.8 + 2.4 * fade) * smoothstep(0.0, 0.25, fade);
}
