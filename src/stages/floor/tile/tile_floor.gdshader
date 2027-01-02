shader_type spatial;
// Clean floor gone to ruin: square tiles, some cracked or lifted out, and a guide line. Its face is
// the slab with a lit service channel and the ducts below it.
#include "res://src/stages/floor/floor.gdshaderinc"

void fragment() {
	vec3 color;
	if (is_top()) {
		vec2 p = world_position.xz;
		vec2 cell = floor(p / 0.9);
		color = surface_color * (0.9 + hash(cell) * 0.18 + noise(p * 9.0) * 0.08);
		float gone = step(0.945, hash(cell + 11.0));
		color = mix(color, face_color * (0.5 + noise(p * 14.0) * 0.6), gone);
		color *= 1.0 - joints(p, vec2(0.9), 0.016) * 0.45;
		color *= 1.0 - cracks(p * 1.4) * 0.45 * step(0.55, noise(p * 0.6 + 8.0));
		color = mix(color, color * 0.55, smoothstep(0.62, 0.82, noise(p * 0.45 + 3.0)));
		if (abs(p.y - 1.15) < 0.07) {
			color = accent_color * (0.7 + noise(p * 6.0) * 0.3);
		}
	} else {
		vec2 p = face_coords();
		float grain = 0.88 + noise(p * 3.0) * 0.16 + noise(p * 18.0) * 0.09;
		if (p.y < 0.2) {
			color = surface_color * (p.y < 0.06 ? 1.3 : 1.0) * grain;
		} else if (p.y < 0.95) {
			color = surface_color * 0.62 * grain;
			color *= 1.0 - joints(vec2(p.x, 0.5), vec2(1.8, 1.0), 0.02) * 0.45;
			if (abs(p.y - 0.62) < 0.05) {
				bool live = hash(vec2(floor(p.x / 3.6), 4.0)) > 0.35;
				color = live ? accent_color : face_color * 0.5;
				EMISSION = live && fract(p.x / 3.6) < 0.82 ? accent_color * 0.7 : vec3(0.0);
			}
		} else {
			color = face_color * grain;
			color *= 1.0 - joints(vec2(p.x, p.y - 0.95), vec2(3.6, 1.3), 0.03) * 0.5 - cracks(p * 0.8) * 0.25;
			float duct = p.y - 1.9;
			if (abs(duct) < 0.3 && fract(p.x / 11.0) < 0.7) {
				color = surface_color * (0.55 - duct * 0.5) * grain;
				color *= fract(p.x / 1.2) < 0.05 ? 0.55 : 1.0;
			}
			if (abs(mod(p.x, 7.2) - 3.6) < 0.3) {
				color = face_color * 1.35 * grain;
			}
		}
		color *= p.y < 0.2 ? 1.0 : depth_shade(p.y);
		color = cliff(p, color);
	}
	ALBEDO = finished(color, 0.7);
	ROUGHNESS = 0.75;
}
