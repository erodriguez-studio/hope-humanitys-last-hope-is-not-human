shader_type spatial;
// Warehouse yard: big poured slabs with tyre tracks, drain grates, oil stains and cracks. Its face is
// the loading dock's concrete footing over compacted earth and buried piers.
#include "res://src/stages/floor/floor.gdshaderinc"

const float FOOTING = 1.75;

void fragment() {
	vec3 color;
	if (is_top()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.85 + noise(p * 5.0) * 0.2 + noise(p * 0.7) * 0.15);
		// Slabs settled a shade apart.
		color *= 0.9 + hash(floor(p / vec2(3.0, 2.0))) * 0.18;
		color = mix(color, color * 0.45, smoothstep(0.66, 0.8, noise(p * 0.55 + 7.0)));
		color *= 1.0 - joints(p, vec2(3.0, 2.0), 0.03) * 0.55 - cracks(p) * 0.4;
		float track = step(abs(abs(p.y + 0.55 + sin(p.x * 0.31) * 0.2) - 0.42), 0.09);
		color *= 1.0 - track * smoothstep(0.35, 0.7, noise(p * vec2(0.6, 3.0))) * 0.45;
		// Drain grates let into the slabs.
		vec2 g = vec2(mod(p.x, 9.0) - 4.4, p.y + 1.7);
		if (abs(g.x) < 0.55 && abs(g.y) < 0.22) {
			color = fract(g.x / 0.13) < 0.55 ? vec3(0.004, 0.004, 0.01) : surface_color * 0.55;
		}
		// Painted hazard edge.
		if (p.y > 1.1 && p.y < 1.35 && fract((p.x + p.y) / 0.6) < 0.5) {
			color = accent_color * (0.6 + noise(p * 8.0) * 0.4);
		}
	} else {
		vec2 p = face_coords();
		float grain = 0.82 + noise(p * 4.0) * 0.22 + noise(p * 21.0) * 0.14;
		if (p.y < 0.2) {
			color = surface_color * grain * (p.y < 0.05 ? 1.35 : 0.95);
		} else if (p.y < FOOTING) {
			// Poured panels, each its own tone, with a lit edge beside every joint.
			float panel = mod(p.x, 3.0);
			color = face_color * (1.3 + hash(vec2(floor(p.x / 3.0), 3.0)) * 0.45) * grain;
			color *= panel < 0.035 ? 0.35 : (panel < 0.075 ? 1.45 : 1.0);
			color *= p.y < 0.27 ? 0.45 : 1.0;
			// Formwork ties, weep holes and the rust running from them.
			vec2 tie = vec2(mod(p.x, 1.5) - 0.75, mod(p.y - 0.2, 0.75) - 0.38);
			color *= length(tie) < 0.035 ? 0.45 : 1.0;
			float column = abs(mod(p.x + 0.4, 3.0) - 1.5);
			float run = (1.0 - smoothstep(0.02, 0.16, column + noise(p * 9.0) * 0.05)) * smoothstep(1.2, 1.35, p.y);
			run *= step(0.45, hash(vec2(floor((p.x + 0.4) / 3.0), 11.0)));
			color = mix(color, vec3(0.05, 0.018, 0.012), run * 0.7);
			color = length(vec2(column, p.y - 1.2)) < 0.085 ? vec3(0.004, 0.004, 0.01) : color;
			// Spalls down to the bars.
			float spall = noise(p * vec2(1.3, 2.1) + 31.0) + noise(p * 9.0) * 0.12;
			if (spall > 0.99) {
				color = face_color * 0.8 * grain;
				color = fract(p.x / 0.19) < 0.12 ? vec3(0.07, 0.028, 0.016) : color;
			}
			color *= 1.0 - cracks(p * 0.8) * smoothstep(0.55, 0.75, noise(p * 0.4 + 5.0)) * 0.4;
			color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(p.x * 3.5, p.y * 0.7))) * 0.25;
			color = abs(p.y - FOOTING + 0.08) < 0.08 ? face_color * (p.y < FOOTING - 0.12 ? 2.2 : 1.3) * grain : color;
		} else {
			// Earth and rubble fill, with the piers that carry the slab going down through it.
			vec2 cell = floor(p / 0.16 + noise(p * 7.0) * 1.3);
			color = face_color * (0.7 + noise(p * 1.1) * 0.45 + noise(p * 12.0) * 0.35);
			color = mix(color, face_color * (1.2 + hash(cell) * 1.0), step(0.83, hash(cell + 9.0)));
			color *= 1.0 - smoothstep(0.55, 0.75, noise(vec2(p.x * 0.3, p.y * 2.2))) * 0.45;
			// A drain pipe cut through, now and then.
			float drain = length(vec2(mod(p.x, 8.0) - 1.6, p.y - 2.45));
			if (drain < 0.36) {
				color = drain < 0.25 ? vec3(0.004, 0.004, 0.01) : face_color * (p.y < 2.45 ? 2.1 : 1.2) * grain;
			}
			float pier = abs(mod(p.x, 6.0) - 3.0);
			if (pier < 0.34) {
				color = face_color * (pier < 0.26 ? 1.3 : 0.7) * grain * (1.0 - joints(p, vec2(6.0, 1.1), 0.02) * 0.4);
			}
		}
		color *= p.y < 0.2 ? 1.0 : depth_shade(p.y);
		color = cliff(p, color);
	}
	ALBEDO = finished(color, 1.0);
	ROUGHNESS = 0.9;
}
