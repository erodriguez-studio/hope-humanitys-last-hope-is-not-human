shader_type spatial;
// Energy wrapped round a shot: a restless shell, hollow in the middle, with arcs of current running on it.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_mix;

uniform vec4 tint : source_color;
/** Half width and half height of the shell. */
uniform vec2 half_size;

varying vec2 at;

void vertex() {
	at = VERTEX.xy;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x),
		mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = at / half_size;
	float r = length(p);
	vec2 around = p / max(r, 0.001);
	float angle = atan(p.y, p.x);

	// Tongues of energy licking outward and streaming back.
	float lick = noise(around * 3.2 + vec2(TIME * 7.0, -TIME * 2.0)) * 0.65
		+ noise(around * 7.5 + vec2(TIME * 11.0, TIME * 3.0)) * 0.35;
	float edge = 0.82 + lick * 0.45;
	float shell = smoothstep(0.45, edge - 0.08, r) * (1.0 - smoothstep(edge - 0.08, edge + 0.12, r));

	// Three jagged arcs, each a stretch of the ring that runs round it, redrawn many times a second.
	float beat = floor(TIME * 24.0);
	float arc = 0.0;
	float core = 0.0;
	for (int i = 0; i < 3; i++) {
		float n = float(i);
		float jag = noise(around * 6.0 + vec2(n * 17.3, beat * 3.7)) - 0.5
			+ (noise(around * 15.0 + vec2(n * 5.1, beat * 6.1)) - 0.5) * 0.5;
		float off = abs(r - (0.84 + n * 0.11 + jag * 0.42));
		float spin = i == 1 ? -1.7 : 1.3 + n * 0.3;
		float turn = fract(angle / TAU + TIME * spin + n * 0.33);
		float stretch = smoothstep(0.0, 0.08, turn) * (1.0 - smoothstep(0.38, 0.55, turn));
		arc = max(arc, (1.0 - smoothstep(0.015, 0.075, off)) * stretch);
		core = max(core, (1.0 - smoothstep(0.0, 0.028, off)) * stretch);
	}

	ALBEDO = mix(tint.rgb * 1.5, vec3(1.8, 1.1, 0.9), core);
	ALPHA = clamp(max(shell * 0.45, arc), 0.0, 1.0);
}
