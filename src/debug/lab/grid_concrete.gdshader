shader_type spatial;
// Concrete of a machines' test chamber, marked out in light: a grid of panels with pulses of data
// running its lines, crosses every half panel, a few panels that blink and a thick center line. All
// laid out in world space, so floor and walls meet on the same lines.

uniform vec3 concrete : source_color;
uniform vec3 line : source_color;
uniform vec3 light : source_color;
// Strength of the lit marks.
uniform float glow = 1.4;
uniform float cell = 2.0;
// X of the center line; on the floor a second one runs across at `rule_z`.
uniform float center_x = 10.0;
uniform float rule_z = 1.6;
uniform float gloss = 0.9;

varying vec3 at;
varying vec3 facing;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

// 1 within `half_width` of distance 0, smoothed over one pixel.
float stroke(float distance, float half_width, float pixel) {
	return 1.0 - smoothstep(half_width - pixel, half_width + pixel, distance);
}

void fragment() {
	bool flat_floor = abs(facing.y) > 0.5;
	vec2 p = flat_floor ? at.xz : (abs(facing.x) > 0.5 ? at.zy : at.xy);
	vec2 pixel = fwidth(p);

	vec2 grid = abs(p - cell * round(p / cell));
	float mark = max(stroke(grid.x, 0.015, pixel.x), stroke(grid.y, 0.015, pixel.y));
	float half_cell = cell * 0.5;
	vec2 cross_at = abs(p - half_cell * round(p / half_cell));
	float crosses = max(stroke(cross_at.x, 0.012, pixel.x) * stroke(cross_at.y, 0.15, pixel.y),
			stroke(cross_at.y, 0.012, pixel.y) * stroke(cross_at.x, 0.15, pixel.x));
	mark = max(mark, crosses);
	if (abs(facing.x) < 0.5) {
		mark = max(mark, stroke(abs(at.x - center_x), 0.06, pixel.x));
	}
	if (flat_floor) {
		float across = abs(at.z - rule_z);
		mark = max(mark, stroke(across, 0.05, pixel.y));
		float tick = abs(at.x - 0.25 * round(at.x / 0.25));
		mark = max(mark, stroke(tick, 0.012, pixel.x) * stroke(across, 0.16, pixel.y));
	}

	float mottle = noise(p * 1.3) * 0.5 + noise(p * 5.0) * 0.3 + noise(p * 23.0) * 0.2;
	float panel = hash(floor(p / cell));
	vec3 stone = concrete * (0.88 + mottle * 0.2 + panel * 0.05);
	// A soft halo either side of the grid, and pulses that run along its lines.
	float halo = max(exp(-grid.x * 14.0), exp(-grid.y * 14.0));
	vec2 which = round(p / cell);
	float run_x = fract(p.y / 14.0 - TIME * 0.22 + hash(vec2(which.x, 3.0)));
	float run_y = fract(p.x / 14.0 + TIME * 0.17 + hash(vec2(which.y, 7.0)));
	float pulse = max(stroke(grid.x, 0.03, pixel.x) * smoothstep(0.82, 1.0, run_x),
			stroke(grid.y, 0.03, pixel.y) * smoothstep(0.82, 1.0, run_y));
	// Now and then a panel lights, as if read.
	vec2 tile = floor(p / cell);
	float wake = hash(tile + floor(TIME * 0.6 + hash(tile) * 7.0));
	float blink = step(0.965, wake) * sin(fract(TIME * 0.6 + hash(tile) * 7.0) * PI);
	ALBEDO = mix(stone, line, mark);
	EMISSION = light * glow * (mark * 0.55 + pulse * 1.6 + halo * 0.07 + blink * 0.12);
	ROUGHNESS = flat_floor ? 1.0 - gloss * 0.65 : 0.9;
	SPECULAR = 0.3;
}
