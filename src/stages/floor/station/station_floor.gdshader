shader_type spatial;
// Communications station: large clean pavers over a cut through the deck: cable trays, service bays
// and the concrete footings the station stands on. Flat.
#include "res://src/stages/floor/floor.gdshaderinc"

const vec3 VOID = vec3(0.008, 0.01, 0.022);

void fragment() {
	vec3 color;
	if (is_top()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.85 + hash(floor(p / 1.5)) * 0.2 + noise(p * 8.0) * 0.1);
		color *= 1.0 - joints(p, vec2(1.5), 0.03) * 0.55;
		color *= 1.0 - cracks(p * 0.8) * 0.25 * step(0.6, noise(p * 0.5 + 3.0));
	} else {
		vec2 p = face_coords();
		float grain = 0.86 + noise(p * 3.0) * 0.2 + noise(p * 17.0) * 0.1;
		if (p.y < 0.2) {
			color = surface_color * (p.y < 0.06 ? 1.45 : 1.05) * grain;
		} else if (p.y < 0.78) {
			// The deck's edge beam, riveted, with the guide lights set flush into it.
			color = face_color * (p.y > 0.7 ? 1.55 : 1.15) * grain;
			color *= 1.0 - joints(vec2(p.x, 0.5), vec2(3.4, 1.0), 0.025) * 0.6;
			vec2 rivet = vec2(mod(p.x, 0.425) - 0.21, p.y - 0.62);
			color = length(rivet) < 0.035 ? surface_color * 1.1 : color;
			if (abs(p.y - 0.38) < 0.028 && fract(p.x / 1.2) < 0.4) {
				color = accent_color;
				EMISSION = accent_color * 0.8;
			}
		} else if (p.y < 1.5) {
			// Cable trays under the deck, on their brackets.
			color = VOID + face_color * 0.12;
			for (int index = 0; index < 4; index++) {
				float n = float(index);
				float sag = sin(p.x * (1.2 + n * 0.3) + n * 2.0) * 0.035;
				float run = abs(p.y - (0.94 + n * 0.14) - sag);
				vec3 sheath = index == 1 ? vec3(0.2, 0.07, 0.05) : (index == 2 ? vec3(0.19, 0.14, 0.035) : face_color * 0.9);
				color = run < 0.045 ? sheath * (run < 0.015 ? 1.7 : 1.0) : color;
			}
			if (abs(mod(p.x, 2.1) - 1.05) < 0.055) {
				color = face_color * 0.85 * grain;
			}
		} else {
			// Footings, and between them a service bay or a bank of ducts.
			float bay = floor(p.x / 4.2);
			float along = mod(p.x, 4.2);
			color = face_color * grain;
			color *= 1.0 - joints(vec2(p.x, p.y - 1.5), vec2(4.2, 1.6), 0.03) * 0.55 - cracks(p * 0.7) * 0.22;
			if (p.y < 1.66) {
				color = face_color * 1.4 * grain;
			} else if (along < 0.62) {
				color = face_color * (along < 0.08 ? 1.6 : (along > 0.52 ? 0.6 : 1.15)) * grain;
			} else if (along > 1.2 && along < 3.7 && p.y > 2.1 && p.y < 3.5) {
				color = VOID;
				if (hash(vec2(bay, 2.0)) < 0.5) {
					// Racks with a few lights still on.
					vec2 cell = floor(vec2(along - 1.2, p.y - 2.1) / vec2(0.5, 0.2));
					color = vec2(fract((along - 1.2) / 0.5), fract((p.y - 2.1) / 0.2)).x > 0.1 ? face_color * 0.55 * grain : VOID;
					if (fract((p.y - 2.1) / 0.2) < 0.16) {
						color = VOID;
					}
					vec2 lamp = vec2(fract((along - 1.2) / 0.5) - 0.82, fract((p.y - 2.1) / 0.2) - 0.55);
					if (abs(lamp.x) < 0.05 && abs(lamp.y) < 0.14 && hash(cell + bay * 3.0) > 0.6) {
						color = hash(cell + bay) > 0.8 ? vec3(0.8, 0.3, 0.1) : accent_color * 0.8;
						EMISSION = color * 0.6;
					}
				} else {
					// Ventilation ducts.
					float duct = mod(p.y - 2.1, 0.7) - 0.35;
					if (abs(duct) < 0.28) {
						color = face_color * (0.95 - duct * 1.6) * grain;
						color *= 1.0 - joints(vec2(along, 0.5), vec2(0.62, 1.0), 0.03) * 0.6;
					}
				}
				if (p.y < 2.2 || along < 1.3 || along > 3.6) {
					color = face_color * 1.45 * grain;
				}
			}
			color *= 1.0 - smoothstep(0.58, 0.9, noise(vec2(p.x * 3.0, p.y * 0.3))) * 0.28;
		}
		color *= p.y < 0.2 ? 1.0 : depth_shade(p.y);
		color = cliff(p, color);
	}
	ALBEDO = finished(color, 0.7);
	ROUGHNESS = 0.5;
}
