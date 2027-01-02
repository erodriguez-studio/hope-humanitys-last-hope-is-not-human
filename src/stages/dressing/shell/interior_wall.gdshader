shader_type spatial;
// The back wall of an indoor zone, in the pattern of its place. Lamps light it; the sun does not.
render_mode fog_disabled, specular_disabled, ambient_light_disabled;

#define UPWARD
#include "res://src/shared/rendering/noise.gdshaderinc"
#include "res://src/shared/rendering/wear.gdshaderinc"

uniform vec3 base : source_color;
uniform vec3 trim : source_color;
uniform vec3 accent : source_color;
uniform vec3 light_color : source_color;
// 1 panels, 2 brick, 3 metal, 4 tile, 5 racks, 6 concrete.
uniform int pattern = 1;
// The floor and the roof in front of this piece of wall.
instance uniform float floor_y = 0.0;
instance uniform float ceiling_y = 6.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// 1 on the joints of a grid of `size`, `width` thick, with the bevel of `joints` in surface.gdshaderinc:
// below 0 on the top and left edges of each plate, above it on the others.
float joint(vec2 p, vec2 size, float width) {
	vec2 from = fract(p / size) * size;
	vec2 d = min(from, size - from);
	vec2 aa = fwidth(p);
	vec2 line = 1.0 - smoothstep(vec2(width) - aa, vec2(width) + aa, d);
	float lip = min(0.05, width * 2.2);
	vec2 bevel = (1.0 - smoothstep(vec2(width + lip) - aa, vec2(width + lip) + aa, d)) * (1.0 - line);
	vec2 lit = step(from, size - from);
	lit.y = 1.0 - lit.y;
	bevel *= mix(vec2(0.55), vec2(-0.75), lit);
	float seam = max(line.x, line.y);
	return seam + clamp(bevel.x + bevel.y, -0.75, 0.55) * (1.0 - seam);
}

void fragment() {
	vec2 p = world_position.xy;
	float h = p.y - floor_y;
	float grain = 0.86 + noise(p * 3.0) * 0.18 + noise(p * 19.0) * 0.1;
	vec3 color = base * grain;
	vec3 lit = vec3(0.0);
	if (pattern == 1) {
		vec2 cell = floor(p / vec2(2.0, 1.5));
		color *= 0.86 + hash(cell) * 0.28;
		color *= 1.0 - joint(p, vec2(2.0, 1.5), 0.028) * 0.55;
		vec2 rivet = (abs(fract(p / vec2(2.0, 1.5)) - 0.5) - vec2(0.43, 0.41)) * vec2(2.0, 1.5);
		color = mix(color, trim * 1.3, step(length(rivet), 0.035));
	} else if (pattern == 2) {
		vec2 q = p / vec2(0.62, 0.26);
		q.x += mod(floor(q.y), 2.0) * 0.5;
		vec2 cell = floor(q);
		color *= 0.75 + hash(cell) * 0.5;
		vec2 edge = (0.5 - abs(fract(q) - 0.5)) * vec2(0.62, 0.26);
		color *= min(edge.x, edge.y) < 0.022 ? 0.55 : 1.0;
		// Plaster still holding in places.
		float plaster = smoothstep(0.52, 0.56, noise(p * 0.45) + noise(p * 2.0) * 0.12);
		color = mix(color, mix(base, trim, 0.5) * grain * 1.15, plaster);
	} else if (pattern == 3) {
		float rib = fract(p.x / 0.5);
		color *= rib < 0.12 ? 0.62 : (rib < 0.22 ? 1.3 : 1.0);
		color *= 1.0 - joint(vec2(p.x, p.y), vec2(4.0, 2.2), 0.04) * 0.6;
		color *= corner_bolts(p, vec2(4.0, 2.2), 0.17, 0.045, fwidth(p.x));
		float run = smoothstep(0.62, 0.9, noise(vec2(p.x * 3.0, p.y * 0.35))) * noise(p * 0.7);
		color = mix(color, vec3(0.16, 0.07, 0.035), run * 0.8);
	} else if (pattern == 4) {
		vec2 cell = floor(p / 0.42);
		color *= 0.9 + hash(cell) * 0.2;
		color *= 1.0 - joint(p, vec2(0.42), 0.012) * 0.45;
		color = hash(cell + 17.0) > 0.965 ? base * 0.38 * grain : color;
		color = (h > 1.32 && h < 1.52) ? accent * 0.75 * grain : color;
	} else if (pattern == 5) {
		float cabinet = fract(p.x / 1.1);
		color = mix(base, trim, 0.25) * grain * (cabinet < 0.06 ? 0.4 : 1.0);
		vec2 unit = vec2(fract(p.x / 1.1) * 1.1, fract(p.y / 0.24) * 0.24);
		if (unit.x > 0.14 && unit.x < 0.96) {
			color *= unit.y < 0.19 ? 0.52 : 1.15;
			vec2 led = vec2(mod(unit.x - 0.18, 0.11) - 0.055, unit.y - 0.095);
			vec2 id = floor(vec2(p.x / 0.11, p.y / 0.24));
			if (unit.x < 0.55 && length(led) < 0.02 && hash(id) > 0.62) {
				float blink = step(0.35, fract(TIME * (0.2 + hash(id + 3.0)) + hash(id + 9.0)));
				lit = (hash(id + 5.0) > 0.75 ? accent : light_color) * (0.25 + blink * 0.9);
			}
		}
	} else {
		color *= 1.0 - joint(p, vec2(3.0, 1.2), 0.018) * 0.35;
		vec2 tie = fract(p / vec2(1.5, 0.6)) - 0.5;
		color *= length(tie * vec2(1.5, 0.6)) < 0.03 ? 0.5 : 1.0;
		color *= 1.0 - smoothstep(0.6, 0.85, noise(p * 0.6 + 4.0)) * 0.3;
	}
	// Brick, tile and cabinets hold less paint to chip.
	float wear = pattern == 2 || pattern == 4 || pattern == 5 ? 0.5 : 0.75;
	color = weathered(p, color, max(fwidth(p.x), fwidth(p.y)), wear);
	// Runs of damp and grime.
	color *= 1.0 - smoothstep(0.58, 0.88, noise(vec2(p.x * 6.0, p.y * 0.45))) * 0.2;
	// Skirting, a painted band and the shade under the roof.
	if (h < 0.34 && h > -0.2) {
		color = trim * grain * (h > 0.27 ? 1.35 : 0.7);
	}
	if (pattern != 4 && h > 1.08 && h < 1.2) {
		color = mix(color, accent * grain * 0.8, smoothstep(0.3, 0.5, noise(p * 2.5)));
	}
	color *= mix(0.72, 1.0, smoothstep(0.2, 2.2, h));
	color *= mix(1.0, 0.68, smoothstep(ceiling_y - 1.6, ceiling_y, p.y));
	if (h < -0.2) {
		color *= mix(0.55, 0.22, smoothstep(0.2, 5.0, -h));
		lit *= 0.3;
	}
	if (p.y > ceiling_y + 0.4) {
		// The structure above the roof.
		color = base * 0.34 * grain * (1.0 - joint(p, vec2(2.4, 1.4), 0.09) * 0.45);
		lit = vec3(0.0);
	}
	ALBEDO = color * 0.9;
	EMISSION = color * 0.68 + lit;
}

void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	}
}
