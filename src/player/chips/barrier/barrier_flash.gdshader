shader_type spatial;
// The reflex barrier: a smooth casing round each of Hope's limbs, drawn as one lattice of hexagons only
// where the front spreading from the point of the blow is passing.
render_mode unshaded, cull_back, depth_draw_never, fog_disabled, blend_mix, shadows_disabled;
// Only the first casing over a pixel draws it, so where they cross they do not pile up.
stencil_mode read, write, compare_not_equal, 37;

uniform vec4 tint : source_color;
// Where Hope stands, and the point the front spreads from, relative to it.
uniform vec3 anchor;
uniform vec3 origin;
// Distance the front has travelled.
uniform float front = 0.0;

const float CELL = 0.155;

varying vec3 rel;
varying vec3 facing;

void vertex() {
	vec4 world = MODEL_MATRIX * vec4(VERTEX, 1.0);
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	rel = world.xyz - anchor;
	// The lattice swells as the front goes under it.
	float crest = exp(-pow((front - distance(rel, origin)) * 7.0, 2.0));
	world.xyz += facing * crest * 0.04;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * world;
}

// How far inside its hexagon `p` is (0 on the edge), and where it is from the middle of it.
vec3 hexagon(vec2 p) {
	const vec2 size = vec2(1.0, 1.7320508);
	vec2 a = mod(p, size) - size * 0.5;
	vec2 b = mod(p - size * 0.5, size) - size * 0.5;
	vec2 q = dot(a, a) < dot(b, b) ? a : b;
	vec2 at = abs(q);
	return vec3(0.5 - max(dot(at, normalize(size)), at.x), q);
}

void fragment() {
	float behind = front - distance(rel, origin);
	float wake = 1.0 - smoothstep(0.65, 1.2, behind);
	if (behind < 0.0 || wake <= 0.0) {
		discard;
	}
	// Pushed out by the slope of the casing, the cells crowd toward its sides and wrap round it.
	vec3 cell = hexagon((rel.xy + facing.xy * 0.075) / CELL);
	float width = max(fwidth(cell.x), 0.001);
	float line = 1.0 - smoothstep(0.06, 0.06 + width * 1.2, cell.x);
	// Light from above on each plate, so they read as raised.
	float light = max(dot(normalize(cell.yz + vec2(0.0001)), vec2(-0.45, 0.89)), 0.0);
	float lead = exp(-behind * 11.0);
	vec3 color = mix(tint.rgb * (0.9 + light * 0.4), tint.rgb * 1.55, line);
	ALBEDO = mix(color, vec3(0.85, 1.4, 2.1), lead);
	float side = 1.0 - clamp(dot(facing, vec3(0.0, 0.0, 1.0)), 0.0, 1.0);
	float plate = 0.1 + light * 0.14 + side * side * 0.25;
	ALPHA = clamp(max(max(line, plate), lead * 0.7) * wake, 0.0, 1.0);
}
