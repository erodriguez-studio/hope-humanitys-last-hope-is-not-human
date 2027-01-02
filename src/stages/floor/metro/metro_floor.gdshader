shader_type spatial;
// Metro platform: square tiles, some cracked or dirty, over a wall of big concrete panels.
#include "res://src/stages/floor/floor.gdshaderinc"

void fragment() {
	vec3 color;
	float roughness = 0.6;
	if (is_top()) {
		vec2 p = world_position.xz;
		if (p.y > -1.5) {
			vec2 tile = floor(p / 0.75);
			color = surface_color * (0.8 + hash(tile) * 0.35);
			color *= 1.0 - joints(p, vec2(0.75), 0.02) * 0.6 - cracks(p * 1.2) * 0.45 * step(0.6, hash(tile + 4.0));
			color *= 1.0 - smoothstep(0.55, 0.85, noise(p * 1.1)) * 0.35;
			// Painted safety strip along the platform edge.
			if (p.y > 1.1 && p.y < 1.4) {
				color = accent_color * (0.7 + noise(p * 10.0) * 0.3);
			}
		} else if (p.y > -3.35) {
			// Track bed: ballast, sleepers and the two rails, all painted flat.
			color = face_color * (0.3 + noise(p * 9.0) * 0.75 + noise(p * 2.0) * 0.2);
			roughness = 1.0;
			if (abs(fract(p.x / 0.62) - 0.5) < 0.19 && p.y < -1.6 && p.y > -3.0) {
				color = vec3(0.04, 0.025, 0.022) * (0.7 + noise(p * 14.0) * 0.6);
			}
			float rail = min(abs(p.y + 1.75), abs(p.y + 2.85));
			if (rail < 0.075) {
				color = rail < 0.028 ? surface_color * 1.7 : face_color * 0.25;
				roughness = 0.35;
			}
		} else {
			// The far platform, against the wall.
			color = p.y > -3.5 ? accent_color * 0.35 : surface_color * (0.5 + noise(p * 6.0) * 0.2);
			color *= 1.0 - joints(p, vec2(1.2, 1.2), 0.02) * 0.5;
		}
	} else {
		vec2 p = face_coords();
		color = face_color * (0.85 + noise(p * 3.0) * 0.3);
		color *= 1.0 - joints(p - vec2(0.0, 0.35), vec2(2.0, 1.6), 0.025) * 0.5 - cracks(p * 0.7) * 0.3;
		// Water stains running down.
		color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(p.x * 3.0, p.y * 0.25))) * 0.35;
		color = p.y < 0.14 ? surface_color * 1.1 : color * depth_shade(p.y);
	}
	ALBEDO = finished(color, 0.8);
	ROUGHNESS = roughness;
}
