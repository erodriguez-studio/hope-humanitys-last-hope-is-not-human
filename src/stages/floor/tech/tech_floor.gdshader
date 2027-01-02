shader_type spatial;
// The deck of the machine: dark plates with channels of light that carry pulses along the route.
#include "res://src/stages/floor/floor.gdshaderinc"

void fragment() {
	vec3 color;
	if (is_top()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.88 + noise(p * 4.0) * 0.14 + noise(p * 0.6) * 0.12);
		vec2 q = vec2(p.x + floor(p.y / 1.1) * 1.2, p.y);
		color *= 0.9 + hash(floor(q / vec2(2.4, 1.1))) * 0.2;
		color *= 1.0 - joints(q, vec2(2.4, 1.1), 0.022) * 0.55;
		color *= corner_bolts(q, vec2(2.4, 1.1), 0.12, 0.028, fwidth(p.x));
		float line = min(abs(p.y - 0.95), abs(p.y + 0.85));
		if (line < 0.055) {
			float pulse = smoothstep(0.82, 1.0, fract(p.x / 9.0 - TIME * 0.35 + (p.y > 0.0 ? 0.0 : 0.5)));
			color = surface_color * 0.3;
			EMISSION = accent_color * (0.35 + pulse * 1.4);
		}
	} else {
		vec2 p = face_coords();
		float grain = 0.9 + noise(p * 3.0) * 0.14 + noise(p * 17.0) * 0.08;
		if (p.y < 0.2) {
			color = surface_color * (p.y < 0.05 ? 1.6 : 1.05) * grain;
		} else if (p.y < 0.85) {
			color = face_color * 1.25 * grain;
			color *= 1.0 - joints(vec2(p.x, 0.5), vec2(2.4, 1.0), 0.025) * 0.55;
			if (abs(p.y - 0.52) < 0.04) {
				float pulse = smoothstep(0.75, 1.0, fract(p.x / 7.0 - TIME * 0.3));
				color = accent_color * 0.3;
				EMISSION = accent_color * (0.25 + pulse * 1.3);
			}
		} else {
			color = face_color * grain * 0.8;
			// Trunks of cable, sagging between their clamps.
			for (int index = 0; index < 3; index++) {
				float n = float(index);
				float sag = sin(mod(p.x + n * 1.1, 3.4) / 3.4 * 3.14159) * 0.22;
				float run = p.y - (1.3 + n * 0.55) - sag;
				if (abs(run) < 0.13) {
					color = face_color * (1.5 - (run + 0.13) * 3.6) * grain;
				}
			}
			if (abs(mod(p.x, 3.4) - 0.1) < 0.14) {
				color = face_color * 1.5 * grain;
			}
		}
		color *= p.y < 0.2 ? 1.0 : depth_shade(p.y);
		color = cliff(p, color);
	}
	ALBEDO = finished(color, 0.8);
	ROUGHNESS = 0.7;
}
