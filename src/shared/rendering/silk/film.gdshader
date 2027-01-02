shader_type spatial;
// The torn film between the threads: cells of silk with open holes, thickest where it sticks to her. UV is in
// metres and UV2 runs from edge to edge. CUSTOM1.z is 1 on the one strung between her legs.
render_mode cull_disabled, depth_draw_never, blend_mix;
#include "silk.gdshaderinc"

uniform vec4 silk : source_color = vec4(0.87, 0.87, 0.82, 1.0);
// Cells in a metre.
uniform float cells = 19.0;

varying float strung;

vec2 spot(vec2 cell) {
	return fract(sin(vec2(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)))) * 43758.5453);
}

// The distance to the nearest edge of its cell, and that cell's own number.
vec2 web(vec2 at) {
	vec2 cell = floor(at);
	vec2 inside = fract(at);
	vec2 near = vec2(0.0);
	vec2 to_near = vec2(0.0);
	float best = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 step_to = vec2(float(x), float(y));
			vec2 to = step_to + spot(cell + step_to) - inside;
			if (dot(to, to) < best) {
				best = dot(to, to);
				near = step_to;
				to_near = to;
			}
		}
	}
	float edge = 8.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 step_to = near + vec2(float(x), float(y));
			vec2 to = step_to + spot(cell + step_to) - inside;
			vec2 apart = to - to_near;
			if (dot(apart, apart) > 0.0001) {
				edge = min(edge, dot(0.5 * (to_near + to), normalize(apart)));
			}
		}
	}
	return vec2(edge, spot(cell + near + 31.0).x);
}

void vertex() {
	strand = CUSTOM0;
	snapped = recoil(CUSTOM0);
	VERTEX = settle(VERTEX, CUSTOM0, CUSTOM1);
	strung = CUSTOM1.z;
}

void fragment() {
	vec2 cell = web(UV * cells + strand.y * 57.0);
	// Apart from its torn edges: all four round a limb, only the top and the bottom between her legs.
	float ends = min(UV2.y, 1.0 - UV2.y) * 2.0;
	float sides = min(UV2.x, 1.0 - UV2.x) * 2.0;
	float inner = mix(min(ends, sides * 1.4), ends, strung);
	// Whole cells fall off toward the edges, as it closes and as it tears.
	float life = min(reveal * 1.6 - 0.6, 1.0 - clamp(tear / spread, 0.0, 1.0));
	float kept = smoothstep(0.0, 0.08, inner * 1.7 + life * 1.2 - 1.2 - cell.y * 0.7);
	float thread = mix(0.11, mix(0.2, 0.07, sides), strung);
	float soft = max(fwidth(cell.x), 0.01);
	float line = 1.0 - smoothstep(thread, thread + soft, cell.x);
	float sheer = step(0.45, cell.y) * mix(0.42, 0.3, strung);
	ALBEDO = silk.rgb * 0.4;
	ROUGHNESS = 0.7;
	SPECULAR = 0.3;
	EMISSION = silk.rgb * own_light(FRONT_FACING ? NORMAL : -NORMAL);
	ALPHA = max(line * 0.94, sheer) * kept;
}
